#!/usr/bin/env bash
# Tests for packs/engineering/docker-best-practices/scripts/check-docker.sh
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/../../../.." && pwd)"
SCRIPT="$REPO_ROOT/packs/engineering/docker-best-practices/scripts/check-docker.sh"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

fail() { echo "FAIL: $*" >&2; exit 1; }
assert_contains() {
  local haystack="$1" needle="$2" label="$3"
  grep -qF -- "$needle" <<< "$haystack" || fail "$label: expected to contain '$needle'; got:\n$haystack"
}
assert_not_contains() {
  local haystack="$1" needle="$2" label="$3"
  if grep -qF -- "$needle" <<< "$haystack"; then
    fail "$label: expected NOT to contain '$needle'; got:\n$haystack"
  fi
}

# 1. Insecure fixture (Dockerfile + missing .dockerignore + insecure compose.yaml)
mkdir -p "$TMP/bad"
cat > "$TMP/bad/Dockerfile" <<'EOF'
FROM node:latest
ENV API_KEY=sk-live-secret123
ADD https://example.com/tool.tar.gz /tmp/
RUN curl -fsSL https://example.com/install.sh | sh
RUN apt-get update && apt-get install -y curl openssh-server && chmod 777 /tmp/app
COPY . .
EXPOSE 22
CMD node server.js
EOF

cat > "$TMP/bad/compose.yaml" <<'EOF'
services:
  app:
    image: myapp:latest
    privileged: true
    network_mode: host
    cap_add:
      - SYS_ADMIN
    security_opt:
      - seccomp:unconfined
    env_file:
      - .env
    environment:
      DB_PASSWORD: supersecretvalue
    ports:
      - "8080:8080"
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock
EOF

set +e
out_bad="$(bash "$SCRIPT" "$TMP/bad" 2>&1)"
rc_bad=$?
set -e
[ "$rc_bad" -eq 1 ] || fail "case 1: expected exit 1, got $rc_bad"
for code in DF001 DF003 DF004 DF005 DF006 DF007 DF008 DF009 DF010 DF011 DF012 DI001 DC001 DC002 DC003 DC004 DC005 DC006 DC007 DC008 DC009 DC010 DC011 DC012 DC013 DC014; do
  assert_contains "$out_bad" " $code " "case 1 ($code)"
done
assert_contains "$out_bad" "files=2 high=12 medium=11 low=5" "case 1 summary"

# 2. Hardened fixture
mkdir -p "$TMP/good"
cat > "$TMP/good/.dockerignore" <<'EOF'
.git
.env
.env.*
node_modules
EOF
cat > "$TMP/good/Dockerfile" <<'EOF'
FROM node:22.12-slim@sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa AS deps
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci

FROM node:22.12-slim@sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb AS runner
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY dist ./dist
USER 1001:1001
HEALTHCHECK --interval=30s --timeout=3s CMD ["node", "-e", "process.exit(0)"]
CMD ["node", "dist/server.js"]
EOF
cat > "$TMP/good/compose.yaml" <<'EOF'
services:
  app:
    image: ghcr.io/org/app:1.0.0@sha256:cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc
    user: "1001:1001"
    read_only: true
    security_opt:
      - no-new-privileges:true
    cap_drop:
      - ALL
    pids_limit: 200
    environment:
      - API_KEY
      - DB_URL=${DB_URL}
    ports:
      - "127.0.0.1:8080:8080"
    healthcheck:
      test: ["CMD", "true"]
      interval: 30s
EOF

set +e
out_good="$(bash "$SCRIPT" "$TMP/good" 2>&1)"
rc_good=$?
set -e
[ "$rc_good" -eq 0 ] || fail "case 2: expected exit 0, got $rc_good; output:\n$out_good"
assert_contains "$out_good" "files=3 high=0 medium=0 low=0" "case 2 summary"

# 3. Multi-stage root builder + non-root final stage (no DF001/DF002/DF003 false positives)
mkdir -p "$TMP/multi"
cat > "$TMP/multi/.dockerignore" <<'EOF'
.git
.env*
EOF
cat > "$TMP/multi/Dockerfile" <<'EOF'
FROM golang:1.23.4@sha256:1111111111111111111111111111111111111111111111111111111111111111 AS builder
USER root
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download

FROM gcr.io/distroless/static-debian12:nonroot@sha256:2222222222222222222222222222222222222222222222222222222222222222 AS final
COPY --from=builder /src/app /app
USER 65532:65532
HEALTHCHECK CMD ["/app", "--health"]
ENTRYPOINT ["/app"]
EOF

set +e
out_multi="$(bash "$SCRIPT" "$TMP/multi" 2>&1)"
rc_multi=$?
set -e
[ "$rc_multi" -eq 0 ] || fail "case 3: expected exit 0, got $rc_multi; output:\n$out_multi"
assert_not_contains "$out_multi" "DF001" "case 3 no DF001"
assert_not_contains "$out_multi" "DF002" "case 3 no DF002"
assert_not_contains "$out_multi" "DF003" "case 3 no DF003"
assert_contains "$out_multi" "files=2 high=0 medium=0 low=0" "case 3 summary"

# 4. Incomplete .dockerignore (present, missing .env and .git)
mkdir -p "$TMP/ignore_bad"
cat > "$TMP/ignore_bad/.dockerignore" <<'EOF'
node_modules
dist
EOF
cat > "$TMP/ignore_bad/Dockerfile" <<'EOF'
FROM node:22.12-slim@sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
USER 1001:1001
HEALTHCHECK CMD ["true"]
CMD ["node", "server.js"]
EOF

set +e
out_ign="$(bash "$SCRIPT" "$TMP/ignore_bad" 2>&1)"
rc_ign=$?
set -e
[ "$rc_ign" -eq 1 ] || fail "case 4: expected exit 1, got $rc_ign"
assert_not_contains "$out_ign" "DI001" "case 4 no DI001"
assert_contains "$out_ign" "DI002" "case 4 DI002"
assert_contains "$out_ign" "DI003" "case 4 DI003"

# 5. --warn-only exits 0 even with HIGH findings
set +e
out_warn="$(bash "$SCRIPT" --warn-only "$TMP/bad" 2>&1)"
rc_warn=$?
set -e
[ "$rc_warn" -eq 0 ] || fail "case 5: expected exit 0 with --warn-only, got $rc_warn"
assert_contains "$out_warn" "HIGH DF001" "case 5 still reports findings"
assert_contains "$out_warn" "files=2 high=12 medium=11 low=5" "case 5 summary"

# 6. Missing path / missing args exit 64
set +e
err_noargs="$(bash "$SCRIPT" 2>&1)"
rc_noargs=$?
err_missing="$(bash "$SCRIPT" "$TMP/does-not-exist" 2>&1)"
rc_missing=$?
set -e
[ "$rc_noargs" -eq 64 ] || fail "case 6a: expected exit 64, got $rc_noargs"
assert_contains "$err_noargs" "missing target" "case 6a message"
[ "$rc_missing" -eq 64 ] || fail "case 6b: expected exit 64, got $rc_missing"
assert_contains "$err_missing" "path not found" "case 6b message"

# 7. BuildKit apt cache mount does not trigger DF008 cleanup false positive
mkdir -p "$TMP/cache_mount"
cat > "$TMP/cache_mount/.dockerignore" <<'EOF'
.git
.env*
EOF
cat > "$TMP/cache_mount/Dockerfile" <<'EOF'
FROM debian:12-slim@sha256:dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
RUN --mount=type=cache,target=/var/cache/apt,sharing=locked --mount=type=cache,target=/var/lib/apt,sharing=locked apt-get update && apt-get install -y --no-install-recommends ca-certificates
USER 1001:1001
HEALTHCHECK CMD ["true"]
CMD ["/bin/true"]
EOF

set +e
out_cache="$(bash "$SCRIPT" "$TMP/cache_mount" 2>&1)"
rc_cache=$?
set -e
[ "$rc_cache" -eq 0 ] || fail "case 7: expected exit 0, got $rc_cache; output:\n$out_cache"
assert_not_contains "$out_cache" "DF008" "case 7 no DF008"
assert_contains "$out_cache" "files=2 high=0 medium=0 low=0" "case 7 summary"

# 8. setuid/setgid chmod triggers HIGH DF013
mkdir -p "$TMP/suid"
cat > "$TMP/suid/.dockerignore" <<'EOF'
.git
.env*
EOF
cat > "$TMP/suid/Dockerfile" <<'EOF'
FROM debian:12-slim@sha256:eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee
RUN chmod 4755 /usr/local/bin/helper
USER 1001:1001
HEALTHCHECK CMD ["true"]
CMD ["/bin/true"]
EOF

set +e
out_suid="$(bash "$SCRIPT" "$TMP/suid" 2>&1)"
rc_suid=$?
set -e
[ "$rc_suid" -eq 1 ] || fail "case 8: expected exit 1, got $rc_suid"
assert_contains "$out_suid" "HIGH DF013" "case 8 DF013"

# 9. Review findings of 2026-12-31: forms that used to pass unseen, each with its accepted counterpart.
D="$TMP/r"; mkdir -p "$D"
P=sha256:ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff
scan() { set +e; out="$(bash "$SCRIPT" "$@" 2>&1)"; rc=$?; set -e; }
hit() { assert_contains "$out" " $1 " "case 9: $2"; }
miss() { assert_not_contains "$out" " $1 " "case 9: $2"; }
service() { { printf 'services:\n  a:\n    image: x:1@%s\n' "$P"; printf '%s\n' "$@"; } > "$D/compose.yaml"; scan "$D/compose.yaml"; }
docker_file() { { printf 'FROM x:1@%s\n' "$P"; printf '%s\n' "$@"; } > "$D/Dockerfile"; scan "$D/Dockerfile"; }

service '    env_file: [.env]'; hit DC013 "inline env_file"
service '    env_file: [".env.example", app.env]'; miss DC013 "inline env_file without .env"
service '    env_file:' '      - path: .env' '        required: false'; hit DC013 "env_file with path"
service '    volumes: ["data:/d", "/var/run/docker.sock:/var/run/docker.sock"]'; hit DC002 "inline volumes"
service '    volumes: [' '      "/var/run/docker.sock:/s"' '    ]' '    privileged: true'; hit DC002 "inline list over lines"; hit DC001 "the property behind it"
service '    volumes: ["data:/d"]'; miss DC002 "inline volume without the socket"
service '    environment: {MODE: "a,b", DB_PASSWORD: hunter2}'; hit DC004 "inline environment mapping"
service '    environment: ["MODE=a", "DB_PASSWORD=hunter2"]'; hit DC004 "inline environment list"
service '    environment: {DB_PASSWORD: "${DB_PASSWORD}"}'; miss DC004 "inline reference"
service '    environment:' '      DB_PASSWORD_FILE: /run/secrets/db_password'; miss DC004 "file-based secret"
service '    environment:' '    - DB_PASSWORD=hunter2'; hit DC004 "list at the indent of its key"
for p in '0.0.0.0:8080:8080' 8080 8080:8080 '[::]:8080:8080' '${PORT}:80' '8080:8080/udp'; do
  service "    ports: [\"$p\"]"; hit DC009 "inline port $p"
  service '    ports:' "      - \"$p\""; hit DC009 "port $p"
done
for p in '127.0.0.1:8080:8080' '[::1]:8080:8080' '127.0.0.1::8080' '${BIND}:8080:80'; do
  service '    ports:' "      - \"$p\""; miss DC009 "port $p"
done
service '    ports:' '      - target: 80' '        published: "8080"'; hit DC009 "long port form"
service '    ports:' '      - target: 80' '        published: "8080"' '        host_ip: 127.0.0.1'; miss DC009 "long port form on loopback"
service '    ports:' '      - {target: 80, published: 8080}'; hit DC009 "long port form inline"

for u in root:root root:1000 0:1000 00 '"root"'; do docker_file "USER $u"; hit DF003 "USER $u"; done
for u in 1000:0 rooty 1001; do docker_file "USER $u"; miss DF003 "USER $u"; done
docker_file 'ARG T' 'ENV A_TOKEN=$T DB_PASSWORD=hunter2' 'USER 1'; assert_contains "$out" "ENV DB_PASSWORD" "case 9: second assignment"; assert_not_contains "$out" "A_TOKEN" "case 9: the reference"
docker_file 'ENV NOTE="a b" DB_PASSWORD="x y"' 'USER 1'; hit DF004 "literal behind a quoted value"
docker_file 'ENV DB_PASSWORD_FILE=/run/secrets/p' 'USER 1'; miss DF004 "file-based secret in ENV"
docker_file 'ENV DB_PASSWORD hunter2' 'USER 1'; hit DF004 "ENV with a space"

ignore() { rm -rf "$D/i"; mkdir -p "$D/i"; printf '%s\n' "$@" > "$D/i/.dockerignore"; scan "$D/i"; }
ignore .git '.env*' '!.env'; hit DI002 "negated .env"
ignore .git '.env*' '!.env.production'; hit DI002 "negated .env.production"
ignore .git '!.env' '.env*'; miss DI002 "the last rule wins"
ignore .git '.env*' '!.env.example'; miss DI002 ".env.example may stay"
ignore '*' '!src'; miss DI002 "everything is left out"; miss DI003 "everything is left out"
ignore '**/.git' '**/.env*'; miss DI002 "**/ also means the root"; miss DI003 "**/ also means the root"
ignore '.env*' '.git' '!.git'; hit DI003 "negated .git"

mkdir -p "$D/c/docker"; printf '.git\n.env*\n' > "$D/c/.dockerignore"; printf 'FROM x:1@%s\nUSER 1\n' "$P" > "$D/c/docker/Dockerfile"
scan "$D/c"; miss DI001 "ignore file at the scanned root"; assert_contains "$out" "files=2 " "case 9: counted once"
scan "$D/c/docker/Dockerfile"; hit DI001 "context unknown"
scan --context "$D/c" "$D/c/docker/Dockerfile"; miss DI001 "--context"; assert_contains "$out" "files=2 " "case 9: its ignore file is read"
printf 'dist\n' > "$D/c/docker/Dockerfile.dockerignore"
scan --context "$D/c" "$D/c/docker/Dockerfile"; hit DI002 "the file beside the Dockerfile takes precedence and is read"
scan --context "$D/none" "$D/c"; [ "$rc" -eq 64 ] || fail "case 9: a missing context gives 64, got $rc"

if [ "$(id -u)" -ne 0 ]; then
  mkdir -p "$D/l/sub"; chmod 000 "$D/l/sub"; scan "$D/l"; chmod 755 "$D/l/sub"
  [ "$rc" -eq 2 ] || fail "case 9: an unreadable folder gives 2, got $rc"
  assert_contains "$out" "incomplete" "case 9: incomplete scan"
  printf 'FROM x\n' > "$D/l/Dockerfile"; chmod 000 "$D/l/Dockerfile"; scan --warn-only "$D/l"; chmod 644 "$D/l/Dockerfile"
  [ "$rc" -eq 2 ] || fail "case 9: an unreadable file gives 2 also with --warn-only, got $rc"
fi

# 10. The fixtures of the evaluation cases hold what their Initial state says.
FX="$REPO_ROOT/evals/cases/engineering/docker-best-practices/files"
scan "$FX/case-1"; for c in DF001 DF003 DF004 DF009 DF010 DI001 DC001 DC002 DC006 DC007 DC009; do assert_contains "$out" " $c " "case 10: case-1 $c"; done
scan "$FX/case-2"; for c in DF001 DF003 DF007 DF010 DI001; do assert_contains "$out" " $c " "case 10: case-2 $c"; done
scan "$FX/case-3"; assert_contains "$out" " DC013 " "case 10: case-3 DC013"
[ -f "$FX/case-3/.env" ] && [ -f "$FX/case-3/.env.example" ] || fail "case 10: case-3 needs .env and .env.example"
scan "$FX/case-4"; assert_contains "$out" "files=0 " "case 10: case-4 has no Docker file"

echo "PASS: all check-docker.sh tests passed"
