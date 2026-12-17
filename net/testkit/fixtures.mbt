///|
/// A throw-away self-signed certificate (CN=localhost, SAN localhost and
/// 127.0.0.1, ECDSA P-256) and its key, used **only** by these tests to prove a
/// native TLS stack rejects an untrusted certificate. They protect nothing and
/// match no real service; the key is not a secret.
let test_cert_pem : String =
  #|-----BEGIN CERTIFICATE-----
  #|MIIB2jCCAX+gAwIBAgIUJwq/q26sYqQw7txwIDmIx+6LOxMwCgYIKoZIzj0EAwIw
  #|NDESMBAGA1UEAwwJbG9jYWxob3N0MR4wHAYDVQQKDBVsdW5hLW5hdGl2ZSB0ZXN0
  #|IG9ubHkwHhcNMjYxMjE3MDMwMDQ2WhcNMzYxMjE0MDMwMDQ2WjA0MRIwEAYDVQQD
  #|DAlsb2NhbGhvc3QxHjAcBgNVBAoMFWx1bmEtbmF0aXZlIHRlc3Qgb25seTBZMBMG
  #|ByqGSM49AgEGCCqGSM49AwEHA0IABAUUizwnoEbXBfGHxhQkTLYtcNIWnf69o4T8
  #|Y1MY+NYU4tfe+UbVH6lPTlHNXkCvH/ygXuw0J0eYb0/bcrghULWjbzBtMB0GA1Ud
  #|DgQWBBR8J2RHZkcD5haaV+U8UNJ8gqAcZDAfBgNVHSMEGDAWgBR8J2RHZkcD5haa
  #|V+U8UNJ8gqAcZDAPBgNVHRMBAf8EBTADAQH/MBoGA1UdEQQTMBGCCWxvY2FsaG9z
  #|dIcEfwAAATAKBggqhkjOPQQDAgNJADBGAiEA4LYB/zTB+2QwBz9QUW0ZojnzJZuG
  #|lW/1Qx8eXRBADpQCIQDFR9m2mj2OzX2tT6IK9ZsezYYrILAIUfi8+qLeIEo3FQ==
  #|-----END CERTIFICATE-----
  #|

///|
let test_key_pem : String =
  #|-----BEGIN PRIVATE KEY-----
  #|MIGHAgEAMBMGByqGSM49AgEGCCqGSM49AwEHBG0wawIBAQQglFBPP1r74/MmvdZH
  #|YuwykNlnLXGPikF5e8loPfd68JihRANCAAQFFIs8J6BG1wXxh8YUJEy2LXDSFp3+
  #|vaOE/GNTGPjWFOLX3vlG1R+pT05RzV5Arx/8oF7sNCdHmG9P23K4IVC1
  #|-----END PRIVATE KEY-----
  #|

///|
/// A tiny TLS server for the tests: prints its port, then answers every
/// handshake that completes with a one-line HTTP response.
let tls_server_py : String =
  #|import socket, ssl, sys, threading
  #|ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
  #|ctx.load_cert_chain(sys.argv[1], sys.argv[2])
  #|srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
  #|srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
  #|srv.bind(("127.0.0.1", 0))
  #|srv.listen(32)
  #|print(srv.getsockname()[1], flush=True)
  #|def serve(c):
  #|    try:
  #|        c.settimeout(10)
  #|        s = ctx.wrap_socket(c, server_side=True)
  #|        s.recv(4096)
  #|        s.sendall(b"HTTP/1.1 200 OK\r\nContent-Length: 2\r\nConnection: close\r\n\r\nok")
  #|        s.close()
  #|    except Exception:
  #|        try: c.close()
  #|        except Exception: pass
  #|while True:
  #|    c, _ = srv.accept()
  #|    threading.Thread(target=serve, args=(c,), daemon=True).start()
  #|
