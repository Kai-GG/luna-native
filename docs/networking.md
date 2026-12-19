# Native HTTP / HTTPS (`net/`)

> 摘要（中文）：`net/` 提供跨平台的异步 HTTP/HTTPS 客户端。可移植部分（类型、URL 解析、重定向策略、Mock）是纯 MoonBit，
> 在 `native` 与 `js` 目标上都能无界面测试；三个平台各有一个原生后端——macOS 用 `NSURLSession`，Windows 用 `WinHTTP`
> （Schannel），Linux 用 `libcurl`（运行时 `dlopen`）——都使用系统 TLS 与系统代理，macOS 与 Windows 不依赖 OpenSSL。
> 平台层只发**单跳**请求（自动重定向关闭），重定向由 MoonBit 统一处理并在跨源时剥离凭据。请求在原生线程里执行，
> 通过管道唤醒 `core/async` 任务，所以等待请求永远不会卡住界面事件循环，任务被取消时请求立即中止。
> v0.5.0 起还支持**流式**响应（`fetch_stream` / `fetch_sse`）：响应头和每个数据块一到达就交给回调（不在内存里缓冲整个响应体），
> 带下载进度（`HttpProgress`）、有界队列背压、可随时取消，并自带可移植的 SSE 解析器（`SseParser`）；三个平台共用同一套重定向引擎。

This fills the gap noted in [`architecture.md` §5.2](architecture.md): `core/async/http` speaks HTTPS through OpenSSL
(`libssl`/`libcrypto`, loaded at run time) on Linux and macOS, so a standalone macOS `.app` had no TLS stack unless it
shipped OpenSSL. `net/` uses each OS's own stack instead.

## Packages

```
net/            portable: HttpMethod, HttpRequest, HttpResponse, HttpError, RedirectPolicy, CancelToken,
                Url (parse / resolve), the HttpClient trait, `send` (the redirect engine), MockHttpClient,
                streaming: StreamingHttpClient, `fetch_stream`, HttpProgress, SseParser, `fetch_sse`
                WebSocket: WebSocket, WsOptions, WsEvent, WsError, the RFC 6455 codec, MockWebSocketClient, `reconnecting`
                -> native AND js targets, imports no other Luna package
net/native      native only: the `Shim` / `WsShim` C-ABI traits and NativeClient[S] / NativeWsClient[S] (pipe + core/async glue)
net/linux       libcurl shims (linux.c, linux_ws.c)            net/macos   NSURLSession shims (macos.c, macos_ws.c)
net/windows     WinHTTP shims (windows.c, windows_ws.c)
net/testkit     loopback HTTP and WebSocket servers, TLS test server and the integration scenarios every backend must pass
tests/net_fetch_<os>   a tiny CLI (`net_fetch <url>`, `net_fetch --selftest`) per platform
```

`tests/layering.sh` enforces it: `net` imports no Luna package (never `core`, `desktop/*` or another `net/*`);
`net/native` and `net/testkit` import `net` only; `net/<os>` import `net` and `net/native` (and `net/testkit` for their
tests), never another platform. `core`, `taffy` and `desktop/*` are untouched and do not depend on `net`.

## API

```moonbit
let req = @net.HttpRequest::new(
  Post, "https://api.example.com/v1/items",
  headers=[("Content-Type", "application/json"), ("Authorization", "Bearer ...")],
  body=Some(@utf8.encode("{\"name\":\"x\"}")),
  timeout_ms=10000,                 // per hop; <= 0 means no timeout (default 30000)
  redirect=Follow(5),               // or Manual (default Follow(10))
  max_response_bytes=1 * 1024 * 1024, // per hop; default 16 MiB
)
```

| Type | Notes |
| --- | --- |
| `HttpMethod` | `Get Post Put Patch Delete Head Custom(String)`; `name()`, `parse()` |
| `HttpResponse` | `status`, `url` (final URL), `headers`, `body`; `ok()` (2xx), `header(name)` (case-insensitive), `header_values(name)`, `text()` (UTF-8, lossy) |
| `HttpError` | `InvalidUrl`, `UnsupportedScheme`, `Network(msg)`, `Tls(msg)`, `Timeout`, `Cancelled`, `TooManyRedirects`, `ResponseTooLarge` |
| `HttpClient` | trait with one method, `execute` = **one** hop, no redirects; implemented by the three backends and `MockHttpClient` |
| `send(client, req, cancel?)` | runs `execute` and applies the redirect policy; this is the function to call |
| `fetch_stream(client, req, on_event, ...)` | the streaming counterpart of `send` (see [Streaming](#streaming-chunked-bodies-progress-and-server-sent-events)) |
| `CancelToken` | `cancel()` from anywhere aborts the request with `HttpError::Cancelled` |

**`4xx`/`5xx` are responses, not errors.** `HttpError` means the exchange itself failed (DNS, connect, TLS, timeout,
policy). Malformed header names/values (CR, LF, NUL) and method tokens are rejected before anything is sent, as
`Network("invalid header ...")`.

`Url::parse` accepts only `http`/`https`, lower-cases scheme and host, rejects user-info (`user:pass@host`; use an
`Authorization` header), non-ASCII hosts (punycode them first) and whitespace/control characters, and percent-encodes
non-ASCII path/query bytes. `Url::resolve(base, location)` implements RFC 3986 §5 (absolute, `//host`, `/path`, `?query`,
relative with `.`/`..`).

## Redirects and credentials (one implementation for every backend)

Every platform shim performs a **single hop with automatic redirects disabled** (`CURLOPT_FOLLOWLOCATION=0`, a
`NSURLSession` delegate that returns `nil` from `willPerformHTTPRedirection`, `WINHTTP_DISABLE_REDIRECTS`). `net.send`
follows `301`/`302`/`303`/`307`/`308` that carry a `Location`:

- relative `Location`s are resolved against the current URL; a target that is not `http`/`https` fails with
  `UnsupportedScheme` (no `file:`, `ftp:`, `javascript:` hops);
- `Follow(n)` allows `n` redirects and raises `TooManyRedirects` on the next one (`Follow(0)`: any redirect is an error;
  `Manual` returns the 3xx response untouched);
- `303` becomes `GET` (a `HEAD` stays `HEAD`); `301`/`302` become `GET` when the method was `POST`; in those cases the body
  and the body headers (`Content-Type`, `Content-Length`, `Content-Encoding`, ...) are dropped. `307`/`308` keep method,
  body and headers;
- **cross-origin stripping**: when a hop changes scheme, host or port, `Authorization`, `Cookie` and `Proxy-Authorization`
  are removed from the request, and because every later hop inherits the stripped headers, a chain that returns to the
  original origin does not get them back;
- `timeout_ms` and `max_response_bytes` apply to every hop; the final `HttpResponse::url` is the last URL fetched.

No backend keeps cookies: the macOS session is ephemeral with no cookie storage (`HTTPShouldSetCookies = NO`,
`HTTPCookieAcceptPolicy = Never`), the Windows request disables WinHTTP's cookie handling, libcurl's cookie engine is off.
A `Cookie` header you set yourself is sent as-is (and stripped across origins as above). The integration suite checks
that a `Set-Cookie` response is not replayed on the next request.

## Platform stacks

| | Linux | macOS | Windows |
| --- | --- | --- | --- |
| Stack | libcurl, `dlopen("libcurl.so.4")` | `NSURLSession` (Foundation) via the Objective-C runtime, `dlopen`ed | WinHTTP, `winhttp.lib` |
| Runtime package | `libcurl4` (`libcurl-gnutls.so.4` also accepted); no `-dev` package needed to build | none (system) | none (system) |
| TLS | the distribution's libcurl TLS backend and CA bundle | Apple's system TLS (CFNetwork) and the system trust store | Schannel and the Windows certificate store |
| OpenSSL | whatever the system libcurl uses (never ours) | **none** (the binary links only libSystem; CI checks `otool -L`) | **none** |
| Proxy | `http_proxy` / `https_proxy` / `no_proxy` (libcurl) | system proxy settings (CFNetwork) | `WINHTTP_ACCESS_TYPE_AUTOMATIC_PROXY`, falling back to `DEFAULT_PROXY` |
| Worker | one detached `pthread` + private `curl_multi` per request | `NSURLSession` delegate queue | one `_beginthreadex` thread, synchronous WinHTTP |
| Cancel | `curl_multi_wakeup`, transfer removed | `-[NSURLSessionTask cancel]`, `-[NSURLSession invalidateAndCancel]` (streams) | `WinHttpCloseHandle` on the in-flight handles |
| Streaming | write callback pushes each chunk to the bounded queue | `NSURLSessionDataDelegate` (`didReceiveResponse` / `didReceiveData`) pushes to it | `WinHttpReadData` loop pushes each chunk |
| Stream idle timeout | checked by the worker loop (time since the last byte); `CONNECTTIMEOUT_MS` | `timeoutIntervalForRequest` (resource timeout off) | WinHTTP per-operation timeouts |
| Compression | gzip/deflate/br decoded by libcurl | decoded by the system | `WINHTTP_OPTION_DECOMPRESSION` (Windows 8.1+) |
| Link flags to add | `-ldl -lpthread` in the app's `moon.pkg` (as `cmd/async_io` does) | none | none (`#pragma comment(lib, "winhttp.lib")`) |

Why libcurl (not libsoup-3.0) on Linux: a blocking `curl_easy` on its own thread is a much smaller surface than a GLib main
context per worker, it has no GLib/GObject reference counting to leak, libcurl is on every desktop distribution, and
`dlopen` keeps the build free of development packages (the GTK host does the same with `dlsym`).

Behavioural differences worth knowing:

- **Timeouts.** Linux and macOS bound the whole hop (libcurl `TIMEOUT_MS`; `NSURLSession` request *and* resource timeout).
  WinHTTP's timeouts are per operation (resolve/connect/send/receive); the shim additionally checks the total between body
  reads, so a server that drips bytes cannot hold a request open much longer than `timeout_ms`.
- **Duplicate response headers.** `NSURLSession` merges them into one comma-joined value; libcurl and WinHTTP keep each line.
- **App Transport Security (macOS app bundles).** ATS applies to a bundled `.app` and blocks cleartext `http://` to non-local
  hosts unless the app's `Info.plist` sets `NSAppTransportSecurity`; the shim reports it as `Network("App Transport Security
  blocked ...")`. HTTPS is unaffected. Bare executables (tests, CLIs) are not subject to ATS.
- **Buffered `send` holds the body in memory** up to `max_response_bytes` (abort as soon as it is exceeded, so a hostile
  3 GB response costs at most the cap). For large downloads and event streams use `fetch_stream` below. There is no
  request-body streaming or upload progress.
- No client certificates, custom CA bundles, certificate pinning or HTTP/2-specific controls; they come from the system
  configuration.

## Streaming: chunked bodies, progress and Server-Sent Events

`send` returns when the whole body is in memory. `fetch_stream` hands you the response **as it arrives**: the head as soon
as the status line and headers are in, then every body piece, with no whole-body buffer anywhere (not in C, not in
MoonBit). It runs through the same redirect engine as `send`, so a `3xx` is followed (credentials stripped across origins)
*before* anything reaches you, and the head you see is the final one.

```moonbit
let total = @net_linux.fetch_stream(   // or @net_macos / @net_windows, or @net.fetch_stream(client, ...)
  @net.HttpRequest::get("https://example.com/big.bin", timeout_ms=15000),
  async fn(ev) {
    match ev {
      Headers(h) => show_status(h.status, h.header("content-type"))   // h.url is the final URL
      Chunk(bytes) => file.write(bytes)                               // may suspend: this is the backpressure point
    }
  },
  cancel=token,                                          // token.cancel() aborts the native transfer at once
  max_bytes=Some(512L * 1024L * 1024L),                  // default None = unlimited
  on_progress=p => bar.set(p.bytes_received, p.total_bytes),
)  // -> HttpProgress of the finished body; raises HttpError (Cancelled, Timeout, ResponseTooLarge, Network, ...)
```

| Item | Notes |
| --- | --- |
| `StreamEvent` | `Headers(StreamHead)` exactly once, then `Chunk(Bytes)` zero or more times. `StreamHead` = `status`, `url` (final), `headers`, `content_length : Int64?`, plus `header(name)` and `ok()` |
| `HttpProgress` | `{ bytes_received : Int64, total_bytes : Int64? }`; reported with `bytes_received = 0` when the head arrives, then after each chunk. `total_bytes` is the `Content-Length` and is `None` for chunked/SSE responses **and for content-encoded bodies** (the stack decodes gzip/deflate/br, so the wire length is not the decoded length) |
| `max_bytes` | caps the *body*; default `None` (unlimited, so an event stream can run for days). When set, exceeding it raises `ResponseTooLarge` and aborts the transfer. `HttpRequest::max_response_bytes` is **not** used for streams |
| `timeout_ms` | an **idle** timeout for streams: the longest silence tolerated (connecting, waiting for the head, between bytes); `<= 0` disables it. Nothing limits the total time |
| `on_event` | raising an `HttpError` from the callback aborts the transfer and is the error `fetch_stream` raises |
| `StreamingHttpClient` | the one-hop trait the backends and `MockHttpClient` implement (`execute_stream`); `fetch_stream` adds redirects, the byte cap, progress and `Cancelled` on top |

**Backpressure.** Each native backend owns a bounded queue (256 KiB) between its network thread and the awaiting task. When
`on_event` is slow, the queue fills and the network thread stops reading (libcurl's write callback, `NSURLSession`'s
delegate callback and the `WinHttpReadData` loop all block on a condition variable), so TCP flow control pushes back on
the server and memory stays bounded, whatever the body size. Chunks are never dropped or reordered. The awaiting task
yields to the event loop every 16 events, so a fast stream cannot starve the UI.

**Cancellation.** `CancelToken::cancel`, cancelling the awaiting task, an error raised by `on_event` or the byte cap all
abort the in-flight native transfer immediately (`curl_multi_wakeup` + removing the transfer, `-[NSURLSessionTask cancel]`
+ `-[NSURLSession invalidateAndCancel]`, `WinHttpCloseHandle`), which closes the connection (the integration tests assert
the server sees the client disconnect), and wake the waiter at once; the handle is reference-counted exactly as for
buffered requests, so nothing leaks (the `live_requests()` / `live_handles()` counters return to zero after streams that
completed, were cancelled, timed out, failed or followed a redirect).

### Server-Sent Events

`SseParser` is a portable, incremental implementation of the WHATWG event-stream format: `feed(chunk) -> Array[SseEvent]`
accepts any split (inside a line, inside a UTF-8 character, between the CR and LF of a CRLF), handles `\n`, `\r\n` and `\r`
line endings, a leading BOM, comments, multi-line `data:`, `event:`, `id:` (`last_event_id()` keeps the sticky value for a
`Last-Event-ID` header) and `retry:` (`retry_ms()`). Events have `event` (default `"message"`), `data`, `id : String?` and
`retry : Int?`. `finish()` follows the spec and discards an event that never got its blank line; `finish(flush_incomplete=true)`
dispatches it anyway for lenient servers.

```moonbit
@net_linux.fetch_sse(
  @net.HttpRequest::get("https://example.com/events", headers=[("Last-Event-ID", last_id)], timeout_ms=45000),
  async fn(e) { println("\{e.event}: \{e.data}") },
  cancel=token,
)
```

`fetch_sse` = `fetch_stream` + `SseParser`: it adds `Accept: text/event-stream` and `Cache-Control: no-cache` unless you set
them, requires a `2xx` response with a `text/event-stream` content type (otherwise `Network("event stream: ...")`), and
runs until the server closes, the token fires or the callback raises. It does **not** reconnect: use `last_event_id` /
`retry` in your own loop. Because `timeout_ms` is an idle timeout, either have the server send comment heartbeats
(`: ping`) more often than that, or pass `timeout_ms=0` for a stream that may stay silent.

`MockHttpClient` scripts all of this headlessly on every target: `on_stream(url, chunks, status?, headers?)` for a fixed
sequence of chunks, or `route_stream(url, fn(req) { MockStream::new(status?, headers?, steps=[Chunk(..), Fail(err), ..]) })`
for per-request scripts and mid-stream failures. Mid-stream cancellation is a token cancelled from the callback (the mock
checks it before every step). A scripted stream also answers a buffered `send` with the concatenated body.

## WebSocket (v0.6.0)

> 摘要（中文）：`net/` 现在还提供**全双工 WebSocket**（`ws://` 与 `wss://`）。可移植部分（`WebSocket`、`WsOptions`、
> RFC 6455 编解码、`MockWebSocketClient`、`reconnecting` 重连助手）是纯 MoonBit，在 `native` 与 `js` 目标上都能无界面测试；
> 三个平台各有原生后端：macOS 用 `NSURLSessionWebSocketTask`（仅链接 libSystem），Windows 用 WinHTTP 的 WebSocket API，
> Linux 用 libcurl 的 connect-only 模式并自己实现 RFC 6455。事件通过有界队列和一个合并的管道唤醒字节交给 `core/async`，
> 因此收发都不会阻塞界面事件循环；取消任务或 `CancelToken` 会立即中止连接。

```moonbit
let client = @net_linux.NativeWebSocketClient::new()   // or @net_macos / @net_windows
let opts = @net.WsOptions::new(
  headers=[("Authorization", "Bearer ...")],
  protocols=["chat.v1"],
  connect_timeout_ms=10000,   // default 15000
  max_message_bytes=1024 * 1024,   // default 16 MiB; larger => Error(MessageTooLarge) + Closed(1006, ..., false)
  heartbeat_ms=20000,         // 0 (default): off
  cancel=token,               // a CancelToken: cancelling it aborts connect or the open connection
)
@net.with_websocket(client, "wss://example.com/feed", ws => {
  // Open comes first and names the negotiated subprotocol
  while ws.next_event() is Some(ev) {
    match ev {
      Open(protocol) => ws.send_text("hello")
      TextMessage(s) => println(s)
      BinaryMessage(b) => handle(b)
      Pong(_) => ()
      Error(e) => println("failed: \{e}")           // always followed by Closed
      Closed(code, reason, clean) => println("closed \{code} \{reason} clean=\{clean}")
    }
  }
}, options=opts)
```

`websocket_connect` returns once the handshake succeeded (or raises `WsError`); `ws.run(on_event)` is the callback form.
`WebSocket` has `send_text`, `send_binary`, `send_ping(payload~)` (≤ 125 bytes), `close(code~=1000, reason~="")`, `abort()`
(drop the connection at once, no handshake), `dispose()` (abort and release everything), `ready_state()` (`Connecting`,
`Open`, `Closing`, `Closed`, like the browser's), `protocol()` and `is_open()`. `close`, `abort` and `dispose` are
idempotent and may be called in any state; sending when not open raises `WsError::NotOpen`, and a full outgoing queue
raises `WsError::QueueFull` (the queue holds 8 MiB; wait for the peer, then retry). The event stream is strictly ordered:
`Open`, then messages and pongs, then (only on failure) one `Error`, and always exactly one `Closed` last, after which
`next_event` returns `None`. A server that vanishes is `Error(Network)` + `Closed(1006, "", false)`; a message over the
limit is `Error(MessageTooLarge)` (the backend tells the peer 1009 and drops the connection).

**Errors** (`WsError`): `InvalidUrl`, `UnsupportedScheme`, `Network`, `Tls` (untrusted, expired or wrong-host certificate:
`wss` never falls back to an unchecked connection and there is no switch for it), `Timeout` (connect timeout, or a heartbeat
that got no answer), `Cancelled`, `HandshakeFailed(status, text)` (a `401`, a `503`, or `200` from a plain HTTP server),
`Protocol` (a frame or a selected subprotocol that violates RFC 6455), `MessageTooLarge`, `QueueFull`, `NotOpen`, `Unsupported`.

**Reconnect.** `@net.reconnecting(client, url, on_event, options~, backoff~, ...)` keeps a socket alive: connect, deliver
events, wait `Backoff` (exponential `initial_ms * factor^n`, capped by `max_ms`, reduced by `jitter`, seeded `JitterRng` so
tests are deterministic), connect again. `on_event(ws, ev)` sees every event of every connection (`Open` again after each
reconnect) and can send through `ws`. A successful `Open` resets the attempt counter; `max_attempts`, `retry_if` (default:
`Network`, `Timeout`, `QueueFull` and `HandshakeFailed` 5xx/408/429; never `Tls`, `InvalidUrl`, other 4xx or `Cancelled`) and `reconnect_on_clean` bound it.
Cancelling `options.cancel` aborts the open connection, interrupts a backoff sleep and ends the loop with `Cancelled`.

**Tests without a network.** `MockWebSocketClient` routes URLs to scripted peers (`echo`, `reject`, or a handler that gets a
`MockWsPeer` to `send_text`, `close`, `drop` the connection, answer pings, `fail` with an error), records the `WsRequest`s it
saw (headers, subprotocols) and honours the same cancel/limit semantics, so application code is testable on `native` and
`js` alike. The RFC 6455 codec (`encode_frame`, `WsFrameParser`, `WsAssembler`, close-code and UTF-8 validation, the
`Sec-WebSocket-Accept` computation) is portable too and verified against the RFC's examples.

### WebSocket backends

| | Linux | macOS | Windows |
| --- | --- | --- | --- |
| Stack | libcurl `CURLOPT_CONNECT_ONLY` (DNS, proxy, TLS) + our own RFC 6455 | `NSURLSessionWebSocketTask` through the ObjC runtime (macOS 10.15+, deployment target stays 13.0) | WinHTTP `WinHttpWebSocketCompleteUpgrade/Send/Receive/Shutdown/Close` |
| Threads | one `poll()` thread per connection (read, write, heartbeat on one loop) | URLSession delegate queue + one small timer thread (connect timeout, heartbeat) | a reader thread (connect, then `Receive`) and a writer thread (`Send`, close) |
| TLS / trust | libcurl's backend and the system CA bundle | system TLS and trust store | Schannel and the Windows certificate store |
| Links / needs | `libcurl4` at run time (`dlopen`), `-ldl -lpthread` | libSystem only (CI: `otool -L`, minos 13.0) | `winhttp.lib` |
| Client `send_ping` | yes (payload echoed in the pong) | yes, **the pong payload is not exposed**: `Pong(b"")` | **no**: WinHTTP has no ping API, `send_ping` raises `Unsupported` |
| Heartbeat | our ping + dead-peer detection (no pong within 2 intervals: `Error(Timeout)`, `Closed(1006)`) | same, driven by the timer thread | WinHTTP's own keep-alive (`WINHTTP_OPTION_WEB_SOCKET_KEEPALIVE_INTERVAL`, has a floor); no `Pong` events and no quick dead-peer detection |
| Server pings | answered by us | answered by URLSession | answered by WinHTTP |
| Cancel | flag + wake pipe, the socket is closed | `cancel` + `invalidateAndCancel` | `WinHttpCloseHandle` aborts the blocked call |

Behavioural differences worth knowing:

- **Close and in-flight replies (macOS).** `NSURLSession` ends its receive loop at `cancelWithCloseCode:`, so a message the
  server sends *after* the client's close frame can be dropped (Linux and Windows deliver everything the server sent before
  its own close frame). Messages the client queued before `close()` are always flushed first: the shim holds the close frame
  until every pending send completed.
- **Pong payloads.** Only Linux surfaces the pong's payload; macOS reports an empty one, Windows reports none.
- **Subprotocols.** The first protocol the server selects is reported in `Open`; a server selecting one that was not offered
  is a `Protocol` error on all backends. Reserved headers (`Host`, `Upgrade`, `Connection`, `Sec-WebSocket-*`) are rejected
  up front (`WsError::Network("header ... is set by the WebSocket handshake itself")`) because each stack generates them itself.
- **Compression.** `permessage-deflate` is never offered; a server that selects an extension anyway is a `Protocol` error
  on Linux; on macOS and Windows the system stack decides (their defaults may negotiate compression on their own).
- **Backpressure.** Incoming messages wait in a bounded queue (about 2 MiB); the reader stops reading the socket above it
  and resumes below ~512 KiB, so a slow consumer slows the sender through TCP instead of growing memory. Outgoing messages
  are chunked into 64 KiB frames (a 1 MiB message does not monopolise the socket) and bounded by the 8 MiB queue.
- **Proxy.** Linux: libcurl's environment (`https_proxy`, `no_proxy`; tunnelling through `CONNECT`). macOS: system proxy
  settings. Windows: the system/WPAD configuration, except loopback targets, which never use a proxy.
- **App Transport Security (macOS app bundles).** Cleartext `ws://` to a non-local host is blocked by ATS in a `.app` unless
  its `Info.plist` allows it (reported as `Network("App Transport Security blocked ...")`); `wss://` is unaffected.

**Security notes.** Certificates are always validated against the system trust store; there is no insecure mode, no
certificate pinning and no client certificate support. Put secrets in `headers` (sent only on the upgrade request) rather
than in the URL, which ends up in logs. `max_message_bytes` bounds memory per message (a hostile peer cannot make the
client buffer more); a peer that violates the protocol (unmasked/over-long control frame, invalid UTF-8 in a text message
or a close reason, reserved bits, bad `Sec-WebSocket-Accept`) is disconnected with the matching close code (1002/1007/1009).
`ws://` is cleartext: use `wss://` for anything but loopback and development.

## Async: how a request waits without blocking the UI

`net/native` is the only glue. For each request:

1. `Shim::start` copies the request into C memory and starts the transfer on a native thread/queue, returning an opaque
   handle and **the read end of a pipe**.
2. The awaiting task reads one byte from that pipe through `@raw_fd.RawFd` (a `core/async` primitive), so it is
   suspended in the same event loop as timers, files and sockets. On the desktop backends this loop already runs inside the
   host's `ExternalEventLoop` (§5.2): the I/O thread wakes the UI thread's `poll`, the window keeps painting and handling
   input, and a slow server stalls nothing.
3. When the transfer ends, the worker writes the byte; the task wakes, reads status, headers and body from the handle
   (one copy into MoonBit memory), and releases it. The worker never touches MoonBit memory.
4. **Cancellation.** Cancelling the task (or `CancelToken::cancel`) calls `Shim::cancel`, which aborts the transfer and
   writes the byte itself, so the task resumes immediately instead of waiting for the network stack to unwind. The handle is
   reference-counted (one reference for the caller, one for the worker): an abandoned worker finishes and frees itself later.
   A `close_gate` handshake under a lock guarantees nothing writes to the pipe after MoonBit closed its read end (no
   `SIGPIPE`, no write to a recycled descriptor). `cancel` is the only call that is safe from any thread.

For streams the same pipe carries **coalesced** wake-ups: the worker writes a byte only when none is pending (on the head,
on a chunk, on completion), the task then drains the queue with `Shim::stream_next` (head / chunk / finished / cancelled)
until it is empty before waiting on the pipe again, so a flood of tiny chunks cannot fill the pipe and an event is never
missed.

The tests prove it: a `/slow` (1 s) response while a 50 ms ticker keeps running (>= 8 ticks), five overlapping slow requests
finishing in about one second, cancelling the task or the token aborting a hanging request in well under 1.5 s, and a
leak check (`live_requests()`, plus `live_handles()` on Windows for `HINTERNET`) that returns to zero after 60 normal, 10
cancelled, 10 timed-out and 10 refused requests.

```moonbit
// inside any core/async task (also inside a GUI app's `tasks=` group)
async fn load(url : String) -> String {
  try {
    let resp = @net_macos.fetch(@net.HttpRequest::get(url))
    if resp.ok() { resp.text() } else { "HTTP \{resp.status}" }
  } catch {
    @net.HttpError::Timeout => "timed out"
    e => "failed: \{e}"
  }
}

// a Resource that cancels the in-flight request when its key changes (Stage 2)
let res = rt.create_async_resource(group, fn() { query.get() }, async fn(q) {
  @net_macos.fetch(@net.HttpRequest::get("https://example.com/search?q=\{q}")).text()
})

// abort from a button handler
let token = @net.CancelToken::new()
group.spawn_bg(no_wait=true, async fn() { show(@net_macos.fetch_with_cancel(req, token)) })
// ... later: token.cancel()
```

Pick the package for the backend you already use (`@net_linux`, `@net_macos`, `@net_windows`; same API in each:
`fetch`, `fetch_with_cancel`, `NativeHttpClient`). Code that should work on any target, and every test of code that makes
requests, takes a `C : @net.HttpClient` and passes `MockHttpClient` in tests:

```moonbit
let mock = @net.MockHttpClient::new()
  .on("https://api.test/items", 200, body=b"[]")
  .redirect("https://api.test/old", "/items")
let r = @net.send(mock, @net.HttpRequest::get("https://api.test/old"))  // 200 from /items
```

## Tests and CI

| Layer | What | Where it runs |
| --- | --- | --- |
| `net/*_wbtest.mbt` (88 tests with the WebSocket ones, plus the streaming ones below) | URL parsing and resolution, header lookup, redirects 301/302/303/307/308, cross-origin stripping, loops, `Manual`, byte cap, header injection, mock, cancel token; **WebSocket**: RFC 6455 codec against the RFC vectors (every frame size class, masking, fragmentation, control frames, close codes, UTF-8, `Sec-WebSocket-Accept`), `MockWebSocketClient`, ready-state transitions, idempotent close/abort/dispose, error mapping, `Backoff` / jitter / `reconnecting` (retry, reset, give-up, cancel during backoff) | Linux native + JS; macOS and Windows native |
| `net/<os>/*_wbtest.mbt` (26 HTTP tests each, the same `net/testkit` scenarios) | loopback server: GET, POST + custom headers and body, 1 MiB body, PUT/PATCH/DELETE/custom/HEAD, 4xx/5xx, redirects (method rewriting, cross-origin credential stripping), loop, byte cap (5000 / 5001 / 3 MB), timeout, refused connection, bad URLs, no cookie leak, non-blocking concurrency, task cancel, token cancel, leak check; streaming: chunk 1 delivered while the server is still *waiting* to produce chunk 2 (true streaming) with a ticker proving the loop stays live, SSE split mid-UTF-8/CRLF, download progress, `302` into a stream, cancel by token and by task (the server sees the disconnect), byte cap, idle timeout, refused, dropped mid-body, raising callback, backpressure; no leaked native requests/handles | each OS, on its own backend |
| `net/<os>/ws_wbtest.mbt` (14 each, the same `net/testkit` WebSocket scenarios against a loopback RFC 6455 server) | `ws://` handshake with custom headers and subprotocol negotiation; text and binary echo, small, 70 kB text, 100 kB and 1 MiB binary (multi-frame), plus server pushes of 250 kB and 3 MB; fragmented incoming messages with a ping in between; ping and pong (both directions); client-initiated close and server-initiated close with code and reason, idempotent; refused port, `401`/`503`/`200` instead of an upgrade, connect timeout, bad URLs and options; `wss://` to a self-signed server is rejected as `Tls`; `CancelToken` and task cancellation during connect and on an open connection; abnormal ends (dropped TCP, protocol violation from the server); heartbeat; full duplex (server pushes while the client sends); saturation (300 x 20 kB without a deadlock, `QueueFull` back-pressure); no leaks (cancelled, refused, rejected, dropped, disposed connections leave **zero** native connections) | each OS, on its own backend |
| HTTPS | a self-signed TLS server must fail with `HttpError::Tls` (checked for `127.0.0.1` and `localhost`); a real handshake with certificate validation against the system trust store succeeds for `https://example.com/` or `https://www.iana.org/` (needs outbound network, retried; a `Tls` error fails at once) | each OS |
| `tests/net_fetch_<os> --selftest` | loopback + redirects + cross-origin + streaming (chunked, SSE, progress, redirect, cancel) + WebSocket (handshake, echo incl. 1 MiB, ping/pong, both closes, cancel, zero leaks) + real HTTPS from a standalone binary | each OS |
| macOS binary | with `MACOSX_DEPLOYMENT_TARGET=13.0`: `scripts/verify-macos-binary.sh` (minos 13.0, system libraries only) and `otool -L` with a grep that fails on `libssl`/`libcrypto`/`libcurl` | macOS arm64 |

Run locally: `moon test net --target native`, `moon test net --target js`, `moon test net/linux --target native`
(Linux needs `libcurl4` and `python3`; the TLS test server is a short Python script the test writes to a temp directory).

**Test isolation.** The generated async test driver runs up to ten tests of a package *concurrently* on one scheduler, but the
native live-object counters (`live_requests`, `live_handles`, `live_websockets`) are process-wide. Every platform test is
therefore wrapped in `@testkit.shared(...)`, and the leak checks (names containing "no leaks") in `@testkit.exclusive(...)`:
an exclusive test waits until no shared test is running, blocks new ones, and may then assert that the counters fall to
**zero**. (Before v0.6.0 the Windows leak check compared against a baseline and needed debug counters to explain a stray
request; see the next section.)

### The v0.5.0 Windows `GET /hang` leftover: what it was

The v0.5.0 Windows leak test occasionally saw one extra live request at its start: a buffered `GET /hang` parked in
`WinHttpSendRequest`, never cancelled (`cancel=0`, both references held). It was **not a leak and not a cancellation problem**:
because tests of one package run concurrently (above), that request belonged to another test (the timeout and cancel
scenarios deliberately park a request on `/hang` with a 60 s timeout) that was legitimately in flight while the leak test took
its snapshot. The counters being process-wide made it look like a stray. The fix is the isolation above: the leak checks now
run alone and assert an absolute zero, and the diagnostics added for the investigation (`debug_stages`, the per-stage counters,
the request registry and the baseline-relative comparison) are gone from `windows.c` / `windows.mbt`.
WinHTTP itself behaved: `WinHttpCloseHandle` aborts a call blocked in `WinHttpSendRequest` / `ReceiveResponse` /
`WebSocketReceive` promptly (the task-cancel scenario asserts < 1.5 s on the Windows runner).
Two Windows observations that are *not* bugs here but worth knowing: `WinHttpCloseHandle` is called from a short helper thread
for WebSocket cancellation (it may wait for the blocked call to unwind, and cancel runs on the UI/async loop thread), and the
WinHTTP connect/receive timeouts are coarse (a 150 ms connect timeout took ~3.5 s to fire on a runner).

## Limits (honest record)

- The Linux backend is exercised in CI on Ubuntu's libcurl (OpenSSL flavour); `libcurl-gnutls` is a fallback that is not tested.
- macOS and Windows shims are validated only by CI runners (`macos-latest` arm64, `windows-latest`); no x86-64 macOS, older
  Windows, proxy-authenticated or intranet (WPAD/NTLM) environment was tried. WinHTTP authentication is disabled on purpose.
- Windows cancellation relies on `WinHttpCloseHandle` aborting a blocked synchronous call; if a stack ignored that, the caller
  would still resume at once but the worker would linger until its timeout (the `live_*` counters in the leak test would show it).
- The real-HTTPS tests depend on the public internet; the self-signed rejection test does not.
- WebSocket: the loopback tests prove the protocol, not interoperability with every server. Not covered: `permessage-deflate`,
  proxies that require authentication, client certificates, very long-lived connections, an IPv6 literal URL on every stack,
  a `wss://` handshake against a *trusted* public server in CI (only the self-signed rejection is exercised; the HTTPS tests
  cover the trust store). Windows: no client `send_ping`, no `Pong` events, a coarse connect timeout, and no quick dead-peer
  detection (the scenarios assert only what WinHTTP promises). macOS: a pong carries no payload and a reply sent after the
  client's close frame can be dropped. The macOS and Windows backends are validated only by CI runners (arm64 macOS,
  `windows-latest`).
- Streams are one-way: no request-body streaming, no automatic SSE reconnect, and the idle timeout is measured by the platform
  stack (Windows/macOS) or by the worker loop (Linux), so its precision is about a few hundred milliseconds. A response that
  is gzip/deflate/br encoded reports no `total_bytes`. A server that drops a chunked stream without its terminating chunk
  is reported as `Network(...)` by libcurl, but `NSURLSession` reports a clean end (the test therefore cuts a `Content-Length`
  body short, which every backend reports as an error). `NSURLSession` may also hold back the first small pieces of a
  response until it has a few hundred bytes unless the content type is one it streams at once (`text/event-stream`, which
  is what `fetch_sse` serves, `application/x-ndjson`); observed in CI with `text/plain`. The streaming tests therefore use
  `text/event-stream` for their incremental-delivery proofs.
- Buffered `send` copies bodies and headers once, and there is no connection reuse across requests (each request
  opens a fresh session/handle, which costs a handshake but keeps requests isolated).
