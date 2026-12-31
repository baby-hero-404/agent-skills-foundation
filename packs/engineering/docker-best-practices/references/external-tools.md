# Optional Pre-Installed External Tools Reference

Use this reference after running `scripts/check-docker.sh`. Only invoke tools that are already installed on the machine; never install, upgrade, or download a tool without the user's explicit permission.

## 1. Detection

Check availability with `command -v` before invoking any external tool:

```bash
for t in hadolint trivy docker dockle dive; do command -v "$t" >/dev/null && echo "$t: installed" || echo "$t: not installed"; done
```

If a tool reports `not installed`, record `<tool>: not installed` in the output and continue with the available checks.

## 2. Allowed read-only commands

Run only the commands below when the corresponding tool is installed and the target file exists. Do not pass write, push, pull, build-output, or network-download flags without asking first.

| Tool | Read-only command | What it checks | Exit codes |
| --- | --- | --- | --- |
| `hadolint` | `hadolint <Dockerfile>` | Dockerfile lint rules (`DL*`), shellcheck rules (`SC*`) for `RUN` instructions | `0` clean; non-zero findings or parse error |
| `trivy` | `trivy config --offline-scan --skip-check-update <dir>` | Dockerfile and Compose misconfigurations (`DS*`, `AVD-DS-*`) without downloading checks | `0` clean (or per `--exit-code`); non-zero on error/findings |
| `docker` (Compose) | `docker compose --env-file /dev/null -f <compose-file> config --quiet --no-env-resolution` | YAML syntax, interpolation structure, schema validity (does not start containers, opens no `.env` and no `env_file`) | `0` valid; non-zero invalid config or unsupported flag |

Notes (reference versions checked 2026-12-31: `hadolint v2.20.0`, `trivy v0.77.0`, Compose `v5.8.1`, Buildx `v0.15+` for `--check`; confirm flags against the locally installed version):
- `--quiet` hides only the output. Without `--env-file /dev/null`, `docker compose config` opens the `.env` beside the project, and without `--no-env-resolution` it opens every `env_file`; both are secret reads that need a yes first. Never drop these flags or `--quiet`. If the installed Compose rejects a flag, report that and stop this check. Unset variables then give a warning, and a required one (`${NAME:?}`) an error: that is the effect of the flags, not a finding. Read warnings before you quote them; they can hold sensitive details.
- For `trivy config`, always pass `--offline-scan --skip-check-update` so the check does not contact remote registries or update check bundles silently. If the local Trivy version rejects those flags or has no cached checks, report the error and stop that tool check instead of dropping the offline flags.
- `docker build --check` runs no build step, but it is not offline: it can log in to the registry and load base image metadata (the example in the [Docker documentation](https://docs.docker.com/build/checks/) shows both). It is therefore in section 3. After a yes, confirm the installed Buildx supports `--check` first (or handle the error cleanly); never fall back to running `docker build` without `--check`.

## 3. Commands requiring explicit user approval

Always stop and ask before running:
- `docker build --check` (contacts the registry, with the stored login)
- `docker compose config` in any form other than the one in section 2 (reads `.env` and `env_file`)
- `docker build`, `docker pull`, `docker run`, `docker exec`, `docker push`
- `docker compose up`, `docker compose down` (especially `-v`), `docker system prune`
- `trivy image <ref>` or `dockle <image>` (pulls or reads daemon images and may trigger network CVE DB downloads)
- `dive <image>` (inspects an existing daemon image interactively)
- Any installer (`brew`, `apt`, `apk`, `curl | sh`, `go install`, package managers)

## 4. Mapping common external findings to fixes

| Finding pattern | Meaning | Typical fix |
| --- | --- | --- |
| `hadolint DL3006` / `DL3007` | Unpinned tag or `:latest` | Pin version tag and `@sha256:` digest |
| `hadolint DL3008` / `DL3018` | Unpinned `apt-get` / `apk` packages | Pin versions when reproducible builds matter and document update policy |
| `hadolint DL3009` / `DL3015` | Missing apt list cleanup or `--no-install-recommends` | Add `--no-install-recommends` and `rm -rf /var/lib/apt/lists/*` in the same `RUN` |
| `hadolint DL3020` | `ADD` used for local files/archives | Replace with `COPY` unless tar extraction is explicitly needed |
| `hadolint DL3025` | Shell form `CMD`/`ENTRYPOINT` | Switch to JSON exec array |
| `hadolint DL4006` | Pipe without `pipefail` | Set `SHELL ["/bin/bash", "-o", "pipefail", "-c"]` or avoid unsafe pipes |
| `trivy AVD-DS-0002` | Image runs as root | Add numeric non-root `USER` in the final stage |
| `trivy AVD-DS-0026` | Missing `HEALTHCHECK` | Add `HEALTHCHECK` or document orchestrator probe exception |

