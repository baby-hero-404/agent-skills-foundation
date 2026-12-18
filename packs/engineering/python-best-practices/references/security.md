# Security

Load this when the code handles outside input (requests, uploads, files, messages, environment), secrets, passwords or tokens, logs request data, deserializes data, runs subprocesses, builds SQL, or opens a path a user names. Use the security libraries the project already has; adding one is a dependency question.

## Rules

1. Everything from outside the process is untrusted until it is validated where it enters: type, length, range and allowed values. Reject bad input instead of trying to clean it.
2. Secrets come from the environment or the project's secret store, never from literals in code or committed files. Never log, print or return a secret, or put it in an exception message or a URL.
3. Tokens, reset codes and keys come from the `secrets` module (`secrets.token_urlsafe`), never from `random`.
4. Compare secrets, signatures and tokens with `hmac.compare_digest` (also available as `secrets.compare_digest`), never with `==`, whose time depends on how much matches. For `str` arguments it accepts only ASCII; encode both sides to bytes when they may hold other characters.
5. Store passwords with a slow, salted password hash, never MD5 or a plain SHA hash. Use the library the project already has; the standard library offers `hashlib.scrypt` and `hashlib.pbkdf2_hmac`. OWASP's minimums, checked on 2026-12-18 (keep the project's values when they are stronger, and check the source again before quoting them as current):
   - Argon2id, preferred: 19 MiB of memory, 2 iterations, parallelism 1.
   - scrypt, when Argon2id is not available: N = 2^17, r = 8, p = 1. With `hashlib.scrypt`, pass a `maxmem` above what the parameters need (about 128 × N × r bytes, a little over 128 MiB here): the OpenSSL default limit is 32 MiB, so without it the call raises `ValueError`.
   - bcrypt, for existing systems: work factor 10 or more; it uses only the first 72 bytes of a password.
   - PBKDF2, only where FIPS-140 compliance requires it: HMAC-SHA-256 with at least 600,000 iterations.
6. Never deserialize untrusted data with `pickle`, `marshal` or `shelve`, or with a loader built on them; loading a pickle can run arbitrary code. Use JSON or another data-only format and validate the result. For YAML use `yaml.safe_load`. Never `eval` or `exec` input; `ast.literal_eval` parses Python literals.
7. SQL uses bound parameters in the driver's placeholder style, never f-strings, `%` or `+`. A subprocess takes a list of arguments with no `shell=True` when any part comes from outside.
8. A path a user names is resolved and checked to stay inside the allowed directory (`Path.resolve()` then `is_relative_to`, 3.9 and later) before it is opened.
9. Network calls keep TLS verification on and have a timeout.
10. Temporary files come from `tempfile.NamedTemporaryFile`, `mkstemp` or `TemporaryDirectory`, never `mktemp`.

## Logging without leaking

- Log identifiers, not credentials: never log `Authorization` or `Cookie` headers, request bodies with passwords, full card numbers, or URLs that carry a key in the query string. Log chosen fields, or redact before logging.
- Exception messages and tracebacks can carry a secret, for example a URL with a key or a connection string with a password. Check what `logger.exception` and a re-raised error will print.
- A secret that already reached a log, a repository or an error report counts as exposed: recommend rotating it. Deleting the line is not enough.

## Anti-patterns

| Unsafe | Safer |
| --- | --- |
| `pickle.loads(uploaded_bytes)` | `json.loads(...)`, then validate the fields |
| `yaml.load(text, Loader=yaml.Loader)` | `yaml.safe_load(text)` |
| `subprocess.run(f"convert {name} out.png", shell=True)` | `subprocess.run(["convert", name, "out.png"], check=True)`, after checking `name` |
| `cursor.execute(f"... WHERE email = '{email}'")` | `cursor.execute("... WHERE email = %s", (email,))`, in the driver's placeholder style |
| `if token == expected:` | `if hmac.compare_digest(token, expected):` |
| `requests.get(url, verify=False)` | keep verification on and pass `timeout=` |

## Verification

- Point to the exact sink line, say what an attacker controls there and what they gain (code execution, reading data, acting as another user).
- Name the project's security linter if it configures one (for example Ruff's `S` rules or Bandit); do not add one without asking.
- Propose a test that sends hostile input (a path with `../`, a shell metacharacter, a wrong token of the right length) and asserts that it is rejected.

## Sources

Python documentation: [pickle](https://docs.python.org/3/library/pickle.html) (security warning), [secrets](https://docs.python.org/3/library/secrets.html), [hmac.compare_digest](https://docs.python.org/3/library/hmac.html#hmac.compare_digest), [subprocess security considerations](https://docs.python.org/3/library/subprocess.html#security-considerations). OWASP [Password Storage Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html). The ASCII limit of `compare_digest`, the URL in `requests` error messages and the OWASP minimums were checked on 2026-12-18.
