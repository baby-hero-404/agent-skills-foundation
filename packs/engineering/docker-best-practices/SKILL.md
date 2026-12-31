---
name: docker-best-practices
description: Writes, reviews, and hardens Dockerfiles, .dockerignore files, and Docker Compose configurations (compose.yaml, docker-compose.yml) for security and reliability. Runs an offline static checker and optional pre-installed read-only linters (hadolint, trivy, docker compose config). Use when creating, auditing, or improving container builds, multi-stage Dockerfiles, Compose stacks, or container security posture. Not for Kubernetes manifests, Terraform, or cloud IAM reviews.
metadata:
  version: "0.1.0"
---

# Docker Best Practices

Produce minimal, reproducible, least-privilege `Dockerfile`, `.dockerignore`, and Docker Compose configurations, and report verifiable security findings with `file:line` evidence.

## When not to use

- Kubernetes manifests, Helm charts, or cloud IAM/Terraform configs: this skill covers only `Dockerfile`, `.dockerignore`, and Docker Compose files.
- General application code diffs with no container files: use a code-review skill if installed.
- Reading or modifying runtime secrets, `.env` values, or Docker registry credentials.

## Read only the references the task needs

Read each reference whose topic the task touches after Step 1.

| The task or files touch | Read |
| --- | --- |
| `Dockerfile`, multi-stage builds, base images, BuildKit secrets, `.dockerignore` | [references/dockerfile-hardening.md](references/dockerfile-hardening.md) |
| `compose.yaml`, `docker-compose.yml`, capabilities, mounts, networks, ports, secrets | [references/compose-hardening.md](references/compose-hardening.md) |
| Optional pre-installed linters (`hadolint`, `trivy`, `docker compose config` without env files) | [references/external-tools.md](references/external-tools.md) |

## Review only

When the user asks only for a review or audit, change nothing: no edits, no new files, no auto-fixers. Read the target files first, run the static check script and any pre-installed read-only tool in Step 3, verify each `file:line` against the file itself, and report findings sorted by severity (`HIGH`, `MEDIUM`, `LOW`). Distinguish observed tool output from manual judgment and unrun checks.

## Steps

1. **Read the current state first.** Inspect existing `Dockerfile*`, `*.Dockerfile`, `.dockerignore`, `compose*.yml`/`*.yaml`, `docker-compose*.yml`/`*.yaml`, `.gitignore`, and CI/build config in scope. Identify the target runtime, base image, writable paths, exposed ports, and whether the file is for local development or production. Never open `.env` files or credential stores; inspect `.env.example` or variable names referenced in Compose/code instead.
2. **Load only the matching references** from the table above. Reuse existing project conventions (base image family, UID/GID, registry mirror, network names, override files) rather than inventing parallel ones.
3. **Run the offline static check** before and (when editing) after changes:

   ```bash
   bash scripts/check-docker.sh [--context <build-context>] <file-or-dir>...
   ```

   Pass `--context` when the Dockerfile lies outside the root of its build context, for example `docker/Dockerfile` built with `context: .`.

   If `scripts/check-docker.sh` is missing or fails with exit code `64`, report it and stop—never simulate its rule checks by hand. Exit status `0` means no `HIGH`/`MEDIUM` findings; `1` means `HIGH` or `MEDIUM` findings were reported; `2` means a file or folder could not be read, so the result is incomplete: name what was not read; `64` means invalid usage or a missing path.
4. **Optionally run pre-installed read-only tools** listed in [references/external-tools.md](references/external-tools.md) (`command -v` to detect; never install missing tools). Report exact tool names, commands, and exit status, or `not installed`.
5. **Apply hardening or draft findings.**
   - **Dockerfile & `.dockerignore`:** pinned immutable digest (`@sha256:`) or exact version tag, minimal base image, multi-stage build, non-root numeric `USER` in the final stage, no secrets in `ARG`/`ENV`/layers (use BuildKit `--mount=type=secret`), `COPY` instead of remote `ADD`, package manager cache cleanup, exec-form `CMD`/`ENTRYPOINT`, `HEALTHCHECK`, and `.dockerignore` excluding `.env*`, `.git`, keys, and build artifacts.
   - **Docker Compose:** `no-new-privileges:true`, `cap_drop: [ALL]` with minimal `cap_add`, `read_only: true` with explicit `tmpfs` mounts, `pids_limit` and resource limits, loopback-only port bindings (`127.0.0.1:HOST:CONTAINER`) or no published port for internal services, segmented networks (`internal: true` for databases/caches), no `privileged: true`, no host namespaces (`network_mode`/`pid`/`ipc`/`userns_mode: host`), no `seccomp:unconfined`/`apparmor:unconfined`, no Docker socket mount unless explicitly justified, and Compose secrets instead of hardcoded values.
   - Separate local-development overrides (hot reload, debug ports) from production hardening instead of relaxing production defaults.
6. **Verify the result.** Re-run `scripts/check-docker.sh` (and any pre-installed read-only tool used in Step 4) on the edited files. Open or diff changed files to confirm every claim matches actual lines. List any remaining justified exceptions (for example a dev bind mount or required `NET_BIND_SERVICE` capability) explicitly with the reason.

## When to stop and ask

- Before installing any dependency or tool (`hadolint`, `trivy`, `dockle`, `dive`, Docker Engine, or any image/package added to a container build).
- Before running any command not named by the user or this skill: this skill runs only `scripts/check-docker.sh`, `command -v`, and the read-only checks in [references/external-tools.md](references/external-tools.md). Building images (`docker build`), `docker build --check` (it contacts the registry), `docker compose config` without the flags given there (it reads `.env`), `docker pull`, `docker run`, `docker exec`, `docker compose up`, `docker compose down`, and network vulnerability scans require a yes first.
- Before any effect outside the workspace: writing outside the repository, pushing images to a registry, changing Docker daemon or host security settings, or sending files/configs to an external service.
- Before reading or copying potential secrets: `.env` files, private keys, certificates, `~/.docker/config.json`, or token files. Use `.env.example` or variable names instead; never place real secret values in Dockerfiles, Compose files, logs, or replies.
- Before anything that cannot be undone: deleting files, overwriting files the task did not target, running `docker compose down -v`, removing volumes/images/containers, or editing files during a review-only request.

## Output

Use this structure for both reviews and hardening changes:

```text
Mode: <review-only | create | harden>
Scope: <files checked or changed>
Static check: scripts/check-docker.sh -> <exit code and summary line>
External tools: <tool: result or "not installed">

Findings / Changes (confirmed issues — concrete risk or misconfiguration):
- [<SEVERITY> <RULE-ID>] <file>:<line> - <issue and fix or remaining reason>

Hardening notes (defense-in-depth recommendations, for example digest pinning or HEALTHCHECK):
- [<RULE-ID>] <file>:<line> - <recommendation and trade-off; or "none">

Exceptions (justified):
- <control relaxed, environment, and reason; or "none">

Not run / limits:
- <runtime checks not executed, such as image build, CVE scan, container startup, or host kernel patching>
```

## Edge cases

- **No `.dockerignore` for the build context:** create one only in create/harden mode; in review-only mode report `DI001`.
- **Single Dockerfile with dev and prod needs:** use named multi-stage targets (`dev`, `build`, `production`) so production does not ship dev tools or debuggers.
- **Third-party image needs a writable path under `read_only: true`:** add minimal `tmpfs` mounts with `noexec,nosuid,nodev` (except paths that must execute) instead of removing `read_only: true`.
- **Docker socket required (for example a reverse proxy):** stop and explain that even a read-only mount (`/var/run/docker.sock:ro`) does not make the Docker API read-only and remains equivalent to host root; offer a restricted API proxy or rootless alternative before proceeding.
- **Kernel CVE reported in an image scan:** note that containers share the host kernel, so host kernel CVEs must be patched on the host rather than by rebuilding the image.
- **Missing external tools (`hadolint`, `trivy`, `docker`):** rely on `scripts/check-docker.sh`, report the missing tools as `not installed`, and never install them without asking.

