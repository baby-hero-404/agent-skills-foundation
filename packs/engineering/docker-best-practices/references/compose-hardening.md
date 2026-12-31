# Docker Compose Hardening Reference

Use this reference when creating, reviewing, or hardening `compose.yaml` or `docker-compose.yml` files. Rules map directly to `scripts/check-docker.sh` IDs (`DC*`) where deterministic checks exist.

## 1. Privilege and kernel boundaries (`DC001`, `DC003`, `DC006`–`DC008`, `DC014`)

- Never set `privileged: true` (`DC001`). It disables most isolation and grants near-host-root access.
- Never share host namespaces (`network_mode: host`, `pid: host`, `ipc: host`, `userns_mode: host`) (`DC003`) unless the service genuinely requires host-level inspection and the user approves the exception.
- Always set `security_opt: ["no-new-privileges:true"]` (`DC006`) to block setuid/setgid privilege escalation inside the container.
- Always drop all Linux capabilities with `cap_drop: [ALL]` (`DC007`), then add back only the strict minimum needed in `cap_add`.
- Avoid dangerous capabilities (`SYS_ADMIN`, `NET_ADMIN`, `ALL`, `SYS_PTRACE`, `DAC_OVERRIDE`, `SYS_MODULE`) (`DC008`). For binding ports `< 1024`, prefer listening on an unprivileged port inside the container (`8080`) mapped from host `443:8080` instead of adding `NET_BIND_SERVICE`.
- Never disable kernel security profiles with `seccomp:unconfined` or `apparmor:unconfined` (`DC014`). Use the default profile or a reviewed custom seccomp JSON profile.

## 2. Host mounts and Docker socket (`DC002`)

- Never mount `/var/run/docker.sock` into application containers (`DC002`). Access to the Docker socket is equivalent to unrestricted root on the host. **Mounting it read-only (`:ro`) does NOT make the Docker API read-only**: a process that can connect to the socket can still send mutating API requests to create privileged containers or mount the host root. If an infrastructure component strictly needs Docker metadata, use a restricted API proxy or rootless Docker and record the exception.
- Mount config files, certificates, and init scripts read-only (`:ro`) whenever the container does not modify them.
- Prefer named volumes over broad host bind mounts in production. In local development, restrict bind mounts to the source directory needed for hot reload and keep them in an override file (`compose.override.yaml`).

## 3. Immutable root filesystem and resource limits (`DC010`, `DC011`)

- Set `read_only: true` on application services (`DC010`). Grant writable temporary paths explicitly via `tmpfs` with restrictive mount options (`noexec,nosuid,nodev` and a bounded `size=`). If a runtime needs an executable cache (for example certain package managers), keep that mount narrow and explain why `noexec` is omitted.
- Set `pids_limit` (for example `100`–`512` depending on runtime concurrency) and CPU/memory limits (`mem_limit`/`cpus` or `deploy.resources.limits`) (`DC011`) to contain fork bombs and memory exhaustion. Note that Docker Compose honors `deploy.resources.limits` in modern Compose v2 even outside Swarm; to check the syntax use the command in `references/external-tools.md`, which reads no `.env`.

## 4. Images, secrets, and environment (`DC004`, `DC005`, `DC013`)

- Pin every `image:` to an immutable digest (`repo/image:tag@sha256:...`) or exact version tag; never use `:latest` or omit a tag (`DC005`).
- Never hardcode passwords, tokens, API keys, or connection strings with embedded credentials inside `environment:` (`DC004`). Use Compose `secrets:` (mounted under `/run/secrets/<name>` as read-only files) for production, or pass variable names without literal values (`- API_KEY`) so they inherit from the host environment or runtime secret manager.
- Flag `env_file:` pointing at `.env` (`DC013`): ensure `.env` is in `.gitignore` and `.dockerignore`, provide a sanitized `.env.example` with placeholders, and prefer file-based secrets (`*_FILE` convention) in production because environment variables are visible to child processes and `docker inspect`.

## 5. Networking and exposed ports (`DC009`)

- Bind published development ports to loopback (`127.0.0.1:5432:5432`) instead of `5432:5432` (`DC009`). On Linux, Docker manages its own `iptables`/`nftables` rules ahead of host firewalls such as UFW, so publishing on `0.0.0.0` bypasses UFW `DENY` rules. Note that **Docker Swarm** routing mesh cannot bind a published port to a single host IP—restrict access with external firewalls or ingress controls in Swarm.
- Omit `ports:` completely for internal-only services (databases, Redis, queues, internal APIs) so they are reachable only over Docker networks.
- Segment traffic with dedicated user-defined networks (for example `frontend` and `backend`). Mark data-tier networks `internal: true` so databases and caches cannot make arbitrary outbound internet connections.

## 6. Reliability and separation of environments (`DC012`)

- Use `compose.yaml` as the canonical filename for new projects (avoid legacy `docker-compose.yml` names).
- Define a `healthcheck` (`test`, `interval`, `timeout`, `retries`, `start_period`) on critical services (`DC012`) and gate dependents with `depends_on.<service>.condition: service_healthy`. For `distroless`/`scratch` images without `curl`/`wget`/shell, attach a minimal healthcheck sidecar (`network_mode: "service:<app>"`, tight memory limit such as `32M`, `entrypoint: ["sleep", "infinity"]`) and point dependents at the sidecar.
- Set an explicit `restart:` policy (`unless-stopped` or `on-failure:5`) for long-running services.
- Configure bounded log rotation (`logging.driver: json-file` with `max-size` and `max-file`) so containers cannot fill the host disk.
- Keep local-development settings (source bind mounts, debuggers, exposed DB ports, mail catchers) in `compose.override.yaml` or an explicit `dev` profile, and prefer `develop.watch` (`sync`, `rebuild`, `sync+restart`) over manual bind mounts when supported. Keep `compose.yaml` (and `compose.prod.yaml`) hardened by default.
- Avoid mounting host credential directories (`~/.ssh`, `~/.aws`, `~/.docker`) into containers.
- Treat destructive lifecycle commands carefully: `docker compose down` preserves named volumes, whereas `docker compose down -v` and `docker compose rm -v` delete data irreversibly (and volumes declared `external: true` require standalone `docker volume rm`).

## 7. Control checklist (Compose production baseline)

| Control | Recommended value | Notes |
| --- | --- | --- |
| Non-root user | `user: "1001:1001"` | Matches image `USER` or overrides images that default to root |
| Escalation block | `security_opt: ["no-new-privileges:true"]` | Required baseline |
| Capabilities | `cap_drop: [ALL]` | Add back only justified minimal capabilities |
| Read-only rootfs | `read_only: true` | Pair with narrow `tmpfs` (`noexec,nosuid,nodev`) |
| Process limit | `pids_limit: 200` | Tune per workload |
| Resource limits | `cpus` + `memory` limits | Prevents single-service host exhaustion |
| Networks | `frontend` + `internal: true` `backend` | Isolate databases and internal workers |
| Ports | `127.0.0.1:PORT:PORT` or omitted | Never accidentally publish DB/admin ports on `0.0.0.0` |
| Secrets | Top-level `secrets:` or host-inherited names | Never literal values in Compose YAML |
| Logging | `max-size: "10m"`, `max-file: "3"` | Prevents disk exhaustion |

