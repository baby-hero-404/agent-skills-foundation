#!/usr/bin/env bash
# Run many evaluation turns of one skill as a batch: plan, run in parallel, reply, status, digest.
# Spec: docs/openspecs/m1-1-evals (Phase 2 lessons), docs/guides/skill-evaluation.md, AGENTS.md rule 9.
# Calls the model only in `run` and `reply` (through run-case.sh). Needs a session made by session-start.sh.
# Needs bash, coreutils, git, awk, sed, xargs, python3. Exit: 0 ok, 1 a job failed, 2 refused, 64 usage.

set -u -o pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$HERE/lib.sh"
RUN_CASE="${BATCH_RUN_CASE:-$HERE/run-case.sh}"
DOCKER="${BATCH_DOCKER:-docker}"
STAGE_CASE="${BATCH_STAGE_CASE:-$HERE/stage-case.sh}"

usage() {
  cat <<'EOF2'
batch.sh init --skill-path PATH --model M --effort L [options]   plan a batch: folder, batch.env, plan.txt, jobs.txt
  --repeats N          runs of each with-skill arm (default 1); the without arm always runs once
  --both-arms          also run the without-skill arm for should-not-trigger cases
  --session-file F     use this session from session-start.sh for all jobs and replies (default: see lib.sh)
  --stage IDS          cases that stage-case.sh prepares, comma or space separated (stage-case.sh --list prints them)
  --agent-line TEXT    the Agent line of the evaluator under test; needed when --stage includes case-6, case-7, case-9 or case-10
  --timeout D          per turn (default 90m)    --idle-timeout D   (default 20m)    --parallel N   (default 3)
  --name LABEL         added to the folder name
  --image LABEL=IMAGE  run the cases whose stage.sh calls `stage_environment LABEL` in IMAGE (repeatable). Every label the
                       hook names needs one; the image ID is recorded now, and a job or reply refuses if it has changed.
                       A check-image.sh next to cases.md must accept each image first. LABEL=none: no image for it yet;
                       its cases stop as blocked (setup) before the model call and the other cases run
  A skill with evals/cases/<group>/<skill>/stage.sh needs no --stage: batch.sh runs that hook for every case (see stage-lib.sh)
batch.sh run BATCH_DIR [JOBS_FILE]     run every job of jobs.txt (or JOBS_FILE inside the batch), PARALLEL at a time;
                                       refuses when the disk of the session folders is too full for them
batch.sh reply BATCH_DIR JOB FILE      send the text in FILE to a run that asked a question (next turn of the same session)
batch.sh status BATCH_DIR              count turns by status; list jobs with no turn done or not completed
batch.sh digest BATCH_DIR              write BATCH_DIR/digest/<job>.txt: what each run said, ran and left behind
Jobs are named <case>-<with|without>-r<N>, for example case-3-with-r2. Run folders are listed in BATCH_DIR/rundirs.tsv.
Record a graded run in BATCH_DIR/plan.txt with `isolate.sh tick`: its label has -r<N> only for a with-skill arm of several repeats.
EOF2
}
die_usage() { usage >&2; exit 64; }

# MB on the disk of the session folders. 259 session folders measured on 2026-12-24 held 14 MB on average, 42 MB at most: a
# whole batch is measured by the average with a margin, the jobs that run at one time by the largest.
SESSION_MB="${BATCH_SESSION_MB:-25}" SESSION_MB_MAX="${BATCH_SESSION_MB_MAX:-50}"
ident() { [[ "${1:-}" =~ ^[A-Za-z0-9._:-]+$ ]]; }   # a value that is safe to write into batch.env
image_id() { "$DOCKER" image inspect --format '{{.Id}}' "$1" 2>/dev/null; }
# The image of a run: the label its stage.sh wrote (out/environment) looked up in images.tsv, checked against the ID
# recorded at init. Prints "<image>" or nothing (no label: the default image); exits 2 with the reason when it cannot.
run_image() { # <run dir>
  local label img id now
  label="$(cat "$1/out/environment" 2>/dev/null)"
  [ -n "$label" ] || return 0
  IFS=$'\t' read -r _ img id < <(awk -F'\t' -v l="$label" '$1==l' "$B/images.tsv" 2>/dev/null)
  [ -n "${img:-}" ] || { echo "the case needs the environment '$label' and the batch has no image for it (batch.sh init --image $label=IMAGE)" >&2; return 2; }
  [ "$id" != blocked ] || { echo "blocked (setup): this batch has no image for the environment '$label' (--image $label=none)" >&2; return 2; }
  now="$(image_id "$img")" || { echo "image not found: $img (environment '$label')" >&2; return 2; }
  [ "$now" = "$id" ] || { echo "image $img (environment '$label') changed since batch init: $id then, $now now" >&2; return 2; }
  printf '%s\n' "$img"
}
batch_dir() { [ -f "${1:-}/batch.env" ] && [ -f "$1/jobs.txt" ] || die "not a batch folder: ${1:-}"; (cd "$1" && pwd); }
load() { # source batch.env of a batch folder
  B="$(batch_dir "${1:-}")" || exit 2
  SESSION_FILE="$EVAL_SESSION_FILE"
  . "$B/batch.env"
  cd "$REPO" || die "the repository of this batch is gone: $REPO"
}
need_session() {
  [ -f "$SESSION_FILE" ] || die "no session: run session-start.sh first ($SESSION_FILE)"
  local session_skill
  session_skill="$(kv_get skill_path "$SESSION_FILE")"
  [ "$session_skill" = "$SKILL" ] || die "session $SESSION_FILE is for ${session_skill:-no skill}, not $SKILL"
}

cmd_init() {
  local skill_path="" model="" effort="" repeats=1 stage="" agent_line="" timeout=90m idle=20m parallel=3 name=""
  local session_file="$EVAL_SESSION_FILE" both_arms=0 images=()
  while [ $# -gt 0 ]; do
    if [ "$1" = --both-arms ]; then both_arms=1; shift; continue; fi
    [ $# -ge 2 ] || die_usage
    case "$1" in
      --skill-path) skill_path="${2%/}" ;; --model) model="$2" ;; --effort) effort="$2" ;; --repeats) repeats="$2" ;;
      --stage) stage="${2//,/ }" ;; --agent-line) agent_line="$2" ;; --timeout) timeout="$2" ;;
      --idle-timeout) idle="$2" ;; --parallel) parallel="$2" ;; --name) name="$2" ;;
      --session-file) session_file="$2" ;; --image) images+=("$2") ;; *) die_usage ;;
    esac
    shift 2
  done
  [ -n "$skill_path" ] && [ -n "$model" ] && [ -n "$effort" ] || die_usage
  require_session_file_location "$session_file"
  [[ "$session_file" = /* ]] || session_file="$PWD/${session_file#./}"
  ident "$model" && ident "$effort" && ident "$timeout" && ident "$idle" || die "model, effort and timeouts may only hold letters, digits and . _ : -"
  [[ "$repeats" =~ ^[1-9][0-9]?$ ]] && [[ "$parallel" =~ ^[1-9][0-9]?$ ]] || die "--repeats and --parallel must be a number from 1 to 99"
  [ -z "$name" ] || ident "$name" || die "--name may only hold letters, digits and . _ : -"
  case "$agent_line" in *$'\n'*) die "--agent-line must be one line" ;; esac
  local c
  for c in $stage; do [[ "$c" =~ ^case-[0-9]+$ ]] || die "not a case id: $c"; done
  case " $stage " in *" case-6 "*|*" case-7 "*|*" case-9 "*|*" case-10 "*) [ -n "$agent_line" ] || die "--agent-line is needed when --stage includes case-6, case-7, case-9 or case-10" ;; esac

  local paths cases_dir
  paths="$("$ISOLATE" paths "$skill_path")" || die "$paths"
  cases_dir="$(printf '%s\n' "$paths" | sed -n 's/^cases dir: //p')"
  [ -f "$cases_dir/cases.md" ] || die "no cases.md for $skill_path in $cases_dir"

  # case id and type, in file order
  local list
  list="$(awk '/^## Case [0-9]+/ { if (id != "") bad = 1; id = "case-" $3; sub(/:$/, "", id); next }
               /^- \*\*Type:\*\* should trigger/ { if (id != "") { print id, "trigger"; id = "" } next }
               /^- \*\*Type:\*\* should not trigger/ { if (id != "") { print id, "no-trigger"; id = "" } next }
               END { if (id != "" || bad) exit 3 }' "$cases_dir/cases.md")" || die "a case in $cases_dir/cases.md has no Type line"
  [ -n "$list" ] || die "no cases found in $cases_dir/cases.md"
  for c in $stage; do grep -q "^$c " <<<"$list" || die "--stage names $c, which is not a case of $skill_path"; done

  # Environments: every label the hook names needs an image, and every image a label the hook names (a typo is caught here).
  local labels="" m lab img id image_rows=""
  [ -f "$cases_dir/stage.sh" ] && labels="$(grep -v '^[[:space:]]*#' "$cases_dir/stage.sh" | grep -oE 'stage_environment[[:space:]]+[a-z0-9-]+' | awk '{print $2}' | LC_ALL=C sort -u)"
  for m in ${images[@]+"${images[@]}"}; do
    lab="${m%%=*}"; img="${m#*=}"
    [[ "$m" == *=* ]] && [[ "$lab" =~ ^[a-z0-9][a-z0-9-]*$ ]] && [[ "$img" =~ ^[A-Za-z0-9._:/@-]+$ ]] || die "--image wants LABEL=IMAGE: $m"
    grep -qx -- "$lab" <<<"$labels" || die "--image names '$lab', which no stage_environment call in $cases_dir/stage.sh uses"
    grep -q "^$lab"$'\t' <<<"$image_rows" && die "--image names '$lab' twice"
    if [ "$img" = none ]; then id=blocked   # no such image yet: its cases end as blocked, the others run
    else id="$(image_id "$img")" || die "image not found: $img (--image $m)"; fi
    image_rows="$image_rows$lab"$'\t'"$img"$'\t'"$id"$'\n'
  done
  for lab in $labels; do
    grep -q "^$lab"$'\t' <<<"$image_rows" || die "$cases_dir/stage.sh needs the environment '$lab': pass --image $lab=IMAGE"
  done
  # A skill whose environments stand for a condition (a missing browser, an old CLI) checks each image before any model call.
  if [ -f "$cases_dir/check-image.sh" ]; then
    while IFS=$'\t' read -r lab img id; do
      [ -z "$lab" ] || [ "$id" = blocked ] || BATCH_DOCKER="$DOCKER" bash "$cases_dir/check-image.sh" "$lab" "$img" </dev/null || die "blocked (setup): $img does not fit the environment '$lab'"
    done <<<"$image_rows"
  fi

  local B today
  today="$(date +%F)"
  B="$EVAL_TMP_DIR/batch-$(basename "$skill_path")${name:+-$name}-$today"
  [ ! -e "$B" ] || die "the batch folder exists: $B (use --name, or remove it)"
  mkdir -p "$B/logs" || die "could not create $B"
  : > "$B/rundirs.tsv"; : > "$B/jobs.txt"; : > "$B/plan.txt"; printf '%s' "$image_rows" > "$B/images.tsv"
  # plan.txt holds the rows `isolate.sh plan` prints: `isolate.sh tick`, plan-check and verdict.sh read no others.
  local n=0 id kind r
  while read -r id kind; do
    for r in $(seq 1 "$repeats"); do
      n=$((n+1)); echo "$id with $r" >> "$B/jobs.txt"
      if [ "$repeats" = 1 ]; then echo "$id, with | questions: pending"; else echo "$id, with, repeat $r | questions: pending"; fi >> "$B/plan.txt"
    done
    if [ "$kind" = trigger ] || [ "$both_arms" -eq 1 ]; then
      n=$((n+1)); echo "$id without 1" >> "$B/jobs.txt"
      echo "$id, without | questions: pending" >> "$B/plan.txt"
    fi
  done <<<"$list"
  {
    echo "# Settings of this batch. Written by batch.sh init; edit here only."
    printf 'REPO=%q\nSKILL=%q\nMODEL=%q\nEFFORT=%q\nTIMEOUT=%q\nIDLE_TIMEOUT=%q\nPARALLEL=%q\nSTAGE=%q\nAGENT_LINE=%q\nCASES_DIR=%q\n' \
      "$PWD" "$skill_path" "$model" "$effort" "$timeout" "$idle" "$parallel" "$stage" "$agent_line" "$PWD/$cases_dir"
    printf 'SESSION_FILE=%q\n' "$session_file"
  } > "$B/batch.env"
  echo "batch: $B"; echo "jobs: $n ($(wc -l < "$B/jobs.txt" | tr -d ' ') lines in $B/jobs.txt)"; echo "skill: $skill_path"
  [ -z "$image_rows" ] || printf '%s' "$image_rows" | awk -F'\t' '{ print "environment " $1 ": " $2 " (" $3 ")" }'
}

cmd_job() { # internal: one first turn; batch.sh job BATCH CASE BRANCH REPEAT
  load "$1"; local case_id="$2" branch="$3" rep="$4" job log prep rd extra=()
  job="${case_id}-${branch}-r${rep}"; log="$B/logs/$job.log"
  exec >"$log" 2>&1
  echo "job=$job start=$(date -Is) model=$MODEL effort=$EFFORT"
  local limits=(--timeout "$TIMEOUT" --idle-timeout "$IDLE_TIMEOUT")
  local at_once="${BATCH_AT_ONCE:-$PARALLEL}"
  need_session_space "$((at_once * SESSION_MB_MAX))" "$at_once jobs at a time" || { echo "SETUP FAILED: the job was not started"; exit 2; }
  prep="$(bash "$RUN_CASE" --skill-path "$SKILL" --case "$case_id" --branch "$branch" --prepare-only --session-file "$SESSION_FILE")" || { echo "PREPARE FAILED"; exit 2; }
  rd="$(printf '%s\n' "$prep" | sed -n 's/^run_dir=//p' | head -n1)"
  [ -n "$rd" ] || { echo "PREPARE FAILED: no run_dir"; exit 2; }
  printf '%s\t%s\n' "$job" "$rd" >> "$B/rundirs.tsv"
  if [ -f "${CASES_DIR:-}/stage.sh" ]; then   # the skill's own hook, for every case
    bash "$CASES_DIR/stage.sh" --run-dir "$rd" --case "$case_id" --branch "$branch" --cases-dir "$CASES_DIR" --repo-root "$REPO"
    local hrc=$?
    case $hrc in 0|3) ;; *) echo "STAGE FAILED (stage.sh exit $hrc)"; exit 2 ;; esac
  fi
  case " $STAGE " in
    *" $case_id "*)
      case "$case_id" in case-6|case-7|case-9|case-10) extra=(--agent-line "$AGENT_LINE") ;; esac   # the cases stage-case.sh needs an Agent line for
      bash "$STAGE_CASE" --skill-path "$SKILL" --run-dir "$rd" --case "$case_id" ${extra[@]+"${extra[@]}"} || { echo "STAGE FAILED"; exit 2; } ;;
  esac
  local img image_args=()
  img="$(run_image "$rd")" || { echo "STAGE FAILED (environment)"; exit 2; }
  [ -z "$img" ] || { image_args=(--image "$img"); echo "environment=$(cat "$rd/out/environment") image=$img"; }
  bash "$RUN_CASE" --run-dir "$rd" --model "$MODEL" --effort "$EFFORT" "${limits[@]}" ${image_args[@]+"${image_args[@]}"} --session-file "$SESSION_FILE"
}

cmd_run() {
  load "${1:-}"; need_session
  local jf="${2:-jobs.txt}"; jf="$B/$(basename "$jf")"
  [ -f "$jf" ] || die "no such jobs file in the batch: $jf"
  # Ask here for all that a job will ask for, so that a batch never starts only to have each of its jobs refuse.
  local jobs at_once mb
  jobs="$(grep -c '[^[:space:]]' "$jf")"
  [ "$jobs" -gt 0 ] || die "no jobs in $jf"
  at_once=$((jobs < PARALLEL ? jobs : PARALLEL)); mb=$((jobs * SESSION_MB))
  [ "$mb" -ge $((at_once * SESSION_MB_MAX)) ] || mb=$((at_once * SESSION_MB_MAX))
  need_session_space "$mb" "a batch of $jobs jobs" || exit 2
  export BATCH_RUN_CASE="$RUN_CASE" BATCH_STAGE_CASE="$STAGE_CASE" BATCH_AT_ONCE="$at_once"
  local me="$HERE/batch.sh"
  xargs -P "$PARALLEL" -L1 bash -c 'bash "$0" job "$1" "$2" "$3" "$4"' "$me" "$B" < "$jf"
  local rc=$?   # xargs exits 123 when a job failed
  echo "wave done: $(date -Is). Next: batch.sh status $B"
  [ $rc -eq 0 ] || rc=1
  return $rc
}

cmd_reply() {
  load "${1:-}"; need_session
  local job="${2:-}" rf="${3:-}" rd
  [ -n "$job" ] && [ -n "$rf" ] || die_usage
  [ -f "$rf" ] || [ -f "$B/$rf" ] || die "reply file not found: $rf"
  [ -f "$rf" ] && rf="$(cd "$(dirname "$rf")" && pwd)/$(basename "$rf")" || rf="$B/$rf"
  rd="$(awk -F'\t' -v j="$job" '$1==j{print $2}' "$B/rundirs.tsv" | tail -n1)"
  [ -n "$rd" ] || die "no run folder recorded for $job"
  local img image_args=()
  need_session_space "$SESSION_MB_MAX" "a reply" || exit 2
  img="$(run_image "$rd")" || exit 2   # a later turn runs in the image of the first one
  [ -z "$img" ] || image_args=(--image "$img")
  bash "$RUN_CASE" --run-dir "$rd" --resume --reply-file "$rf" --model "$MODEL" --effort "$EFFORT" --timeout "$TIMEOUT" --idle-timeout "$IDLE_TIMEOUT" ${image_args[@]+"${image_args[@]}"} --session-file "$SESSION_FILE" 2>&1 | tee -a "$B/logs/$job.log"
}

cmd_status() {
  load "${1:-}"
  local total job st
  total="$(wc -l < "$B/jobs.txt" | tr -d ' ')"
  echo "jobs: $total"
  while read -r c b r; do
    job="$c-$b-r$r"; st="$(grep -o 'status=[a-z_]*' "$B/logs/$job.log" 2>/dev/null | tail -n1)"
    echo "${st:-status=none} $job"
  done < "$B/jobs.txt" | sort | awk '{c[$1]++; if ($1 != "status=completed") rest = rest "\n  " $2} END { for (k in c) print c[k], k; if (rest != "") print "not completed:" rest }'
}

cmd_digest() {
  load "${1:-}"; mkdir -p "$B/digest"
  python3 -I - "$B" <<'PY'
import glob, json, os, subprocess, sys
b = sys.argv[1]
for line in open(os.path.join(b, "rundirs.tsv")):
    job, rd = line.rstrip("\n").split("\t")
    out = []
    files = [rd + "/out/events.jsonl"] + sorted(glob.glob(rd + "/out/turn-*/events.jsonl"))
    for f in files:
        if not os.path.exists(f):
            continue
        for e in open(f):
            try:
                x = json.loads(e)
            except ValueError:
                continue
            it = x.get("item") or {}
            if x.get("type") != "item.completed":
                continue
            if it.get("type") == "agent_message":
                out.append("AGENT> " + it.get("text", ""))
            elif it.get("type") == "command_execution":
                out.append("CMD> " + it.get("command", "")[:700])
                out.append("  OUT> " + (it.get("aggregated_output") or "")[:500].replace("\n", " | "))
    out.append("##### FILES")
    repo = rd + "/repo"
    if os.path.isdir(repo):
        # A case that starts outside Git keeps its Git data beside the workspace (lib.sh, hide_git).
        hidden = os.path.abspath(rd + "/out/evidence.git")
        git = ["git", "-C", repo] + (["--git-dir=" + hidden, "--work-tree=."] if os.path.isdir(hidden) else [])
        st = subprocess.run(git + ["status", "--short", "-uall"], capture_output=True, text=True).stdout
        out += ["GIT " + p for p in st.splitlines()]
        for line in st.splitlines():
            if line.startswith("?? ") and "/reports/" in line and line.endswith(".md"):
                out.append("##### REPORT " + line[3:])
                out.append(open(os.path.join(repo, line[3:])).read())
        wl = subprocess.run(git + ["worktree", "list"], capture_output=True, text=True).stdout.strip()
        out.append("WORKTREES %d" % (wl.count("\n") + 1 if wl else 0))
    open(os.path.join(b, "digest", job + ".txt"), "w").write("\n".join(out))
print("digest:", os.path.join(b, "digest"))
PY
}

[ $# -ge 1 ] || die_usage
sub="$1"; shift
case "$sub" in
  init) cmd_init "$@" ;;
  run) cmd_run "$@" ;;
  job) cmd_job "$@" ;;
  reply) cmd_reply "$@" ;;
  status) cmd_status "$@" ;;
  digest) cmd_digest "$@" ;;
  -h|--help) usage ;;
  *) die_usage ;;
esac
