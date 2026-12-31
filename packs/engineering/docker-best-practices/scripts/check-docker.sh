#!/usr/bin/env bash
# Offline static security checker for Dockerfile, .dockerignore, and Docker Compose files.
# Reads only the paths passed as arguments; never writes, never uses the network, never needs Docker.
# Requires: bash, coreutils, find, grep, awk, sed.
# Usage: check-docker.sh [--warn-only] [--context <dir>] <file-or-dir>...
# Exit codes: 0 no HIGH/MEDIUM findings (or --warn-only), 1 HIGH/MEDIUM findings found, 2 the scan is incomplete
# (a file or folder could not be read), 64 usage/missing path.

set -euo pipefail

usage() {
  cat >&2 <<'EOF'
usage: check-docker.sh [--warn-only] [--context <dir>] <file-or-dir>...
  --context    Build context root, when the Dockerfile lies in another folder (its .dockerignore is read there).
  --warn-only  Exit 0 even when HIGH or MEDIUM findings are reported.
  -h, --help   Show this help message.
EOF
}

warn_only=0
context=""
targets=()

while [ $# -gt 0 ]; do
  case "$1" in
    --warn-only)
      warn_only=1
      shift
      ;;
    --context)
      if [ $# -lt 2 ] || [ ! -d "$2" ]; then echo "check-docker: --context needs a folder" >&2; usage; exit 64; fi
      context="${2%/}"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    --)
      shift
      while [ $# -gt 0 ]; do
        targets+=("$1")
        shift
      done
      ;;
    -*)
      echo "check-docker: unknown option: $1" >&2
      usage
      exit 64
      ;;
    *)
      targets+=("$1")
      shift
      ;;
  esac
done

if [ "${#targets[@]}" -eq 0 ]; then
  echo "check-docker: missing target file or directory" >&2
  usage
  exit 64
fi

for t in "${targets[@]}"; do
  if [ ! -e "$t" ]; then
    echo "check-docker: path not found: $t" >&2
    exit 64
  fi
done

high_count=0
medium_count=0
low_count=0
file_count=0

emit() {
  local sev="$1" id="$2" loc="$3" msg="$4"
  printf '%s %s %s %s\n' "$sev" "$id" "$loc" "$msg"
  case "$sev" in
    HIGH) high_count=$((high_count + 1)) ;;
    MEDIUM) medium_count=$((medium_count + 1)) ;;
    LOW) low_count=$((low_count + 1)) ;;
  esac
}

classify_file() {
  local base
  base="$(basename "$1")"
  case "$base" in
    .dockerignore|*.dockerignore)
      echo "dockerignore"
      ;;
    Dockerfile|Dockerfile.*|*.Dockerfile|*.dockerfile)
      case "$base" in
        *.md|*.txt|*.json|*.yml|*.yaml) echo "other" ;;
        *) echo "dockerfile" ;;
      esac
      ;;
    compose.yml|compose.yaml|compose.*.yml|compose.*.yaml|docker-compose.yml|docker-compose.yaml|docker-compose.*.yml|docker-compose.*.yaml)
      echo "compose"
      ;;
    *)
      echo "other"
      ;;
  esac
}

# Is <path> left out of the build context by .dockerignore <file>? As in Docker, the last rule that matches decides, so
# "!.env" after ".env*" lets the file back in. A rule matches the path itself; "**/" also stands for no folder at all.
ignored() {
  local f="$1" path="$2" line rule keep out=1
  while IFS= read -r line || [ -n "$line" ]; do
    line="${line%$'\r'}"
    case "$line" in \#*) continue ;; esac
    line="${line#"${line%%[![:space:]]*}"}"; line="${line%"${line##*[![:space:]]}"}"
    keep=0; case "$line" in !*) keep=1; line="${line#!}" ;; esac
    line="${line#"${line%%[![:space:]]*}"}"; line="${line#./}"; line="${line#/}"; line="${line%/}"
    [ -n "$line" ] || continue
    rule="$line"; while [ "${rule#\*\*/}" != "$rule" ]; do rule="${rule#\*\*/}"; done
    # shellcheck disable=SC2053  # the rule is a pattern on purpose
    if [[ "$path" == $rule ]]; then out=$keep; fi
  done < "$f"
  return "$out"
}

check_dockerignore() {
  local f="$1"
  if ! ignored "$f" .env || ! ignored "$f" .env.production; then
    emit "HIGH" "DI002" "$f:1" ".dockerignore lets .env or .env.* files into the build context (add .env and .env.*; a later ! rule wins)"
  fi
  if ! ignored "$f" .git; then
    emit "MEDIUM" "DI003" "$f:1" ".dockerignore does not exclude .git directory"
  fi
}

# A file that both the scan and a Dockerfile name is checked and counted once.
ignore_seen=$'\n'
check_ignore_once() {
  local real; real="$(cd "$(dirname "$1")" && pwd -P)/$(basename "$1")"
  case "$ignore_seen" in *$'\n'"$real"$'\n'*) return 0 ;; esac
  ignore_seen="$ignore_seen$real"$'\n'; file_count=$((file_count + 1))
  check_dockerignore "$1"
}

check_dockerfile() {
  local f="$1" t
  local dir base ignore=""
  dir="$(dirname "$f")"
  base="$(basename "$f")"
  # Docker reads <Dockerfile>.dockerignore beside the file, else .dockerignore at the root of the build context. The
  # context is not written in the Dockerfile: --context names it, else it is the file's folder or a scanned folder above it.
  if [ -f "$dir/$base.dockerignore" ]; then
    ignore="$dir/$base.dockerignore"
  elif [ -n "$context" ]; then
    [ ! -f "$context/.dockerignore" ] || ignore="$context/.dockerignore"
  elif [ -f "$dir/.dockerignore" ]; then
    ignore="$dir/.dockerignore"
  else
    for t in "${targets[@]}"; do
      if [ -d "$t" ] && [ -f "${t%/}/.dockerignore" ] && [[ "$f" == "${t%/}"/* ]]; then ignore="${t%/}/.dockerignore"; break; fi
    done
  fi
  if [ -z "$ignore" ]; then
    emit "HIGH" "DI001" "$f:1" "no .dockerignore for this Dockerfile (looked beside it and at the build context root; name the root with --context)"
  else
    check_ignore_once "$ignore"
  fi

  local out sev id line msg
  out="$(awk -v file="$f" '
    function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t]+$/, "", s); return s }
    function lower(s) { return tolower(s) }
    function record_finding(sev, id, ln, msg) {
      printf "%s\t%s\t%s:%d\t%s\n", sev, id, file, ln, msg
    }
    # A name that promises a secret. *_FILE names hold the path of a mounted secret, which is the recommended form.
    function secret_name(k) {
      k = toupper(k)
      return k !~ /_FILE$/ && k ~ /(PASSWORD|PASSWD|SECRET|API_KEY|PRIVATE_KEY|ACCESS_KEY|TOKEN|CREDENTIAL)/
    }
    function literal(v) {
      gsub(/^["'\'']|["'\'']$/, "", v)
      return v != "" && v !~ /^\$[A-Za-z_{]/ && lower(v) !~ /^(changeme|example|placeholder|dummy|none|null)$/
    }
    function check_secret(first, k, v, ln) {
      if (secret_name(k) && literal(v)) record_finding("HIGH", "DF004", ln, "potential hardcoded secret in " first " " k)
    }
    function process_inst(inst, ln,    u, first, rest, toks, img, alias, tmp, key) {
      inst = trim(inst)
      if (inst == "") return
      match(inst, /^[A-Za-z]+/)
      first = toupper(substr(inst, RSTART, RLENGTH))
      rest = trim(substr(inst, RLENGTH + 1))

      if (first == "FROM") {
        stage++
        stage_from_line[stage] = ln
        stage_has_user[stage] = 0
        stage_last_user[stage] = ""
        stage_last_user_line[stage] = ln
        stage_has_health[stage] = 0

        # Strip optional --platform=... or other flags
        tmp = rest
        while (tmp ~ /^--[^ \t]+[ \t]+/) {
          sub(/^--[^ \t]+[ \t]+/, "", tmp)
        }
        split(tmp, toks, /[ \t]+/)
        img = toks[1]
        if (lower(img) == "scratch") {
          # Nothing to pin
        } else if (tolower(img) in stage_aliases) {
          # Inherits from prior stage
        } else if (img ~ /^\$[A-Za-z_{]/) {
          # Build-arg base image; cannot verify digest statically
        } else {
          if (img ~ /:latest$/ || (img !~ /:/ && img !~ /@sha256:/)) {
            record_finding("HIGH", "DF001", ln, "base image uses :latest or has no pinned tag/digest: " img)
          } else if (img !~ /@sha256:/) {
            record_finding("MEDIUM", "DF002", ln, "base image uses a mutable tag without @sha256 digest: " img)
          }
        }
        if (lower(tmp) ~ /[ \t]+as[ \t]+/) {
          match(lower(tmp), /[ \t]+as[ \t]+/)
          alias = trim(substr(tmp, RSTART + RLENGTH))
          sub(/[ \t].*$/, "", alias)
          if (alias != "") stage_aliases[tolower(alias)] = 1
        }
        return
      }

      if (first == "USER") {
        stage_has_user[stage] = 1
        u = rest
        sub(/[ \t].*$/, "", u)
        stage_last_user[stage] = u
        stage_last_user_line[stage] = ln
        return
      }

      if (first == "HEALTHCHECK") {
        if (toupper(rest) !~ /^NONE([ \t]|$)/) {
          stage_has_health[stage] = 1
        }
        return
      }

      if (first == "ENV" || first == "ARG") {
        if (first == "ENV" && rest !~ /^[A-Za-z_][A-Za-z0-9_]*=/) {
          # ENV <key> <value>: one pair, the rest of the line is the value
          key = rest; sub(/[ \t].*$/, "", key)
          check_secret(first, key, trim(substr(rest, length(key) + 1)), ln)
        } else {
          # Every pair counts: a reference in the first hides no literal in the second. A quoted value may hold spaces.
          while (match(rest, /[A-Za-z_][A-Za-z0-9_]*=("[^"]*"|'\''[^'\'']*'\''|[^ \t]*)/)) {
            tmp = substr(rest, RSTART, RLENGTH); rest = substr(rest, RSTART + RLENGTH)
            key = tmp; sub(/=.*$/, "", key)
            check_secret(first, key, substr(tmp, length(key) + 2), ln)
          }
        }
        return
      }

      if (first == "ADD") {
        if (rest ~ /(^|[ \t])(https?|ftp):\/\//) {
          record_finding("MEDIUM", "DF005", ln, "ADD fetches a remote URL without checksum verification; use verified download or COPY")
        }
        return
      }

      if (first == "COPY") {
        tmp = rest
        while (tmp ~ /^--[^ \t]+[ \t]+/) {
          sub(/^--[^ \t]+[ \t]+/, "", tmp)
        }
        if (tmp ~ /^\.[ \t]+\.(\/|$|[ \t])/ || tmp ~ /^\.\/[ \t]+\.(\/|$|[ \t])/) {
          record_finding("MEDIUM", "DF007", ln, "broad COPY of build context; verify .dockerignore excludes secrets and artifacts")
        }
        return
      }

      if (first == "EXPOSE") {
        if (rest ~ /(^|[ \t])22(\/(tcp|udp))?([ \t]|$)/) {
          record_finding("HIGH", "DF011", ln, "exposes SSH port 22 inside a container")
        }
        return
      }

      if (first == "RUN") {
        if (rest ~ /(curl|wget)[^|;&\n]*\|[ \t]*(sh|bash|zsh|dash|\/bin\/sh|\/bin\/bash)([ \t;&|]|$)/) {
          record_finding("MEDIUM", "DF006", ln, "pipes remote download directly to a shell without checksum verification")
        }
        if (rest ~ /apt-get[ \t]+([^;&|\n]*[ \t])?install([ \t]|$)/) {
          if (rest !~ /--no-install-recommends/) {
            record_finding("MEDIUM", "DF008", ln, "apt-get install missing --no-install-recommends")
          }
          if (rest !~ /--mount=type=cache[^ \t]*target=\/var\/lib\/apt/ && rest !~ /rm[ \t]+-[a-zA-Z]*r[a-zA-Z]*f?[ \t]+\/var\/lib\/apt\/lists\/?\*/) {
            record_finding("MEDIUM", "DF008", ln, "apt-get install missing /var/lib/apt/lists/* cleanup in the same RUN layer")
          }
        }
        if (rest ~ /openssh-server/) {
          record_finding("HIGH", "DF011", ln, "installs openssh-server inside a container")
        }
        if (rest ~ /chmod[ \t]+(-[a-zA-Z]+[ \t]+)*(0?777|a\+rwx)([ \t;&|]|$)/) {
          record_finding("MEDIUM", "DF012", ln, "uses world-writable permissions (chmod 777 / a+rwx)")
        }
        if (rest ~ /chmod[ \t]+(-[a-zA-Z]+[ \t]+)*([2467][0-7]{3}|[ug]\+s|a\+s)([ \t;&|]|$)/) {
          record_finding("HIGH", "DF013", ln, "sets setuid/setgid permissions inside the container image")
        }
        return
      }

      if (first == "CMD" || first == "ENTRYPOINT") {
        if (rest !~ /^\[/) {
          record_finding("LOW", "DF009", ln, first " uses shell form instead of JSON exec form (breaks PID 1 signal handling)")
        }
        return
      }
    }

    {
      raw = $0
      sub(/\r$/, "", raw)
      if (buf == "") {
        t = trim(raw)
        if (t == "" || t ~ /^#/) next
        buf_line = NR
      } else {
        t = trim(raw)
        if (t ~ /^#/) next
      }
      if (raw ~ /\\[ \t]*$/) {
        sub(/\\[ \t]*$/, " ", raw)
        buf = buf raw
      } else {
        buf = buf raw
        process_inst(buf, buf_line)
        buf = ""
      }
    }
    END {
      if (buf != "") process_inst(buf, buf_line)
      if (stage > 0) {
        if (!stage_has_user[stage]) {
          record_finding("HIGH", "DF003", stage_from_line[stage], "final stage has no non-root USER instruction")
        } else {
          lu = tolower(stage_last_user[stage]); gsub(/["'\'']/, "", lu); sub(/:.*/, "", lu)
          if (lu == "root" || lu ~ /^0+$/) {
            record_finding("HIGH", "DF003", stage_last_user_line[stage], "final stage runs as root (USER " stage_last_user[stage] ")")
          }
        }
        if (!stage_has_health[stage]) {
          record_finding("LOW", "DF010", stage_from_line[stage], "final stage has no HEALTHCHECK instruction")
        }
      }
    }
  ' "$f")"

  if [ -n "$out" ]; then
    while IFS=$'\t' read -r sev id line msg; do
      [ -n "$sev" ] || continue
      emit "$sev" "$id" "$line" "$msg"
    done <<< "$out"
  fi
}

check_compose() {
  local f="$1"
  local out sev id line msg
  out="$(awk -v file="$f" '
    function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t]+$/, "", s); return s }
    function lower(s) { return tolower(s) }
    function strip_quotes(s) {
      s = trim(s)
      if ((s ~ /^".*"$/) || (s ~ /^'\''.*'\''$/)) {
        s = substr(s, 2, length(s) - 2)
      }
      return s
    }
    function strip_comment(s,    i, c, in_s, in_d, prev) {
      in_s = 0; in_d = 0; prev = ""
      for (i = 1; i <= length(s); i++) {
        c = substr(s, i, 1)
        if (c == "'"'"'" && !in_d) in_s = !in_s
        else if (c == "\"" && !in_s && prev != "\\") in_d = !in_d
        else if (c == "#" && !in_s && !in_d && (i == 1 || prev == " " || prev == "\t")) {
          return substr(s, 1, i - 1)
        }
        prev = c
      }
      return s
    }
    function indent_of(s) {
      match(s, /^[ ]*/)
      return RLENGTH
    }
    function record_finding(sev, id, ln, msg) {
      printf "%s\t%s\t%s:%d\t%s\n", sev, id, file, ln, msg
    }
    function flush_service() {
      if (svc == "") return
      flush_port(); flow = ""
      if (!svc_nnp) {
        record_finding("MEDIUM", "DC006", svc_line, "service \"" svc "\" missing security_opt: [no-new-privileges:true]")
      }
      if (!svc_cap_drop_all) {
        record_finding("MEDIUM", "DC007", svc_line, "service \"" svc "\" missing cap_drop: [ALL]")
      }
      if (!svc_read_only) {
        record_finding("LOW", "DC010", svc_line, "service \"" svc "\" missing read_only: true")
      }
      if (!svc_has_limit) {
        record_finding("LOW", "DC011", svc_line, "service \"" svc "\" missing pids_limit or resource limits (memory/cpus)")
      }
      if (!svc_has_health) {
        record_finding("LOW", "DC012", svc_line, "service \"" svc "\" missing healthcheck")
      }
      svc = ""
    }
    # A name that promises a secret. *_FILE names hold the path of a mounted secret, which is the recommended form.
    function secret_name(k) {
      k = toupper(k)
      return k !~ /_FILE$/ && k ~ /(PASSWORD|PASSWD|SECRET|API_KEY|PRIVATE_KEY|ACCESS_KEY|TOKEN|CREDENTIAL)/
    }
    function literal(v) {
      gsub(/^["'\'']|["'\'']$/, "", v)
      return v != "" && v !~ /^\$[A-Za-z_{]/ && lower(v) !~ /^(changeme|example|placeholder|dummy|none|null)$/
    }
    function check_literal_secret(k, v, ln) {
      if (secret_name(strip_quotes(k)) && literal(strip_quotes(v))) record_finding("HIGH", "DC004", ln, "potential hardcoded secret in environment for " strip_quotes(k) " (service \"" svc "\")")
    }
    function check_cap_add_val(v, ln) {
      v = toupper(strip_quotes(v))
      if (v ~ /^(SYS_ADMIN|NET_ADMIN|ALL|SYS_PTRACE|DAC_OVERRIDE|SYS_MODULE)$/) {
        record_finding("MEDIUM", "DC008", ln, "service \"" svc "\" adds dangerous capability " v)
      }
    }
    function check_sec_opt(v, ln) {
      v = lower(strip_quotes(v))
      if (v ~ /no-new-privileges[:=]true/) svc_nnp = 1
      if (v ~ /(seccomp|apparmor)[:=]unconfined/) {
        record_finding("HIGH", "DC014", ln, "service \"" svc "\" disables security profile: " v)
      }
    }
    function loopback(h) { return h ~ /^127\./ || h == "[::1]" || h == "::1" || h == "localhost" }
    # Short form: [HOST:][PUBLISHED:]CONTAINER[/PROTOCOL]. Without a loopback host the port is open on every interface,
    # also "8080" alone, which Docker publishes on a random host port. A host that is a variable is unknown and not reported.
    function check_port_entry(v, ln,    cleaned, tmp, host, parts, n) {
      cleaned = strip_quotes(v)
      sub(/\/(tcp|udp)$/, "", cleaned)
      if (cleaned == "") return
      tmp = cleaned; host = ""
      if (match(tmp, /^\[[^]]*\]:/)) { host = substr(tmp, 1, RLENGTH - 1); tmp = substr(tmp, RLENGTH + 1) }
      else {
        gsub(/\$\{[^}]*\}/, "$V", tmp)
        n = split(tmp, parts, ":"); if (n >= 3) host = parts[1]
      }
      if (host ~ /^\$/ || loopback(host)) return
      if (tmp ~ /^\$[A-Za-z_]+$/) return
      open_port(cleaned, ln)
    }
    function open_port(what, ln) {
      record_finding("MEDIUM", "DC009", ln, "service \"" svc "\" publishes port without loopback host IP: " what)
    }
    # Long form: collects target, published and host_ip of one entry; flush_port() judges it when the entry ends.
    function port_field(t, ln,    k, v) {
      k = t; sub(/:.*/, "", k); k = strip_quotes(k); v = t; sub(/^[^:]*:/, "", v); v = strip_quotes(v)
      if (k == "target") { port_target = v; port_line = ln }
      if (k == "host_ip") port_host = v
    }
    function flush_port() {
      if (port_target != "" && port_host !~ /^\$/ && !loopback(port_host)) open_port("target " port_target, port_line)
      port_target = ""; port_host = ""
    }
    function check_volume(v, ln) {
      if (v ~ /\/var\/run\/docker\.sock|\/run\/docker\.sock/) record_finding("HIGH", "DC002", ln, "service \"" svc "\" mounts /var/run/docker.sock (equivalent to host root)")
    }
    function check_env_file(v, ln) {
      if (v ~ /^(-[ \t]+)?path:/) sub(/^(-[ \t]+)?path:/, "", v)
      v = strip_quotes(v)
      if (v ~ /(^|\/)\.env(\..*)?$/ && v !~ /\.env\.(example|sample|template)$/) record_finding("MEDIUM", "DC013", ln, "service \"" svc "\" loads literal env_file " v " (keep untracked; prefer secrets in prod)")
    }
    # One entry of a list or mapping, the same for the block and the inline form.
    function check_item(sec, v, ln,    k) {
      v = trim(v); if (v == "") return
      if (sec == "security_opt") check_sec_opt(v, ln)
      else if (sec == "cap_drop") { if (toupper(strip_quotes(v)) == "ALL") svc_cap_drop_all = 1 }
      else if (sec == "cap_add") check_cap_add_val(v, ln)
      else if (sec == "volumes") check_volume(v, ln)
      else if (sec == "env_file") check_env_file(v, ln)
      else if (sec == "ports") {
        if (v ~ /^\{.*\}$/) { inline(sec, v, ln); flush_port() }
        else if (v ~ /^["'\'']?[A-Za-z_]+["'\'']?:([ \t]|$)/) port_field(v, ln)
        else check_port_entry(v, ln)
      } else if (sec == "environment") {
        v = v ~ /^["'\''].*["'\'']$/ && v !~ /["'\''][ \t]*:/ ? strip_quotes(v) : v
        if (match(v, /^["'\'']?[A-Za-z_][A-Za-z0-9_]*["'\'']?(=|:([ \t]|$))/)) {
          k = substr(v, 1, RLENGTH); sub(/[=:][ \t]*$/, "", k)
          check_literal_secret(k, trim(substr(v, RLENGTH + 1)), ln)
        }
      }
    }
    # [a, "b,c"] or {k: v}: the entries between the outer brackets, split at commas that no quote or inner bracket holds.
    function inline(sec, v, ln,    i, c, q, depth, item) {
      v = substr(v, 2, length(v) - 2)
      for (i = 1; i <= length(v); i++) {
        c = substr(v, i, 1)
        if (q != "") { if (c == q) q = "" }
        else if (c == "\"" || c == "'\''") q = c
        else if (c ~ /[[{]/) depth++
        else if (c ~ /[]}]/) depth--
        else if (c == "," && !depth) { check_item(sec, item, ln); item = ""; continue }
        item = item c
      }
      check_item(sec, item, ln)
    }

    {
      raw = $0
      sub(/\r$/, "", raw)
      raw = strip_comment(raw)
      if (trim(raw) == "") next

      ind = indent_of(raw)
      t = trim(raw)

      if (ind == 0 && flow == "") {
        flush_service()
        in_services = (t ~ /^services:[ \t]*$/)
        svc_indent = -1
        section = ""
        section_indent = -1
        next
      }

      if (!in_services) next

      if (svc_indent == -1) {
        svc_indent = ind
      }

      if (ind == svc_indent && t ~ /^[A-Za-z0-9_.-]+:[ \t]*$/) {
        flush_service()
        svc = t; sub(/:[ \t]*$/, "", svc)
        svc_line = NR
        svc_nnp = 0
        svc_cap_drop_all = 0
        svc_read_only = 0
        svc_has_limit = 0
        svc_has_health = 0
        prop_indent = -1
        section = ""
        section_indent = -1
        next
      }

      if (svc == "") next

      if (prop_indent == -1 && ind > svc_indent) {
        prop_indent = ind
      }

      if (ind == prop_indent && t !~ /^-/ && flow == "") {
        flush_port()
        section = ""
        section_indent = -1
        key = t; sub(/:.*/, "", key); key = trim(key)
        val = t; sub(/^[^:]*:/, "", val); val = trim(val)

        if (key == "privileged" && lower(val) == "true") {
          record_finding("HIGH", "DC001", NR, "service \"" svc "\" sets privileged: true")
        } else if (key == "network_mode" || key == "pid" || key == "ipc" || key == "userns_mode") {
          if (lower(strip_quotes(val)) == "host") {
            record_finding("HIGH", "DC003", NR, "service \"" svc "\" uses host namespace (" key ": host)")
          }
        } else if (key == "image" && val != "") {
          img = strip_quotes(val)
          if (img ~ /:latest$/ || (img !~ /:/ && img !~ /@sha256:/ && img !~ /\}$/)) {
            record_finding("HIGH", "DC005", NR, "service \"" svc "\" uses unpinned image: " img)
          }
        } else if (key == "read_only" && lower(val) == "true") {
          svc_read_only = 1
        } else if (key == "pids_limit" || key == "mem_limit" || key == "cpus") {
          svc_has_limit = 1
        } else if (key == "healthcheck") {
          svc_has_health = 1
        } else if (key == "deploy") {
          if (val ~ /limits:/) svc_has_limit = 1
          section = "deploy"; section_indent = ind
        } else if (key ~ /^(security_opt|cap_drop|cap_add|volumes|environment|ports|env_file)$/) {
          if (val ~ /^(\[.*\]|\{.*\})$/) inline(key, val, NR)
          else if (val ~ /^[[{]/) { section = key; section_indent = ind; flow = val }
          else if (val != "") check_item(key, val, NR)
          else { section = key; section_indent = ind }
        }
        next
      }

      if (section != "" && (ind > section_indent || flow != "" || (ind == section_indent && t ~ /^-/))) {
        if (flow != "") {
          # An inline list over several lines: judged when its bracket closes.
          flow = flow " " t
          if ((flow ~ /^\[/ && t ~ /\]$/) || (flow ~ /^\{/ && t ~ /\}$/)) { inline(section, flow, NR); flow = ""; section = "" }
        } else if (section == "deploy") {
          if (t ~ /^limits:/) svc_has_limit = 1
        } else {
          if (t ~ /^-/) { if (section == "ports") flush_port(); t = trim(substr(t, 2)) }
          check_item(section, t, NR)
        }
      }
    }
    END {
      flush_service()
    }
  ' "$f")"

  if [ -n "$out" ]; then
    while IFS=$'\t' read -r sev id line msg; do
      [ -n "$sev" ] || continue
      emit "$sev" "$id" "$line" "$msg"
    done <<< "$out"
  fi
}

files=()
incomplete=0
for t in "${targets[@]}"; do
  if [ -d "$t" ]; then
    # In a variable, not <(...): a folder that find cannot read must not look like a clean scan.
    if ! found="$(find "$t" \( -name .git -o -name node_modules -o -name .venv -o -name vendor \) -prune -o -type f -print)"; then
      echo "check-docker: could not read all of $t" >&2
      incomplete=1
    fi
    while IFS= read -r f; do
      [ -n "$f" ] || continue
      files+=("$f")
    done < <(LC_ALL=C sort <<< "$found")
  else
    files+=("$t")
  fi
done

for f in ${files[@]+"${files[@]}"}; do
  kind="$(classify_file "$f")"
  if [ "$kind" != other ] && [ ! -r "$f" ]; then
    echo "check-docker: could not read $f" >&2
    incomplete=1
    continue
  fi
  case "$kind" in
    dockerfile)
      file_count=$((file_count + 1))
      check_dockerfile "$f"
      ;;
    dockerignore)
      check_ignore_once "$f"
      ;;
    compose)
      file_count=$((file_count + 1))
      check_compose "$f"
      ;;
  esac
done

printf 'files=%d high=%d medium=%d low=%d\n' "$file_count" "$high_count" "$medium_count" "$low_count"

if [ "$incomplete" -eq 1 ]; then
  echo "check-docker: the scan is incomplete; the findings above are not the whole result" >&2
  exit 2
fi
if [ "$warn_only" -eq 0 ] && { [ "$high_count" -gt 0 ] || [ "$medium_count" -gt 0 ]; }; then
  exit 1
fi
exit 0

