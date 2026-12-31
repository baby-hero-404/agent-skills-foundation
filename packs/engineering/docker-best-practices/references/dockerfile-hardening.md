# Dockerfile and `.dockerignore` Hardening Reference

Use this reference when creating, reviewing, or hardening a `Dockerfile` or `.dockerignore`. Rules map directly to `scripts/check-docker.sh` IDs (`DF*`, `DI*`) where deterministic checks exist.

## 1. Base images and pinning (`DF001`, `DF002`)

- Never use `:latest` or omit a tag (`DF001`). Mutable tags can pull breaking or compromised layers without changing the repository.
- Pin production images by immutable digest (`image:version@sha256:<digest>`) (`DF002`). Keep the human-readable tag beside the digest so reviewers know what is pinned and updaters can refresh it.
- Prefer minimal bases (`distroless`, `scratch` for static binaries, or official `-slim` / versioned Alpine) to shrink the CVE surface and remove shells, package managers, and debug tools from runtime images.
- In multi-stage builds, use a full SDK image only in build stages and copy only runtime artifacts into the final stage.
- Check image provenance and architecture support (`linux/amd64`, `linux/arm64`) when pinning digests for multi-platform builds.

## 2. Non-root execution and permissions (`DF003`, `DF012`, `DF013`)

- Create a dedicated system user and group with explicit numeric UID/GID (for example `1001:1001`) and switch with `USER 1001:1001` before `CMD`/`ENTRYPOINT` in the final stage. Numeric IDs work even when distro user names differ or Kubernetes `runAsNonRoot` checks UIDs.
- Give the app user read-only ownership where possible: copy files owned by `root:root` with readable permissions, or use `COPY --chown=1001:1001` only for directories that actually need write access. When using `COPY --link`, `--chown` must use numeric `UID:GID` because `--link` builds an independent layer without named users from prior `RUN` steps.
- Never run `chmod 777` or grant world-writable permissions (`DF012`). Use least-privilege modes (`0644`/`0755`, or `0600`/`0700` for sensitive paths).
- Never add setuid/setgid bits (`chmod 4755`, `u+s`, `g+s`) (`DF013`) or install `sudo`/`su` helpers in runtime images.

## 3. Secrets and build context (`DF004`, `DF007`, `DI001`–`DI003`)

- Never pass credentials, tokens, API keys, or private keys through `ENV`, `ARG`, or `COPY` (`DF004`). Both `ENV` and `ARG` values can persist in image history, metadata, or intermediate layers.
- Use BuildKit secret mounts (`RUN --mount=type=secret,id=...,required=true|false`) for build-time credentials; set `required=true` when the build cannot succeed without the secret, and never echo, expand, or interpolate secret contents (`echo "$(cat /run/secrets/...)"`) into shell arguments visible in `--progress=plain` logs.
- Use BuildKit SSH mounts (`RUN --mount=type=ssh`) for private repositories; never disable verification with `StrictHostKeyChecking=no`, and note that `ssh-keyscan` does not pin host keys across builds—prefer published host key fingerprints in `known_hosts`.
- Keep `.dockerignore` exclusions as defense in depth, not the sole protection against credential leakage. Always maintain a `.dockerignore` at the root of the build context, or `<Dockerfile name>.dockerignore` beside the Dockerfile, which takes precedence (`DI001`), excluding `.env`/`.env.*` (`DI002`), `.git` (`DI003`), SSH/TLS keys (`*.pem`, `*.key`, `id_*`), local dependency caches (`node_modules`, `.venv`, `target`, `dist`), test/coverage output, logs, editor files, and unused Compose/Dockerfile files. The last matching rule wins: `!.env` after `.env*` lets the file back in.
- Order layers from least- to most-frequently changed; for read-only install steps, `RUN --mount=type=bind` lets package managers read lockfiles without writing them into an image layer. Avoid broad `COPY . .` (`DF007`) until `.dockerignore` is verified.

## 4. Safe instructions and supply chain (`DF005`, `DF006`, `DF008`, `DF011`)

- Prefer `COPY` over `ADD`. Avoid `ADD` with remote URLs (`DF005`) because it skips checksum verification and complicates layer caching.
- Avoid piping remote scripts directly to a shell (`curl ... | sh`, `wget ... | bash`) (`DF006`). Download to a temp file, verify its SHA-256 checksum, execute it, and delete the file in the same `RUN` layer.
- For Debian/Ubuntu (`apt-get`), pass `--no-install-recommends`, install pinned versions where feasible, and either remove `/var/lib/apt/lists/*` in the same `RUN` layer (`DF008`) or keep caches outside the image layer with BuildKit `--mount=type=cache,target=/var/cache/apt,sharing=locked --mount=type=cache,target=/var/lib/apt,sharing=locked`. For Alpine (`apk`), use `apk add --no-cache` (or drop `--no-cache` only when `/etc/apk/cache` is cache-mounted with `sharing=locked`).
- Never expose SSH (`EXPOSE 22`) or install `openssh-server` in an application container (`DF011`).
- Use `# syntax=docker/dockerfile:1` when relying on BuildKit features such as `--mount=type=secret`, `--mount=type=bind`, or `--mount=type=cache`.
- Enable strict shell flags (`SHELL ["/bin/bash", "-euo", "pipefail", "-c"]` or `set -eu` for POSIX `sh`) so intermediate failures inside piped `RUN` steps fail the build fast.
- Add OCI metadata labels such as `LABEL org.opencontainers.image.source=...`, generate an SBOM (for example CycloneDX/SPDX) and sign images (for example Sigstore/Cosign or Notary) for production supply-chain traceability.
- Note that running containers are not patched in place: rebuild and redeploy images regularly for OS/dependency CVEs, and patch **host kernel CVEs on the host**, not by rebuilding the image.
- For reproducible builds, use lockfile-enforced installers (`npm ci`, `pip install --require-hashes` or frozen lockfile sync, `go mod download` with `go.sum`).

## 5. Runtime behavior and health (`DF009`, `DF010`)

- Always use JSON exec form for `ENTRYPOINT` and `CMD` (`DF009`), for example `CMD ["node", "dist/server.js"]`. Shell form spawns `/bin/sh -c` as PID 1, which breaks `SIGTERM` forwarding and graceful shutdown.
- Include a `HEALTHCHECK` in the final stage (`DF010`) unless the orchestrator explicitly replaces it. For `distroless` or `scratch` images, do **not** bake `curl`, `wget`, or a shell into the image just for health checks—use a lightweight health flag on the application binary, orchestrator probes, or a constrained healthcheck sidecar in Compose (see `references/compose-hardening.md`).
- Document only required runtime ports with `EXPOSE`; never run a service on privileged ports `< 1024` unless unavoidable.
- Keep one main process per container; separate web apps, workers, and databases into distinct services.

## 6. Runtime patterns (checklist summary)

| Runtime | Build stage pattern | Final stage pattern |
| --- | --- | --- |
| **Node.js** | `node:<ver>-slim@sha256:...`; copy `package.json` + `package-lock.json`; `npm ci`; build; prune dev dependencies (`npm prune --omit=dev`) | Minimal `node:<ver>-slim@sha256:...` (or distroless nodejs); `NODE_ENV=production`; `USER 1001:1001`; copy `dist/` and prod `node_modules/`; exec `CMD ["node", "dist/server.js"]` |
| **Python** | `python:<ver>-slim@sha256:...`; build wheels or virtual environment under `/opt/venv` using frozen lockfile / hashes | `python:<ver>-slim@sha256:...`; `PYTHONDONTWRITEBYTECODE=1`, `PYTHONUNBUFFERED=1`; copy `/opt/venv` and app code; `USER 1001:1001`; exec `CMD ["/opt/venv/bin/gunicorn", ...]` |
| **Go** | `golang:<ver>@sha256:...`; copy `go.mod` + `go.sum`; `go mod download`; `CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /out/app` | `gcr.io/distroless/static-debian12:nonroot@sha256:...` or `scratch`; copy `/out/app`; `USER 65532:65532`; exec `ENTRYPOINT ["/app"]` |

Always replace placeholders with real pinned digests fetched or confirmed for the project's target version and architecture.

