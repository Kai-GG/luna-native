# Native HTTP / HTTPS (`net/`)

> 摘要（中文）：`net/` 提供跨平台的异步 HTTP/HTTPS 客户端。可移植部分（类型、URL 解析、重定向策略、Mock）是纯 MoonBit，
> 在 `native` 与 `js` 目标上都能无界面测试；三个平台各有一个原生后端——macOS 用 `NSURLSession`，Windows 用 `WinHTTP`
> （Schannel），Linux 用 `libcurl`（运行时 `dlopen`）——都使用系统 TLS 与系统代理，macOS 与 Windows 不依赖 OpenSSL。
> 平台层只发**单跳**请求（自动重定向关闭），重定向由 MoonBit 统一处理并在跨源时剥离凭据。请求在原生线程里执行，
> 通过管道唤醒 `core/async` 任务，所以等待请求永远不会卡住界面事件循环，任务被取消时请求立即中止。

This fills the gap noted in [`architecture.md` §5.2](architecture.md): `core/async/http` speaks HTTPS through OpenSSL
(`libssl`/`libcrypto`, loaded at run time) on Linux and macOS, so a standalone macOS `.app` had no TLS stack unless it
shipped OpenSSL. `net/` uses each OS's own stack instead.

## Packages

```
net/            portable: HttpMethod, HttpRequest, HttpResponse, HttpError, RedirectPolicy, CancelToken,
                Url (parse / resolve), the HttpClient trait, `send` (the redirect engine), MockHttpClient
                -> native AND js targets, imports no other Luna package
net/native      native only: the `Shim` C-ABI trait and NativeClient[S] (pipe + core/async glue)
net/linux       libcurl shim (linux.c)        net/macos   NSURLSession shim (macos.c)
net/windows     WinHTTP shim (windows.c)
net/testkit     loopback HTTP server, TLS test server and the integration scenarios every backend must pass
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
| Cancel | `curl_multi_wakeup`, transfer removed | `-[NSURLSessionTask cancel]` | `WinHttpCloseHandle` on the in-flight handles |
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
- **No streaming.** The body is buffered in memory up to `max_response_bytes` (abort as soon as it is exceeded, so a hostile
  3 GB response costs at most the cap). There is no request-body streaming or upload progress.
- No client certificates, custom CA bundles, certificate pinning or HTTP/2-specific controls; they come from the system
  configuration.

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
| `net/*_wbtest.mbt` (36 tests) | URL parsing and resolution, header lookup, redirects 301/302/303/307/308, cross-origin stripping, loops, `Manual`, byte cap, header injection, mock, cancel token | Linux native + JS; macOS and Windows native |
| `net/<os>/*_wbtest.mbt` (19 each, the same `net/testkit` scenarios) | loopback server: GET, POST + custom headers and body, 1 MiB body, PUT/PATCH/DELETE/custom/HEAD, 4xx/5xx, redirects (method rewriting, cross-origin credential stripping), loop, byte cap (5000 / 5001 / 3 MB), timeout, refused connection, bad URLs, no cookie leak, non-blocking concurrency, task cancel, token cancel, leak check | each OS, on its own backend |
| HTTPS | a self-signed TLS server must fail with `HttpError::Tls` (checked for `127.0.0.1` and `localhost`); a real handshake with certificate validation against the system trust store succeeds for `https://example.com/` or `https://www.iana.org/` (needs outbound network, retried; a `Tls` error fails at once) | each OS |
| `tests/net_fetch_<os> --selftest` | loopback + redirects + cross-origin + real HTTPS from a standalone binary | each OS |
| macOS binary | with `MACOSX_DEPLOYMENT_TARGET=13.0`: `scripts/verify-macos-binary.sh` (minos 13.0, system libraries only) and `otool -L` with a grep that fails on `libssl`/`libcrypto`/`libcurl` | macOS arm64 |

Run locally: `moon test net --target native`, `moon test net --target js`, `moon test net/linux --target native`
(Linux needs `libcurl4` and `python3`; the TLS test server is a short Python script the test writes to a temp directory).

## Limits (honest record)

- The Linux backend is exercised in CI on Ubuntu's libcurl (OpenSSL flavour); `libcurl-gnutls` is a fallback that is not tested.
- macOS and Windows shims are validated only by CI runners (`macos-latest` arm64, `windows-latest`); no x86-64 macOS, older
  Windows, proxy-authenticated or intranet (WPAD/NTLM) environment was tried. WinHTTP authentication is disabled on purpose.
- Windows cancellation relies on `WinHttpCloseHandle` aborting a blocked synchronous call; if a stack ignored that, the caller
  would still resume at once but the worker would linger until its timeout (the `live_*` counters in the leak test would show it).
- The real-HTTPS tests depend on the public internet; the self-signed rejection test does not.
- Responses are buffered, bodies and headers are copied once, and there is no connection reuse across requests (each request
  opens a fresh session/handle, which costs a handshake but keeps requests isolated).
