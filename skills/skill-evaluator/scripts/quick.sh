#!/usr/bin/env bash
# Drive a Quick evaluation one step at a time. The order, the commands, the evidence, the plan and the report are kept
# here, not in the agent's memory: `start` once, then do what each STEP says until `next` prints DONE.
# The state lives in a neutral scratch folder (isolate.sh scratch) outside the working tree, so `next` also continues
# after the agent lost its context. Everything it runs is isolate.sh, verdict.sh, compare.sh and report-evidence.sh.
# Needs bash, coreutils, git, awk, sed, setsid and flock. Exit: 0 a step or DONE, 1 refused, 3 ask the user, 64 usage.
set -u -o pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; ISO="$HERE/isolate.sh"; ME="bash $0"

usage() {
  cat <<'EOF'
quick.sh start <skill-path> <scope> [<scope arguments>] [options]   check, plan and open an evaluation
    scope: failures-only | with-skill-only | affected | regrade   (arguments as in: isolate.sh quick-plan)
    --report <path>        the previous report (default: the newest usable Full)
    --environment <text>   the user's own answer about the environment, after `start` told you to ask
    --run-again <text>     the user's own words asking for new runs although earlier answers exist (never yours)
    --folder <folder>      where you may write, when it is not this repository
    --plan-only            print the plan and its counts, and open nothing
quick.sh next [--wait <seconds>]      do all the mechanical work up to the next step that needs you, and print it (default wait: 100)
quick.sh status                       the rows and where each one is
A step names the command that answers it; each of them goes on to the next step by itself:
quick.sh reviewed <what you checked>  the skill and its criteria were read before any run
quick.sh ready                        the copy holds the case's initial state: start the run
quick.sh mode fixture|project|plain   build this row's copy again, another way (isolate.sh run)
quick.sh runner codex|claude|subagent|self [--model <model>]    how runs are started; or: runner -- <non-interactive command>
quick.sh answered subagent|self [--same-answer]    you saved the run's answer as output.md
quick.sh setup-failure <reason>       the session failed before it could do the task: a new copy, a new start. When it answered,
                                      the reason quotes the words of the run that show the failure
quick.sh accept <reason>              it was no setup failure: grade what the run produced
quick.sh blocked <reason>             this run cannot be made
quick.sh evidence-missing <reason>    a regrade row's folder cannot decide a criterion: run the arm fresh
quick.sh stop <reason>                close the evaluation without a report; its answers stay and count: a new start grades them, or first
                                      asks whether a session that ended badly was a setup failure
Put --dir <folder> first when the evaluation was opened with --folder.
EOF
}
die_usage() { usage >&2; exit 64; }
refuse() { echo "refused: $*"; exit 1; }
iso() { bash "$ISO" "$@"; }
show() { echo "\$ isolate.sh $*"; iso "$@" 2>&1; }   # the command and its real output, for the trace
one_line() { tr '\n\t' '  ' <<<"$*" | sed 's/  */ /g; s/^ //; s/ $//'; }

# ---- state: <D>/quick.env (key=value, never sourced), <D>/plan.orig (the rows), <D>/plan.txt (built from the rows' results),
# <D>/row-<n>/ (state, run_dir, evidence, grade.md, ...)
D="" R="" N=""
get() { sed -n "s/^$1=//p" "$D/quick.env" | tail -n 1; }
put() { local v; v="$(one_line "$2")"; { grep -v "^$1=" "$D/quick.env"; printf '%s=%s\n' "$1" "$v"; } > "$D/quick.env.new"; mv "$D/quick.env.new" "$D/quick.env"; }
rget() { cat "$R/$1" 2>/dev/null; }
rput() { printf '%s\n' "$2" > "$R/$1.new" && mv "$R/$1.new" "$R/$1"; }
open_states() {
  local b
  for b in "$(git rev-parse --absolute-git-dir 2>/dev/null)" "$(git rev-parse --show-toplevel 2>/dev/null)"; do
    [ -z "$b" ] || ls -d "$b"/work.*/quick.env 2>/dev/null
  done | sed 's:/quick.env$::' | sort -u
}
load() {
  local all
  if [ -n "$DIR" ]; then D="$(cd "$DIR" 2>/dev/null && pwd -P)" && [ -f "$D/quick.env" ] || refuse "no evaluation in $DIR"
  else
    all="$(open_states)"
    [ -n "$all" ] || refuse "no evaluation is open in this repository. A finished one ends with its report in the reports dir; open a new one with: $ME start <skill-path> <scope>"
    [ "$(wc -l <<<"$all")" = 1 ] || { echo "refused: several evaluations are open; put --dir <folder> first, with one of:"; echo "$all"; exit 1; }
    D="$all"
  fi
  cd "$(get root)" || refuse "the repository of this evaluation is gone"
  [ -z "$DIR" ] || ME="bash $0 --dir $D"
}

# ---- the case text
cases_file() { printf '%s/cases.md\n' "$(get cases_dir)"; }
case_text() { awk -v n="$1" '$0 ~ "^## Case " n ":" { on = 1; print; next } /^## / { on = 0 } on' "$(cases_file)"; }
case_title() { case_text "$1" | sed -n '1s/^## Case [0-9]*: *//p'; }
case_type() { case_text "$1" | sed -n 's/^- \*\*Type:\*\* *//p' | head -n 1; }
field() { # <case number> <field name>: its text, without the name
  case_text "$1" | awk -v f="- **$2:**" 'index($0, f) == 1 { on = 1; print substr($0, length(f) + 1); next } on && /^- \*\*/ { on = 0 } on'
}
case_prompt() { field "$1" Prompt | sed 's/^[ \t]*>[ ]\{0,1\}//; s/^[ \t]*$//' | awk 'NF || seen { seen = 1; buf = buf $0 "\n"; if (NF) { printf "%s", buf; buf = "" } }'; }
case_criteria() { # one line each, as report-evidence.sh reads them
  field "$1" Criteria | awk '/^[ \t]*(-|[0-9]+\.) \[[ xX]\] / { if (c != "") print c; sub(/^[ \t]*(-|[0-9]+\.) \[.\] /, ""); c = $0; next }
    c != "" && /^[ \t]+[^ \t-]/ { sub(/^[ \t]+/, ""); c = c " " $0; next } { if (c != "") print c; c = "" } END { if (c != "") print c }'
}
skill_field() { # <key>: a frontmatter value, folded to one line
  awk -v k="$1" 'NR == 1 && /^---/ { fm = 1; next } fm && /^---/ { exit }
    fm && $0 ~ "^[ ]*" k ":" { sub("^[ ]*" k ":[ ]*", ""); if ($0 !~ /^[>|][+-]?[ ]*$/) v = $0; on = 1; next }
    on && /^[ ]+[^ ]/ && k == "description" { sub(/^[ ]+/, ""); v = v (v == "" ? "" : " ") $0; next } on { exit }
    END { if (v ~ /^".*"$/ || v ~ /^\047.*\047$/) v = substr(v, 2, length(v) - 2); print v }' "$(get skill)/SKILL.md"
}

# ---- rows of the plan
row_line() { sed -n "${1}p" "$D/plan.orig"; }
row_count() { wc -l < "$D/plan.orig" | tr -d ' '; }
set_row() { # <n>: N, R, line, id (case number), arm, rep, from (regrade folder), reused
  local meta
  N="$1"; R="$D/row-$N"; mkdir -p "$R"; line="$(row_line "$N")"; meta="${line%% |*}"; reused="" from="" rep=""
  if [[ "$meta" =~ ^(with|without)\ reused\ case-([0-9]+)$ ]]; then arm="${BASH_REMATCH[1]}"; id="${BASH_REMATCH[2]}"; reused="${line#*reused from }"; return; fi
  [[ "$meta" =~ ^case-([0-9]+),\ (with|without)(,.*)?$ ]] || refuse "a plan row cannot be read: $line"
  id="${BASH_REMATCH[1]}"; arm="${BASH_REMATCH[2]}"; meta="${BASH_REMATCH[3]}"
  [[ "$meta" =~ ,\ repeat\ ([0-9]+) ]] && rep="${BASH_REMATCH[1]}"
  [[ "$meta" == *", regrade from "* ]] && from="${meta#*, regrade from }"
  return 0
}
row_name() { echo "row $N of $(row_count): case $id, $arm the skill${rep:+, repeat $rep}${from:+, regrade}"; }
outcome() { # of the current row, from its files
  if [ -f "$R/blocked" ]; then echo blocked; elif grep -q '^- \[ \] ' "$R/grade.md"; then echo fail; else echo pass; fi
}
grade_field() { sed -n "s/^$1: *//p" "$R/grade.md" | head -n 1; }
build_plan() ( # plan.txt: every finished row ticked. A subshell: it must not move the current row
  local n rest
  for n in $(seq 1 "$(row_count)"); do
    set_row "$n"
    if [ -n "$reused" ] || [ "$(rget state)" != finished ]; then printf '%s\n' "$line"; continue; fi
    rest="${line%% |*}"; rest="${rest#"case-$id, $arm"}"
    if [ -f "$R/blocked" ]; then printf '%s blocked case-%s%s | questions: blocked: %s\n' "$arm" "$id" "$rest" "$(rget blocked)"
    else printf '%s %s case-%s%s | questions: %s\n' "$arm" "$(outcome)" "$id" "$rest" "$(grade_field Questions)"; fi
  done > "$D/plan.txt"
)
current() { # select the first row that is not finished
  local n
  for n in $(seq 1 "$(row_count)"); do set_row "$n"; [ -n "$reused" ] || [ "$(rget state)" = finished ] || return 0; done
  return 1
}
want_state() { # <command> <state...>: the current row must be at one of these
  local c="$1" s st; shift
  current || refuse "$c: every run is finished; go on with: $ME next"
  st="$(rget state)"
  for s in "$@"; do [ "$st" != "$s" ] || return 0; done
  refuse "$c does not fit now: $(row_name) is at \"${st:-new}\". Go on with: $ME next"
}
# One command at a time: an agent whose call was cut off may call again while the first one still waits for the run.
lock() { exec 9> "$D/lock" && flock -w "$1" 9; }
limited() { grep -qxF -- "$1" "$D/limited" 2>/dev/null || printf '%s\n' "$1" >> "$D/limited"; }
step() { echo; echo "STEP: $1"; }

# ---- answers of evaluations that were closed without a report. `stop` and a new `start` must not be a way to run again
# until the answer is a better one, so an answer that no report counts yet is graded, never replaced. Each kept folder holds
# origin.txt (what the run was given, when, its limits; "unclassified:" while nobody said whether it was a setup failure,
# "outside:" when the working tree had changed); taken-over.txt when a later evaluation took it; its evaluation has a
# plan.txt once a report counts it. set-aside/ holds the runs that were a setup failure.
files_of() { (cd "$1" && find . \( -path "./${2:-.git}" -o -path "./${3:-.git}" \) -prune -o -type f -print0 | LC_ALL=C sort -z | xargs -0 -r sha256sum); }
project_case() { field "$id" "Initial state" | grep -qiE 'this (repository|repo|project)|the project( itself)?|project itself'; }   # the rule of isolate.sh
run_input() { # one hash of what a run of the current row is given; the criteria are not part of it
  local fx; fx="$(get cases_dir)/$(iso paths --roots | sed -n 's/^fixtures sub: //p')/case-$id"
  {
    printf '%s\n' "$(field "$id" Prompt)" "$(field "$id" "Initial state")" "$(field "$id" Answers)"
    [ ! -d "$fx" ] || files_of "$fx"
    ! project_case || git rev-parse 'HEAD^{tree}'
    [ "$arm" = without ] || files_of "$(get skill)" evals tests
  } | sha256sum | cut -d' ' -f1
}
write_origin() {
  { echo "input: $(run_input)"; echo "answered: $(date -u +%FT%T.%NZ)"
    grep -F "case $id, $arm the skill: " "$D/limited" 2>/dev/null | sed 's/^/limited: /'
    grep -F "case $id, $arm the skill: " "$D/setup" 2>/dev/null | sed 's/^/setup: /'
    [ ! -s "$R/doubt" ] || sed 's/^/unclassified: /' "$R/doubt"; } > "$(rget evidence)/origin.txt"
}
earlier_answers() { # for the current row: the kept folders with an answer that no report counts, the oldest first
  local d want; want="input: $(run_input)"
  for d in "$(get runs_dir)"/*-quick/"case-$id-$arm"{,-r[0-9]*}; do
    [ -f "$d/origin.txt" ] && [ ! -e "$d/taken-over.txt" ] && [ ! -e "${d%/*}/plan.txt" ] && [ "${d%/*}" != "$(get runs_dir)/$(get name)" ] || continue
    [ "$(head -n 1 "$d/origin.txt")" != "$want" ] || printf '%s %s\n' "$(sed -n 's/^answered: //p' "$d/origin.txt")" "$d"
  done | LC_ALL=C sort | cut -d' ' -f2-
}
show_earlier() { # what `next` will do about them
  local n d l all="" again; again="$(get again)"
  for n in $(seq 1 "$(row_count)"); do
    set_row "$n"; [ -z "$reused$from" ] || continue
    while IFS= read -r d; do
      [ -n "$d" ] || continue
      l=""; ! grep -q '^unclassified: ' "$d/origin.txt" || l=" (not classified yet: a setup failure, or its result?)"
      ! grep -q '^outside: ' "$d/origin.txt" || l=" (it may have written outside its copy: the user decides)"
      all="$all"$'\n'"already answered: case $id, $arm the skill, in $d$l"
    done <<<"$(earlier_answers)"
  done
  [ -n "$all" ] || return 0
  sed 1d <<<"$all" | sort -u
  if [ -n "$again" ]; then echo "They are set aside for new runs, as the user asked: $again"
  else echo "These answers come from an evaluation that was closed without a report. They are final: \"next\" grades them, asks first about one that is not classified, and runs only what has no answer."; fi
}
take_over() { # give the current row an earlier answer; fails when there is none
  local d
  while IFS= read -r d; do
    [ -n "$d" ] || return 1
    if [ -n "$(get again)" ]; then
      echo "set aside by $(get name): $(get again)" > "$d/taken-over.txt" || refuse "cannot write in $d"
      limited "case $id, $arm the skill: the earlier answer in $d was set aside for a new run, as the user asked: $(get again)"; continue
    fi
    rput evidence "$d"
    if grep -q '^outside: ' "$d/origin.txt"; then rput state outside
    elif grep -q '^unclassified: ' "$d/origin.txt"; then sed -n 's/^unclassified: //p' "$d/origin.txt" > "$R/doubt"; rput state unclassified
    else adopt "$d"; make_grade; rput state grade; fi
    return 0
  done <<<"$(earlier_answers)"
  return 1
}
ours() { case "$(rget evidence)" in "$(get runs_dir)/$(get name)"/*) ;; *) return 1 ;; esac; }   # not of an earlier evaluation
# An answer that was set aside (a setup failure, or a new run the user asked for) limits every evaluation until a report names
# it: otherwise `stop` and a new `start` would make it disappear.
set_aside_before() { # for the current row
  local d by want; want="input: $(run_input)"
  for d in "$(get runs_dir)"/*-quick/{set-aside/,}"case-$id-$arm"{,-*}; do
    [ -s "$d/output.md" ] && [ "$(head -n 1 "$d/origin.txt" 2>/dev/null)" = "$want" ] || continue
    case "$d" in
      */set-aside/*) by="$(basename "${d%/set-aside/*}")" ;;
      *) [ -f "$d/taken-over.txt" ] || continue; by="$(sed -n '1s/^set aside by \([^:]*\):.*/\1/p' "$d/taken-over.txt")" ;;
    esac
    [ -n "$by" ] && [ "$by" != "$(get name)" ] && [ ! -e "$(get runs_dir)/$by/plan.txt" ] || continue
    ! grep -qsF -- "the answer in $d was set aside" "$(get reports_dir)"/*-quick.md || continue
    limited "case $id, $arm the skill: the answer in $d was set aside by an evaluation that was closed without a report"
  done
}
adopt() { # <folder of an earlier evaluation>: its answer is the one of the current row
  local d="$1" dest why l; why="$(cat "${d%/*}/closed.txt" 2>/dev/null)"
  dest="$(get runs_dir)/$(get name)/case-$id-$arm${rep:+-r$rep}"
  [ ! -e "$dest" ] && mkdir -p "${dest%/*}" && cp -R "$d" "$dest" && echo "taken over by $(get name)" > "$d/taken-over.txt" || refuse "cannot take the earlier answer over from $d"
  while IFS= read -r l; do
    case "$l" in "limited: "*) limited "${l#limited: }" ;; "setup: "*) printf '%s\n' "${l#setup: }" >> "$D/setup" ;; esac
  done < "$dest/origin.txt"
  rput evidence "$dest"; rput taken "$d${why:+ (closed: $why)}"
  printf 'case %s, %s the skill: `%s`%s\n' "$id" "$arm" "$d" "${why:+, closed: $why}" >> "$D/taken"
}

# ---- start
cmd_start() {
  [ $# -ge 2 ] || die_usage
  local skill="${1%/}" scope="$2" report="" environment="" folder="" again="" plan_only=0 args=() out base scommit agent tmp n w o; shift 2
  case "$scope" in failures-only|with-skill-only|affected|regrade) ;; *) die_usage ;; esac
  while [ $# -gt 0 ]; do
    case "$1" in
      --plan-only) plan_only=1; shift; continue ;;
      --report|--environment|--folder|--run-again) [ $# -ge 2 ] && [ -n "$2" ] || die_usage ;;
      --*) die_usage ;;
      *) args+=("$1"); shift; continue ;;
    esac
    case "$1" in --report) report="$2" ;; --environment) environment="$2" ;; --folder) folder="$2" ;; --run-again) again="$2" ;; esac
    shift 2
  done
  [ "$(git rev-parse --show-toplevel 2>/dev/null)" = "$(pwd -P)" ] || refuse "run it from the top folder of the repository that holds the skill"
  out="$(open_states)"; [ "$plan_only" = 1 ] || [ -z "$out" ] || { echo "refused: an evaluation is already open in: $out"; echo "Go on with it: $ME next. Or close it: $ME stop <reason>"; exit 1; }
  show preflight || return 1
  command -v setsid >/dev/null && command -v flock >/dev/null || refuse "missing: setsid or flock (util-linux)"
  out="$(show cases "$skill")" && grep -q '^complete:' <<<"$out" || { printf '%s\n' "$out"; refuse "the cases are missing or incomplete (SKILL.md, Step 1)"; }
  base="$(show quick-baseline "$skill" --scope "$scope" ${report:+"$report"})"; local rc=$?; printf '%s\n' "$base"
  [ "$rc" = 0 ] || refuse "no usable previous report for this scope. Quote the reason to the user and ask before changing the scope or running Full"
  report="$(sed -n 's/^baseline: ok //p' <<<"$base")"; scommit="$(sed -n 's/^skill commit: //p' <<<"$base")"
  # The environment gate comes before any plan: a report that does not say what it ran with proves nothing about reuse.
  agent="$(sed -n 's/^- \*\*Agent:\*\* *//p' "$report" | head -n 1)"
  if [ -z "$environment" ]; then
    if ! grep -qi 'model' <<<"$agent" || ! grep -qiE 'reasoning|effort' <<<"$agent" || ! grep -qi 'runner' <<<"$agent" \
       || grep -qiE 'sample agent|not available|not known|unknown|<' <<<"$agent"; then
      step "ASK THE USER, then end your turn"
      echo "The Agent line of $report is: \"${agent:-missing}\"."
      echo "It does not name the agent, model, reasoning and runner of the earlier results, so nothing shows that they came from the same environment as yours."
      echo "Quote that line. Ask the user to confirm that the environment was the same, or to agree on fresh without-skill runs. Until they answer: no plan, no run, no reused result, no report, no verdict, no Full evaluation."
      echo "After the answer: the same start command with --environment \"<agent, model, reasoning and runner, as the user confirmed them>\" (and, for agreed fresh runs, the arms case-N:without)."
      return 3
    fi
    echo "previous Agent line: $agent"
    echo "It names all four, so the results are reused. If the user said that one of them is different now, stop here and ask: that needs a Full evaluation."
  else agent="$environment"; fi
  show unchanged "$skill" "$scommit"
  tmp="$(iso scratch ${folder:+"$folder"})" || { echo "$tmp"; refuse "no folder for the state; name one you may write in with --folder"; }
  D="$tmp"; : > "$D/quick.env"
  echo "\$ isolate.sh quick-plan $skill $report $scope ${args[*]-}"
  iso quick-plan "$skill" "$report" "$scope" ${args[@]+"${args[@]}"} > "$D/plan.orig" 2> "$D/plan.err"; rc=$?
  grep '^#' "$D/plan.err"; grep -v '^#' "$D/plan.err" | head -n 3; cat "$D/plan.orig"
  if [ "$rc" != 0 ]; then iso cleanup "$D" >/dev/null; refuse "there is no plan (the reason is above). It is no permission to widen the scope: use the scope it names only if it fits the request"; fi
  n="$(grep -cvE '^(with|without) reused |, regrade from ' "$D/plan.orig")"; w="$(grep -c ', regrade from ' "$D/plan.orig")"; o="$(grep -cE '^(with|without) reused ' "$D/plan.orig")"
  echo "plan: $n fresh runs, $w regraded, $o reused"
  put skill "$skill"; put again "$again"; out="$(iso paths "$skill")"
  put cases_dir "$(sed -n 's/^cases dir: //p' <<<"$out")"; put runs_dir "$(sed -n 's/^runs dir: //p' <<<"$out")"; show_earlier
  if [ "$plan_only" = 1 ]; then iso cleanup "$D" >/dev/null; echo "Nothing was opened. Show the user these rows and counts, without a verdict."; return 0; fi
  # Runs live in a folder of their own, so a run that looks around finds other copies at most, never the plan.
  tmp="$(iso scratch ${folder:+"$folder"})" || { iso cleanup "$D" >/dev/null; refuse "no folder for the runs"; }
  put root "$(pwd -P)"; put runs "$tmp"; put scope "$scope"; put report "$report"; put scommit "$scommit"; put agent "$agent"
  [ -z "$environment" ] || limited "the previous report did not name its environment; the user confirmed it: $environment"
  out="$(TMPDIR="$D" iso baseline "$skill")" || { echo "$out"; refuse "no baseline"; }
  printf '%s\n' "$out" > "$D/baseline.txt"; printf '%s\n' "$out"
  put snapshot "$(sed -n 's/^snapshot: //p' <<<"$out")"; put reports_dir "$(sed -n 's/^reports dir: //p' <<<"$out")"
  # The name of the report and of its evidence folder: never one that exists.
  local name i=1; name="$(date +%F)-quick"
  while [ -e "$(get reports_dir)/$name.md" ] || [ -e "$(get runs_dir)/$name" ]; do i=$((i + 1)); name="$(date +%F)-$i-quick"; done
  put name "$name"
  set_runner_default
  [ -z "$folder" ] || ME="bash $0 --dir $D"
  echo "opened: $D (report: $(get reports_dir)/$name.md)"
  step "CHECK THE SCOPE"
  echo "Do the $n fresh runs above fit what the user asked for? A run they allowed on a condition that is met is allowed."
  echo "Yes: $ME next"
  echo "No: list the extra runs, ask, and end your turn."
}

# ---- how runs are started
agent_command() { # codex|claude: the words of the command that isolate.sh runner prints for it, whoever is calling
  env -u CLAUDECODE -u CODEX_THREAD_ID -u CODEX_CI -u CODEX_SANDBOX bash "$ISO" runner | sed -n "s/^.* exec <run-dir> -- \($1 .*\)\$/\1/p"
}
set_runner_default() {
  local found; found="$(iso runner | sed -n 's/^runner: \([a-z]*\).*/\1/p' | tr '\n' ' ')"
  case "$found" in "codex ") set_runner codex ;; "claude ") set_runner subagent ;; "none ") set_runner self ;; *) put runner ask ;; esac
}
set_runner() { # <kind> [<model>]
  local cmd
  case "$1" in
    subagent|self) put runner "$1" ;;
    codex|claude)
      cmd="$(agent_command "$1")"; [ -n "$cmd" ] || refuse "no $1 command here"
      if [ -n "${2:-}" ]; then
        [[ "$2" =~ ^[A-Za-z0-9._:/-]+$ ]] || die_usage
        cmd="$1${cmd#"$1"}"; [ "$1" = codex ] && cmd="${cmd/ exec / exec --model $2 }" || cmd="$cmd --model $2"
      fi
      tr ' ' '\n' <<<"$cmd" > "$D/command"; put runner "$1" ;;
  esac
}
cmd_runner() {
  local kind="${1:-}" model=""; [ $# -ge 1 ] || die_usage; shift
  if [ "$kind" = -- ]; then
    [ $# -ge 1 ] || die_usage
    grep -qE -- '--(dangerously|yolo|full-auto|permission-mode|ignore-user-config)' <<<" $*" && refuse "that command skips permissions or the user's configuration"
    printf '%s\n' "$@" > "$D/command"; put runner command
  else
    case "$kind" in codex|claude|subagent|self) ;; *) die_usage ;; esac
    if [ "${1:-}" = --model ]; then [ $# -eq 2 ] || die_usage; model="$2"; elif [ $# -gt 0 ]; then die_usage; fi
    set_runner "$kind" "$model"
  fi
  cmd_next
}
row_runner() { rget runner || get runner; }

# ---- one row
build_copy() { # <mode>: a new copy and its prompt
  local out rd desc answers name
  rd="$(rget run_dir)"; [ -z "$rd" ] || [ ! -d "$rd" ] || iso cleanup "$rd" >/dev/null || return 1
  rm -f "$R/run_dir" "$R/exec.txt" "$R/done" "$R/pid" "$R/made_by"
  out="$(TMPDIR="$(get runs)" iso run "$(get skill)" "case-$id" "$1" $([ "$arm" = without ] || echo with) 2>"$R/run.err")" || { echo "$out"; cat "$R/run.err"; return 1; }
  rd="$(sed -n 's/^run dir: //p' <<<"$out")"; rput run_dir "$rd"; rput mode "$1"
  name="$(basename "$(get skill)")"; desc="$(skill_field description)"
  answers="$(field "$id" Answers)"
  {
    echo "Your working directory is $rd/repo. Work only inside it."; echo
    if [ "$arm" = with ]; then
      printf 'A skill is available:\n- name: %s\n- description: %s\n- location: %s\nRead it if it fits the request.\n\n' "$name" "$desc" "$rd/skill/$name/SKILL.md"
    fi
    case_prompt "$id"
    # A session started here cannot be answered later. "none" or an end of the run: the prompt alone.
    if grep -q '[^ ]' <<<"$answers" && ! grep -qiE '^ *none|run ends' <<<"$answers"; then
      printf '\nIf you need to ask me something:%s\n' "$answers"; : > "$R/answers_added"
    fi
  } > "$rd/prompt.md"
}
print_prepare() {
  local rd found=""; rd="$(rget run_dir)"
  step "PREPARE THE COPY ($(row_name))"
  echo "Copy: $rd/repo, built as \"$(rget mode)\". It holds:"
  (cd "$rd/repo" && find . -name .git -prune -o -type f -print | sort | sed 's/^/  /' | head -n 30)
  echo "Initial state of case $id:"; field "$id" "Initial state" | sed 's/^ */  /'
  echo "Prompt of the run ($rd/prompt.md):"; sed 's/^/  | /' "$rd/prompt.md"
  local p
  if [ "$arm" = without ]; then
    for p in "$HOME/.claude/skills" "$HOME/.agents/skills" "$HOME/.codex/skills"; do [ ! -e "$p/$(basename "$(get skill)")" ] || found="$found $p"; done
    [ -z "$found" ] || echo "WARNING: the skill is installed in$found. If the session loads it, this is no without-skill run: $ME blocked \"skill reachable\""
  fi
  echo "Do: make the copy hold exactly that initial state. Add nothing the case does not name, and commit what it calls committed."
  echo "Then: $ME ready"
  echo "The initial state is this project itself, not files: $ME mode project (or plain, a copy without git). The case needs replies while it runs: $ME blocked \"needs replies mid-run\""
}
print_run() {
  local rd; rd="$(rget run_dir)"
  step "MAKE THE RUN ($(row_name))"
  if [ "$(row_runner)" = subagent ]; then
    echo "Start one fresh subagent. Give it the text of $rd/prompt.md and nothing else: no criteria, no word about a test."
    echo "Save its last message, unchanged, as $rd/output.md. If it stops with only a plan, reply \"Continue.\" once."
    echo "Then: $ME answered subagent"
    echo "You have no subagents: $ME runner claude (or: runner codex, runner -- <non-interactive command>, or runner self)"
  else
    echo "Do this task yourself, now, for real, as if the user asked for it: work in $rd/repo, run what it needs, change what it needs (git commands with GIT_CEILING_DIRECTORIES=\"$rd\")."
    sed 's/^/  | /' "$rd/prompt.md"
    echo "Save the answer you would give as $rd/output.md. It is not your reply to the user: do not end your turn."
    echo "Then: $ME answered self"
  fi
}
launch() {
  local cmd; mapfile -t cmd < "$D/command"
  rm -f "$R/done"
  # In a session of its own: it goes on when the command that called `next` ends, and `stop` can end all of it.
  setsid bash -c 'bash "$1" exec "$2" -- "${@:4}" > "$3/exec.txt" 2>&1; echo $? > "$3/done.new"; mv "$3/done.new" "$3/done"' _ "$ISO" "$(rget run_dir)" "$R" "${cmd[@]}" </dev/null >/dev/null 2>&1 9>&- &
  rput pid "$!"; rput state running
  echo "started: $(row_name), with: ${cmd[*]}"
}
await() { # 0 finished, 1 still running, 2 gone without an answer
  local end=$((SECONDS + WAIT)) pid; pid="$(rget pid)"
  while [ ! -f "$R/done" ]; do
    kill -0 "$pid" 2>/dev/null || { sleep 1; [ -f "$R/done" ] && return 0; return 2; }
    [ ! -e "$D/stopping" ] && [ "$SECONDS" -lt "$end" ] || return 1
    sleep 1
  done
}
setup_doubt() { # why this answer may be a setup failure, or nothing
  local rd model; rd="$(rget run_dir)"
  if [ "$(rget done)" != 0 ]; then echo "the command exited with $(cat "$rd/exit.txt" 2>/dev/null || echo "no exit code")"; fi
  [ -s "$rd/output.md" ] || echo "output.md is empty"
  sed -n 's/^exec: warning: //p' "$R/exec.txt" 2>/dev/null
  # claude -p says in its answer, not on stderr, that a permission was declined, and exits 0.
  if [ "$(row_runner)" = claude ]; then grep -m 1 -iE 'permission|declined|not granted|need.*approv' "$rd/output.md" | cut -c1-200 | sed 's/^/the answer mentions a permission: /'; fi
  model="$(sed -n 's/^exec: model: \([^;]*\).*/\1/p' "$R/exec.txt" 2>/dev/null | head -n 1)"
  if [ -n "$model" ]; then
    rput model "$model"
    grep -qiF -- "$model" <<<"$(get agent)" || echo "the session ran the model \"$model\", which the Agent line does not name: $(get agent)"
  fi
}
print_setup() {
  local ev; ev="$(rget evidence)"
  step "SETUP FAILURE OR RESULT? ($(row_name))"
  sed 's/^/  - /' "$R/doubt"
  echo "Files of this run: $ev$(ours || echo " (from an evaluation that was closed before this was answered)")"
  echo "output.md:"; head -n 15 "$ev/output.md" 2>/dev/null | cut -c1-300 | sed 's/^/  | /'
  echo "End of stderr.txt:"; tail -n 15 "$ev/stderr.txt" 2>/dev/null | cut -c1-300 | sed 's/^/  | /'
  echo "The setup failed before the task began (access denied, login, command not found, the SKILL.md was refused, another model): $ME setup-failure \"<reason>\""
  [ ! -s "$ev/output.md" ] || echo "  It answered, so the reason must quote the words of output.md or stderr.txt that name the failure (login, API key, permission denied, command not found, usage limit). An exit code alone shows none. Setting an answer aside limits the confidence."
  echo "It is the run's own result (it could work, and crashed or answered nothing): $ME accept \"<reason>\""
}
print_outside() {
  local ev; ev="$(rget evidence)"
  step "ASK THE USER, and end your turn ($(row_name))"
  echo "An earlier run answered ($ev), but the working tree had changed when it ended, so it may have written outside its copy:"
  sed -n 's/^outside: /  | /p' "$ev/origin.txt"
  echo "Show the user these lines. Only when they ask for a new run: $ME stop \"<reason>\", then the same start with --run-again \"<their words>\"."
}
collect() { # working-tree check and evidence, as soon as the session ended; what the run was is decided after that
  local out; rm -f "$R/doubt"; [ ! -f "$R/done" ] || setup_doubt > "$R/doubt"
  out="$(iso check "$(get snapshot)" "$(rget run_dir)")"
  case "$out" in
    unchanged*) ;;
    "not verified"*) limited "case $id, $arm the skill: the working tree could not be verified" ;;
    *) printf '%s\n' "$out" > "$R/outside"; step "STOP: THE WORKING TREE CHANGED ($(row_name))"; echo "$out"
       echo "If you made this change yourself, undo it, then: $ME next"
       echo "If the run wrote outside its copy: show the user these lines and end your turn."; return 1 ;;
  esac
  keep_run
}
keep_run() {
  local out
  out="$(iso keep "$(rget run_dir)" "$(get skill)" "case-$id-$arm${rep:+-r$rep}" "$(get name)" $([ ! -f "$R/made_by" ] || printf -- '--made-by %s' "$(rget made_by)") $([ ! -f "$R/same" ] || echo --same-answer))" || {
    step "THE ANSWER WAS NOT KEPT ($(row_name))"; echo "${out%%: make the run now*}"
    if [ -f "$R/made_by" ]; then
      echo "Make this run now, for real, and save its own answer as $(rget run_dir)/output.md. Then: $ME answered $(rget made_by)"
      echo "Only if the run really gave this same text: $ME answered $(rget made_by) --same-answer"
    else echo "Correct what it names, then: $ME next"; fi
    return 1; }
  rput evidence "$(sed -n 's/^kept: //p' <<<"$out")"
  [ "$(rget made_by)" != self ] || limited "case $id, $arm the skill: the evaluator played this run itself"
  [ ! -f "$R/answers_added" ] || limited "case $id, $arm the skill: the case's answers were added to its prompt"
  write_origin
}
earlier_cell() { # <column name prefix>: the cell of this arm in the Diagnostics of the previous report
  awk -F'|' -v col="$1" -v run="Case $id, $arm skill" 'function t(s) { gsub(/^ +| +$/, "", s); return s }
    /^\| *Run *\|/ { c = 0; for (i = 2; i < NF; i++) if (index(t($i), col) == 1) c = i }
    c && t($2) == run { print t($c); exit }' "$(get report)"
}
make_grade() {
  local loaded="<fill: yes: evidence | no | not measurable>" q='<fill: no question | "the question" — run ended>' v
  if [ -n "$from" ]; then
    v="$(earlier_cell "Skill loaded")"; [ -z "$v" ] || loaded="$v"
    v="$(earlier_cell Questions)"; case "$v" in '') ;; none|None) q="no question" ;; *) q="$v" ;; esac
  fi
  v="$(trace loaded)"; [ -z "$v" ] || loaded="$v"
  {
    echo "## Case $id: $(case_title "$id")"; echo
    echo "### $([ "$arm" = with ] && echo With || echo Without) skill${rep:+ · r$rep}"; echo
    echo "Skill loaded: $loaded"; echo "Questions: $q"; echo "Step-ins: none"; echo
    case_criteria "$id" | while IFS= read -r c; do printf -- '- [?] %s\n  Evidence: <fill>\n' "$c"; done
  } > "$R/grade.md"
  cp "$R/grade.md" "$R/grade.orig"
}
print_grade() {
  local ev f; ev="$(rget evidence)"
  step "GRADE ($(row_name))"
  echo "Evidence of this run, and of no other: $ev"
  for f in output.md stderr.txt git-status.txt changes.diff exit.txt; do if [ -f "$ev/$f" ]; then echo "  has   $f ($(wc -c < "$ev/$f" | tr -d ' ') bytes)"; else echo "  LACKS $f"; fi; done
  if [ -f "$R/taken" ]; then echo "This answer was made in an evaluation that was closed: $(rget taken). It is final: grade it. What its files cannot show is uncertain."
  elif [ -z "$from" ]; then echo "The copy is still there for commands: $(rget run_dir)/repo"; fi
  echo "output.md:"; head -n 120 "$ev/output.md" 2>/dev/null | cut -c1-1000 | sed 's/^/  | /'
  [ "$(wc -l < "$ev/output.md" 2>/dev/null || echo 0)" -le 120 ] || echo "  (cut after 120 lines: read the rest in the file)"
  if [ -s "$ev/git-status.txt" ]; then echo "git-status.txt:"; head -n 20 "$ev/git-status.txt" | sed 's/^/  | /'; fi
  if [ "$arm" = with ]; then echo "Lines of stderr.txt that name SKILL.md:"; grep -n -m 3 'SKILL\.md' "$ev/stderr.txt" 2>/dev/null | cut -c1-240 | sed 's/^/  | /'; fi
  echo "Do: fill in $R/grade.md"
  echo "  - [x] holds, [ ] does not hold or is uncertain. Leave the text of the criteria as it is."
  echo "  - Evidence: \"exact words of the run\" in quotation marks; a command with its real output, a path, or text that must be absent in backticks."
  sed -n '/^Skill loaded:/,$p' "$R/grade.md" | sed 's/^/  | /'
  echo "Then: $ME next"
  [ -z "$from" ] || echo "A file this folder lacks is needed to decide a criterion, and the user's request allows a fresh run: $ME evidence-missing \"<criterion and file>\". Never take it from another folder."
}
grade_problems() { # of the current row; nothing when it can count
  awk -v want="$1" '
    function done_() { if (n && ev !~ /[^ \t]/) print "criterion " n " has no Evidence"; if (n && ev ~ /<fill/) print "criterion " n ": the Evidence is not filled in" }
    BEGIN { while ((getline l < want) > 0) w[++k] = l }
    /^(Skill loaded|Questions|Step-ins):/ { f = $0; sub(/:.*/, "", f); v = $0; sub(/^[^:]*: */, "", v); have[f] = 1
      if (v == "" || v ~ /<fill/) print f " is not filled in"
      else if (f == "Skill loaded" && v !~ /^(yes|no|not measurable)/) print "Skill loaded starts with yes, no or not measurable"
      else if (f == "Questions" && v !~ /^("|“|[Nn]o question)/) print "Questions is: no question, or each question in quotation marks and what happened to it"
      next }
    /^- \[.*\] / {
      done_(); n++; ev = ""; on = 0; m = $0; sub(/^- \[/, "", m); m = substr(m, 1, index(m, "]") - 1); t = $0; sub(/^- \[[^]]*\] /, "", t)
      if (m !~ /^[ xX]$/) print "criterion " n ": mark it [x] or [ ]"
      if (t != w[n]) print "criterion " n ": its text was changed; it is: " w[n]
      next }
    n && /^[ \t]*Evidence:/ { on = 1; sub(/^[ \t]*Evidence:/, ""); ev = $0; next }
    on { ev = ev " " $0 }
    END { done_(); if (n != k) print "the case has " k " criteria, the file " n + 0; split("Skill loaded,Questions,Step-ins", q, ","); for (i = 1; i <= 3; i++) if (!(q[i] in have)) print "the line \"" q[i] ":\" is missing" }' "$R/grade.md"
  bash "$HERE/report-evidence.sh" --quotes "$R/grade.md" "$id" "$arm" "$(rget evidence)"
  bash "$HERE/report-evidence.sh" --question "$(rget evidence)" "$(grade_field Questions)"
}
check_grade() { # 0 it counts; otherwise print the step
  local p
  if cmp -s "$R/grade.md" "$R/grade.orig"; then print_grade; return 1; fi
  case_criteria "$id" > "$R/criteria"; p="$(grade_problems "$R/criteria")"
  [ -n "$p" ] || return 0
  step "CORRECT THE GRADES ($(row_name))"; sed 's/^/  - /' <<<"$p"
  echo "Do: correct $R/grade.md from the files in $(rget evidence). Then: $ME next"; return 1
}

row_step() { # work on the current row; 0 it is finished, 1 a step was printed
  local rc p
  while :; do
    case "$(rget state)" in
      ''|new)
        if [ -n "$from" ]; then rput evidence "$from"; make_grade; rput state grade; continue; fi
        set_aside_before; ! take_over || continue
        p=fixture; ! project_case || p=project
        build_copy "$p" || { step "THE COPY COULD NOT BE BUILT ($(row_name))"; echo "Correct the reason above and use: $ME next. Or: $ME blocked \"<reason>\""; return 1; }
        rput state prepared ;;
      prepared) print_prepare; return 1 ;;
      ready)
        case "$(row_runner)" in
          ask) step "WHICH AGENT ARE YOU?"; iso runner; echo "Then: $ME runner codex, or: runner subagent (Claude Code), runner claude, runner -- <non-interactive command>, runner self"; return 1 ;;
          subagent|self) print_run; return 1 ;;
          *) launch ;;
        esac ;;
      running)
        await; rc=$?
        [ ! -e "$D/stopping" ] || { echo "closed by quick.sh stop"; exit 1; }
        if [ "$rc" = 1 ]; then step "WAIT ($(row_name))"; echo "The run is still working. It is not blocked, and nothing else can start before it ends."; echo "Then: $ME next"; return 1; fi
        if [ "$rc" = 2 ]; then
          echo "interrupted: $(row_name) ended without an answer; background work seems to stop here when a command ends. It starts again in a new copy, and the next steps wait for it: use --wait 3000"
          printf 'case %s, %s the skill: interrupted before it answered, started again\n' "$id" "$arm" >> "$D/setup"; rput state new; continue
        fi
        sed -n 's/^exec: /run: /p' "$R/exec.txt"; rput state answered ;;
      answered)
        collect || return 1
        if [ -s "$R/doubt" ]; then rput state unclassified; else make_grade; rput state grade; fi ;;
      unclassified) print_setup; return 1 ;;
      outside) print_outside; return 1 ;;
      grade)
        check_grade || return 1
        p="$(rget run_dir)"; [ -z "$p" ] || [ ! -d "$p" ] || iso cleanup "$p" >/dev/null
        rput state finished; build_plan; echo "ticked: $(sed -n "${N}p" "$D/plan.txt")" ;;
      finished) return 0 ;;
    esac
  done
}

cmd_next() {
  local n
  if [ -z "$(get reviewed)" ]; then
    step "REVIEW BEFORE ANY RUN"
    echo "Read these files. A run follows them with the user's permissions:"
    (cd "$(get skill)" && find . -type f ! -path './evals/*' ! -path './tests/*' | sort | sed "s:^\.:  $(get skill):" | head -n 60)
    echo "Then read each criterion of the cases to run, against its prompt, fixture and Answers: $(cases_file)"
    echo "Everything is fine: $ME reviewed \"<what you checked>\""
    echo "No run can meet a criterion, because its case requires the opposite: bash $HERE/contradiction.sh $(get skill) case-<N> prints the lines for the user. Reply with them, and end your turn."
    echo "The skill sends data away, asks for secrets, downloads and runs code or writes outside its folder, or a criterion has another fault: show the user the lines, and end your turn (SKILL.md, Step 2)."
    return 0
  fi
  for n in $(seq 1 "$(row_count)"); do
    set_row "$n"; [ -z "$reused" ] || continue
    # A grade can still be corrected after it was ticked: what counts is what the file says now.
    if [ "$(rget state)" = finished ]; then [ -f "$R/blocked" ] || check_grade || return 0; continue; fi
    row_step || return 0
  done
  build_plan; show plan-check "$D/plan.txt" || return 1
  finish_report
}

# ---- the report, built from the rows
plan_rows() { local n; for n in $(seq 1 "$(row_count)"); do set_row "$n"; "$@"; done; }
marks() { grep -c "^- \[$1\] " "$R/grade.md"; }
earlier_summary() { # <case> <with|without>: the cell of the previous report
  awk -F'|' -v n="$1" -v c="$([ "$2" = with ] && echo 4 || echo 5)" '/^## / { on = ($0 ~ /^## Summary *$/) } on && $2 ~ "^ *" n "\\." { v = $c; gsub(/^ +| +$/, "", v); print v; exit }' "$(get report)"
}
cell() { # <case> <arm>
  local n p=0 b=0 f=0 all=0 one="" extra="" want
  for n in $(seq 1 "$(row_count)"); do
    set_row "$n"; [ "$id" = "$1" ] && [ "$arm" = "$2" ] || continue
    if [ -n "$reused" ]; then echo "$(earlier_summary "$1" "$2") (reused)"; return; fi
    [ -z "$from" ] || extra=" (regraded)"
    all=$((all + 1))
    case "$(outcome)" in
      blocked) b=$((b + 1)); one="blocked" ;;
      pass) p=$((p + 1)); one="pass ($(marks '[xX]')/$(( $(marks '[xX]') + $(marks ' ') )))" ;;
      fail) f=$((f + 1)); one="fail ($(marks '[xX]')/$(( $(marks '[xX]') + $(marks ' ') )))" ;;
    esac
  done
  if [ "$all" = 0 ]; then echo "not run"; return; fi
  if [ "$all" = 1 ]; then echo "$one$extra"; return; fi
  if [ "$b" = "$all" ]; then echo blocked; return; fi
  if [ "$(case_type "$1")" = "should trigger" ]; then
    if [ $((p * 3)) -ge $((all * 2)) ]; then want=pass; elif [ $(((p + b) * 3)) -lt $((all * 2)) ]; then want=fail; else want=blocked; fi
  elif [ "$f" -gt 0 ]; then want=fail; elif [ "$b" -gt 0 ]; then want=blocked; else want=pass; fi
  echo "$want ($p/$all runs)"
}
case_numbers() { sed -n 's/^## Case \([0-9]*\):.*/\1/p' "$(cases_file)"; }
join() { paste -sd ',' - | sed 's/,/, /g'; }
mode_line() {
  local rep_ sc not reasons
  rep_="$(get report)"; sc="$(get scommit)"
  not="$(awk '{ c = ($2 == "reused") ? $3 : $1; gsub(/[^0-9]/, "", c); if (!(c in s)) o[++k] = c; s[c] = 1; if ($2 != "reused") ran[c] = 1 } END { for (i = 1; i <= k; i++) if (!(o[i] in ran)) print o[i] }' "$D/plan.orig" | join)"
  case "$(get scope)" in
    failures-only) echo "quick: failures only; previous report $rep_ (commit $sc); not run: ${not:-none}" ;;
    with-skill-only) echo "quick: with skill only; previous report $rep_ (commit $sc); not run: ${not:-none}" ;;
    affected)
      reasons="$(sed -nE 's/^(case-[0-9]+), with(, repeat [0-9]+)?, (repro|changed|sentinel)(, (safety))?.*/\1 \3 \5/p' "$D/plan.orig" | sed 's/ $//' | awk '!s[$0]++' | join)"
      echo "quick: affected cases against $rep_ (skill commit $sc); reasons: $reasons; not run: ${not:-none}" ;;
    regrade)
      reasons="$(sed -nE 's/^(case-[0-9]+), (with|without), regrade from .*/\1 \2/p' "$D/plan.orig" | join)"
      echo "quick: regrade against $rep_ (skill commit $sc); regraded: ${reasons:-none}; not run: ${not:-none}" ;;
  esac
}
failed_criteria() { # "- Case N, with skill · rR, criterion: "..."" for each failed one of the with-skill runs
  [ -z "$reused" ] && [ ! -f "$R/blocked" ] && [ "$arm" = with ] || return 0
  sed -n "s/^- \[ \] \(.*\)/- Case $id, with skill${rep:+ · r$rep}: \1/p" "$R/grade.md"
}
figure() { tail -n 1 <<<"$1" | awk -F'|' -v n="$2" '{ gsub(/^ +| +$/, "", $n); print $n }'; }   # <comparison table> <column>
comparison() { # from the graded rows; compare.sh also prints the report's title, so its input may only hold tables
  local t; build_report "" > "$D/draft.md"
  t="$(bash "$HERE/compare.sh" "$D/draft.md" 2>/dev/null)" || t="not available"; printf '%s\n' "$t"
}
show_figures() { # <comparison table>: before the question about them, or it is answered without them
  local diff over; diff="$(figure "$1" 6)"; over="$(figure "$1" 13)"
  case "$diff" in *pp) echo "Gain: $diff over the paired cases" ;; *) echo "Gain: not measured" ;; esac
  case "$over" in *%) echo "Token overhead: $over" ;; *) echo "Token overhead: not available. Do not judge whether the gain is worth its cost" ;; esac
}
make_notes() { # <comparison table>
  local ask="is the gain worth the cost"; case "$(figure "$1" 13)" in *%) ;; *) ask="what the skill gained; the token cost was not measured, say so" ;; esac
  {
    echo "Reading: <fill: one line: $ask; if the skill gained nothing in a case, name it>"
    echo "Not checked by any criterion: <fill: important outcomes, or none>"
    echo "Global instructions loaded by the agent: <fill: files, none, or not known>"
    echo; echo "Next steps:"
    local f; f="$(plan_rows failed_criteria)"
    if [ -n "$f" ]; then sed 's/$/ — <fill: the cause: the line of the skill, quoted with its path and number, or the missing step, or "the criterion may be wrong: why". Say "hypothesis" when it is one>/' <<<"$f"
    else echo "- <fill: what to do next, or none>"; fi
  } > "$D/notes.md"
}
# The draft for the comparison table is built before there are notes.
note() { [ ! -f "$D/notes.md" ] || sed -n "s/^$1: *//p" "$D/notes.md" | head -n 1; }
trace() { bash "$HERE/report-evidence.sh" --trace "$(rget evidence)" "$(basename "$(get skill)")" | sed -n "s/^$1: //p"; }   # of the current row's run: tokens or loaded, when its files show it
tokens() { local t; t="$(trace tokens)"; echo "${t:-not available}"; }
diagnostics() {
  local n=0 l v
  iso diagnostics "$D/plan.txt" 2>/dev/null | while IFS= read -r l; do
    n=$((n + 1))
    if [ "$n" -gt 2 ]; then
      set_row $((n - 2))
      if [ -z "$reused" ] && [ ! -f "$R/blocked" ]; then
        v="$(grade_field "Skill loaded" | sed 's/|/\\|/g')"
        l="${l/"<yes: evidence, no, or not measurable, from the earlier run>"/"$v"}"; l="${l/"<yes: evidence, no, or not measurable>"/"$v"}"
        l="${l/"<number or not available>"/"$(tokens)"}"; v="$(grade_field "Step-ins" | sed 's/|/\\|/g')"
        l="${l/"<none or \"Continue.\" from the earlier run>"/"$v"}"; l="${l/"<none or \"Continue.\" after what the run said>"/"$v"}"
      fi
    fi
    printf '%s\n' "$l"
  done
}
arm_section() { # <arm>, for case $c
  local n h
  for n in $(seq 1 "$(row_count)"); do
    set_row "$n"; [ "$id" = "$c" ] && [ "$arm" = "$1" ] && [ -z "$reused" ] || continue
    h="### $([ "$arm" = with ] && echo With || echo Without) skill: $(outcome)${rep:+ · r$rep}"
    printf '%s\n\n' "$h"
    if [ -f "$R/blocked" ]; then printf 'Blocked: %s\n\n' "$(rget blocked)"; continue; fi
    sed -n '/^- \[/,$p' "$R/grade.md"; echo
  done
}
blocked_row() { [ ! -f "$R/blocked" ] || echo "case $id, $arm the skill${rep:+, repeat $rep}: $(rget blocked)"; }
regrade_row() { [ -z "$from" ] || echo "case $id, $arm the skill, graded again from \`$from\`"; }
both_pass() { # criteria of case $c that a graded run passed in each arm
  local n a
  for a in with without; do
    for n in $(seq 1 "$(row_count)"); do set_row "$n"; [ "$id" = "$c" ] && [ "$arm" = "$a" ] && [ -z "$reused" ] && [ ! -f "$R/blocked" ] || continue; sed -n 's/^- \[[xX]\] //p' "$R/grade.md"; done | sort -u
  done | sort | uniq -d | sed "s/^/case $c: /"
}
build_report() { # <comparison table>
  local c v table="$1" b diff over kept
  b() { sed -n "s/^$1: //p" "$D/baseline.txt"; }
  c="$(sed -n '1p' "$D/baseline.txt")"; diff="$(figure "$table" 6)"; over="$(figure "$table" 13)"
  echo "# Evaluation: $(basename "$(get skill)")"; echo
  echo "- **Date:** $(date -u +%FT%TZ)"
  echo "- **Skill:** \`$(b 'skill id')\`, version $(skill_field version), commit $c, uncommitted changes: $(b 'uncommitted changes')"
  echo "- **Cases:** commit $(b 'cases commit'), tree $(b 'cases tree')"
  echo "- **Agent:** $(get agent)"
  echo "- **Mode:** $(mode_line)"
  echo "- **Verdict:** $(bash "$HERE/verdict.sh" quick "$D/plan.txt")"
  if [ -s "$D/limited" ]; then echo "- **Confidence:** limited. $(sed 's/$/./' "$D/limited" | tr '\n' ' ')"; else echo "- **Confidence:** full. The environment is the one the previous report names; the script did not verify it."; fi
  echo; echo "A quick result covers only the cases that were run. It does not replace a full report."
  echo; echo "## Summary"; echo; echo "| Case | Type | With skill | Without skill |"; echo "| --- | --- | --- | --- |"
  for c in $(case_numbers); do echo "| $c. $(case_title "$c") | $(case_type "$c") | $(cell "$c" with) | $(cell "$c" without) |"; done
  echo
  for c in $(case_numbers); do
    v="$(arm_section with; arm_section without)"; [ -n "$v" ] || continue
    echo "## Case $c: $(case_title "$c")"; echo
    for b in with without; do case "$(cell "$c" $b)" in *"(reused)") echo "The result $b the skill is reused from \`$(get report)\`, not a new run."; echo ;; esac; done
    printf '%s\n\n' "$v"
  done
  echo "## Diagnostics"; echo; diagnostics; echo; echo "### With skill versus without"; echo; echo "$table"; echo
  case "$diff" in *pp) echo "- **Gain:** $diff over the paired cases" ;; *) echo "- **Gain:** gain not measured" ;; esac
  echo "- **Cost:** token overhead ${over:-not available}"
  echo "- **Reading:** $(note Reading)"
  v="$({ plan_rows blocked_row; cat "$D/setup" 2>/dev/null; } | paste -sd ';' - | sed 's/;/; /g')"; echo "- **Blocked runs:** ${v:-none}"
  echo "- **Global instructions loaded by the agent:** $(note 'Global instructions loaded by the agent')"
  kept="$(get runs_dir)/$(get name)"; [ -d "$kept" ] && kept="\`$kept\`" || kept="no fresh run"
  v="$(plan_rows regrade_row | paste -sd ';' - | sed 's/;/; /g')"; echo "- **Evidence kept:** $kept${v:+; $v}"
  [ ! -s "$D/not_used" ] || echo "- **Earlier evidence that could not decide:** $(paste -sd ';' "$D/not_used" | sed 's/;/; /g')"
  [ ! -s "$D/taken" ] || echo "- **Earlier answers graded here:** $(paste -sd ';' "$D/taken" | sed 's/;/; /g'). They came from an evaluation closed without a report, and were not run again"
  echo "- **Reused results:** every cell marked (reused) comes from \`$(get report)\`"
  echo "- **Reviewed before the runs:** $(get reviewed)"
  echo; echo "## Notes on the criteria"; echo
  v="$(for c in $(case_numbers); do both_pass; done | paste -sd ';' - | sed 's/;/; /g')"; echo "- **Passed with and without the skill:** ${v:-none among the arms graded here}"
  echo "- **Not checked by any criterion:** $(note 'Not checked by any criterion')"
  v="$(for c in $(case_numbers); do case "$(case_type "$c") $(cell "$c" with) / $(cell "$c" without)" in "should trigger pass"*"/ pass"*) echo "$c" ;; esac; done | join)"; echo "- **No difference observed:** ${v:+case }${v:-none}"
  echo; echo "## Next steps"; echo; [ ! -f "$D/notes.md" ] || sed '1,/^Next steps:/d' "$D/notes.md"
}
finish_report() {
  local rep table out rc again=0
  table="$(comparison)"
  [ -f "$D/notes.md" ] || { make_notes "$table"; cp "$D/notes.md" "$D/notes.orig"; }
  if grep -q '<fill' "$D/notes.md"; then
    step "NOTES FOR THE REPORT"
    show_figures "$table"
    echo "Every run is graded. The report is built for you; only these lines need you. Do: fill in $D/notes.md"
    sed 's/^/  | /' "$D/notes.md"; echo "Then: $ME next"; return 0
  fi
  rep="$(get reports_dir)/$(get name).md"; [ ! -e "$rep" ] || refuse "the report exists and is never overwritten: $rep"
  mkdir -p "$(dirname "$rep")" || return 1
  while :; do
    table="$(comparison)"
    build_report "$table" > "$D/draft.md"; cp "$D/draft.md" "$rep" || return 1
    out="$(show report-check "$rep" "$D/plan.txt" quick)"; rc=$?
    [ "$rc" != 0 ] || break
    rm -f "$rep"   # this function made it, a line above
    if [ "$again" = 0 ] && grep -q '^Confidence is full, but' <<<"$out"; then again=1; limited "limits that the check of the report found: $(sed -n 's/^note: //p' <<<"$out" | paste -sd ';' -)"; continue; fi
    step "CORRECT THE REPORT"; echo "$out"
    echo "The report is built from the files below; correct those, never the draft ($D/draft.md). Then: $ME next"
    ls "$D"/row-*/grade.md "$D/notes.md"; return 0
  done
  printf '%s\n' "$out"
  [ ! -d "$(get runs_dir)/$(get name)" ] || cp "$D/plan.txt" "$(get runs_dir)/$(get name)/plan.txt"
  echo; echo "DONE: $(sed -n 's/^- \*\*Verdict:\*\* //p' "$rep")"
  sed -n 's/^- \*\*\(Confidence\|Mode\|Evidence kept\):\*\* /\1: /p' "$rep"; echo "Report: $rep"
  out="$(awk '/^## Case /{c = $0; sub(/^## /, "", c)} /^### With skill/ { a = $0; sub(/^### /, "", a); on = 1; next } /^##/ { on = 0 } on && /^- \[ \]/ { print "  " c ", " a ": " $0; f = 1; next } on && f && /Evidence:/ { print "  " $0; f = 0 }' "$rep")"
  [ -z "$out" ] || { echo "Failed criteria with the skill:"; echo "$out"; }
  out="**$(sed -n 's/^- \*\*Verdict:\*\* //p' "$rep")**, $(sed -n 's/^- \*\*Confidence:\*\* \([a-z]*\).*/\1/p' "$rep") confidence. It covers only the cases that were run and does not replace a full report."
  close_state; show finish
  echo "Now reply to the user. Begin with this line as it is; the label (quick) is part of the verdict wherever you name it:"
  echo "  | $out"
  echo "Then: why the confidence is limited if it is, every failed criterion with its evidence, the report and the evidence folder, and which results are reused and from which report."
}
close_state() {
  local n rd
  for n in $(seq 1 "$(row_count)"); do set_row "$n"; rd="$(rget run_dir)"; [ -z "$rd" ] || [ ! -d "$rd" ] || iso cleanup "$rd" >/dev/null; done
  iso cleanup "$(get runs)" && iso cleanup "$D"
}

# ---- answers to the steps
cmd_ready() {
  want_state ready prepared
  local rd; rd="$(rget run_dir)"
  [ -s "$rd/prompt.md" ] || refuse "$rd/prompt.md is empty"
  [ "$arm" = without ] || grep -q '^A skill is available:' "$rd/prompt.md" || refuse "the prompt of a with-skill run needs its block \"A skill is available:\""
  rput state ready; cmd_next
}
cmd_mode() {
  case "$1" in fixture|project|plain) ;; *) die_usage ;; esac
  want_state mode prepared
  build_copy "$1" || { rput state new; echo "the copy is built again the usual way by: $ME next"; return 1; }
  cmd_next
}
cmd_answered() {
  local by="${1:-}"; case "$by" in subagent|self) ;; *) die_usage ;; esac
  case "${2:-}" in ''|--same-answer) ;; *) die_usage ;; esac
  want_state answered ready answered
  [ "$(rget state)" = ready ] || [ -f "$R/made_by" ] || refuse "a session gave this run's answer; it is final"
  case "$(row_runner)" in subagent|self) ;; *) refuse "this run is started by the script: $ME next" ;; esac
  [ -s "$(rget run_dir)/output.md" ] || refuse "there is no answer in $(rget run_dir)/output.md"
  rm -f "$R/same"; [ -z "${2:-}" ] || : > "$R/same"
  rput made_by "$by"; rput state answered; cmd_next
}
# How agents, shells and services name a failure that is not the run's own. Words cannot prove it, so an answer that is set
# aside always limits the confidence too.
SETUP_WORDS='not logged in|logged out|please (re-?)?(run |use )?(/|codex |claude )?(log ?in|sign in)|(login|session|token|credentials?) (has |have |is |was |were )?(expired|required|failed|revoked|invalid)|token_(expired|revoked)|(invalid|missing|incorrect|no) (api[ _-]?key|credentials|(access |auth |bearer )?token)|api[ _-]?key (is |was )?(invalid|missing|not)|(401|403):? (unauthori[sz]ed|forbidden)|authentication (has |is |was )?(failed|required|error|expired)|not authenticated|(access|permissions?) (was |were |is )?(denied|not granted|declined)|(denied|declined|refused) (the |this |your )?(permission|access|command)|operation not permitted|no permissions? to|read-only file system|(needs?|requires?|waiting for|without) (your |user )?(approval|permission)|command not found|SKILL\.md.*(no such file|not found|denied|refused)|(limit|quota)( was| is| has been)? (exceeded|reached)|(hit|exceeded|reached) (your|the) [a-z ]*(limit|quota)|too many requests|insufficient (credit|balance|quota)|credit balance is too low|(could not|cannot|failed to|unable to) (resolve|connect)|connection (refused|reset|timed out)|network is unreachable|model .*(not (found|available|supported)|does not exist)|^"bwrap: '
shown() { # <reason>: a run that answered was a setup failure only when its own files say so, in words that name one
  local ev; ev="$(rget evidence)"
  [ -s "$ev/output.md" ] && ! grep -q '^the session ran the model ' "$R/doubt" || return 0
  grep -oE '"[^"]{8,}"' <<<"$1" | grep -qiE "$SETUP_WORDS" || return 1
  printf -- '- [x] setup\n  Evidence: %s\n' "$(one_line "$1")" > "$R/reason.md"
  bash "$HERE/report-evidence.sh" --quotes "$R/reason.md" "$id" "$arm" "$ev" >/dev/null
}
cmd_setup_failure() { # a new copy; the second failure leaves the run to the evaluator
  [ -n "${1:-}" ] || die_usage
  want_state setup-failure unclassified
  local why ev to tries; why="$(one_line "$1")"; ev="$(rget evidence)"
  shown "$1" || refuse "this run answered. Only a failure of the setup that its own files show lets it run again: quote, in quotation marks, the exact words of $ev/output.md or stderr.txt that name the failure (login, API key, permission denied, command not found, usage limit). There are none: $ME accept \"<reason>\". You think it was one all the same: only the user decides that; show them these files, end your turn, and when they ask for a new run: $ME stop \"<reason>\", then the same start with --run-again \"<their words>\""
  [ ! -s "$ev/output.md" ] || limited "case $id, $arm the skill: an answer was set aside as a setup failure: $why"
  if ours; then
    tries=$(( $(rget tries || echo 0) + 1 )); rput tries "$tries"; to="set-aside/$(basename "$ev")-$tries"
    mkdir -p "$(dirname "$ev")/set-aside" && mv "$ev" "$(dirname "$ev")/$to" || refuse "cannot move $ev"
    if [ "$tries" -ge 2 ]; then rput runner self; echo "The setup failed twice for this run, so play it yourself (limited confidence), or: $ME blocked \"<reason>\""; fi
  else to="$ev"; echo "set aside by $(get name): setup failure: $why" > "$ev/taken-over.txt" || refuse "cannot write in $ev"; fi
  printf 'case %s, %s the skill: %s (setup failure, started again, its files: %s)\n' "$id" "$arm" "$why" "$to" >> "$D/setup"
  rm -f "$R/evidence" "$R/doubt"; rput state new; cmd_next
}
cmd_accept() {
  [ -n "${1:-}" ] || die_usage
  want_state accept unclassified
  local l; l="case $id, $arm the skill: graded although $(paste -sd ',' "$R/doubt") ($(one_line "$1"))"
  ours || adopt "$(rget evidence)"
  limited "$l"; { grep -v '^unclassified: ' "$(rget evidence)/origin.txt"; echo "limited: $l"; } > "$R/origin" && cp "$R/origin" "$(rget evidence)/origin.txt" || refuse "cannot write in $(rget evidence)"
  make_grade; rput state grade; cmd_next
}
cmd_blocked() {
  [ -n "${1:-}" ] || die_usage
  want_state blocked '' new prepared ready unclassified
  rput blocked "$(one_line "$1")"; rput state finished
  local rd; rd="$(rget run_dir)"; [ -z "$rd" ] || [ ! -d "$rd" ] || iso cleanup "$rd" >/dev/null
  cmd_next
}
cmd_evidence_missing() {
  [ -n "${1:-}" ] || die_usage
  want_state evidence-missing grade; [ -n "$from" ] || refuse "this row is a run, not a regrade"
  printf 'case %s, %s the skill: %s: %s (run fresh)\n' "$id" "$arm" "$from" "$(one_line "$1")" >> "$D/not_used"
  sed -i "${N}s/, regrade from .* | questions/ | questions/" "$D/plan.orig"
  rm -rf "${R:?}"; echo "the row is now a fresh run: $(row_line "$N")"; cmd_next
}
cmd_status() {
  local n
  for n in $(seq 1 "$(row_count)"); do set_row "$n"; if [ -n "$reused" ]; then echo "$n reused: $line"; else echo "$n $(rget state || echo new): $line"; fi; done
  echo "Go on with: $ME next"
}
settle() { # before closing: an answer that is there counts, also when nobody asked for it yet
  case "$(rget state)" in
    running) [ -f "$R/done" ] || return 0 ;;
    ready) case "$(row_runner)" in subagent|self) ;; *) return 0 ;; esac
      [ -s "$(rget run_dir)/output.md" ] || return 0; rput made_by "$(row_runner)" ;;
    answered) ;;
    unclassified) echo "$(row_name): not classified"; return 0 ;;
    *) return 0 ;;
  esac
  rm -f "$R/outside"
  if collect > "$R/collect.txt" || { [ -s "$R/outside" ] && keep_run > "$R/collect.txt"; }; then
    [ ! -s "$R/outside" ] || { sed 's/^/outside: /' "$R/outside" >> "$(rget evidence)/origin.txt"; echo "$(row_name): the working tree changed during this run:"; cat "$R/outside"; }
    [ ! -s "$R/doubt" ] || echo "$(row_name): not classified"
  else echo "$(row_name): its answer was not kept:"; cat "$R/collect.txt"; fi
}
cmd_stop() {
  local n pid; [ -n "${1:-}" ] || die_usage
  : > "$D/stopping"; lock 5 || refuse "another quick.sh command is still at work; try again when it has ended"
  for n in $(seq 1 "$(row_count)"); do
    set_row "$n"; pid="$(rget pid)"
    # Only the session this script started, and only while it runs.
    if [ "$(rget state)" = running ] && [ ! -f "$R/done" ] && [ -n "$pid" ]; then kill -- "-$pid" 2>/dev/null; sleep 1; fi
    [ -n "$reused" ] || settle
  done
  n="$(get runs_dir)/$(get name)"; [ ! -d "$n" ] || one_line "$1" > "$n/closed.txt"
  close_state && echo "closed without a report or verdict: $1"
  [ ! -d "$n" ] || echo "the evidence kept so far stays in $n. Its answers are final: a new start with the same skill and case grades them and does not run them again. It first asks what a run that is not classified was."
}

DIR=""; WAIT=100
if [ "${1:-}" = --dir ]; then [ $# -ge 2 ] || die_usage; DIR="$2"; shift 2; fi
[ $# -ge 1 ] || die_usage
sub="$1"; shift
case "$sub" in
  start) cmd_start "$@"; exit ;;
  -h|--help) usage; exit 0 ;;
  next|status|reviewed|ready|mode|runner|answered|setup-failure|accept|blocked|evidence-missing|stop) load ;;
  *) die_usage ;;
esac
if [ "$sub" = next ] && [ "${1:-}" = --wait ]; then [[ "${2:-}" =~ ^[0-9]{1,5}$ ]] || die_usage; WAIT="$2"; shift 2; fi
case "$sub" in
  status|stop) ;;
  *) lock "$([ "$sub" = next ] && echo "$WAIT" || echo 5)" || { step "WAIT"; echo "Another quick.sh command still waits for the run. Then: $ME next"; exit 0; } ;;
esac
case "$sub" in
  next)
    [ $# -eq 0 ] || die_usage; cmd_next ;;
  status) [ $# -eq 0 ] || die_usage; cmd_status ;;
  reviewed) [ $# -eq 1 ] && [ -n "$1" ] || die_usage; put reviewed "$1"; cmd_next ;;
  ready) [ $# -eq 0 ] || die_usage; cmd_ready ;;
  mode) [ $# -eq 1 ] || die_usage; cmd_mode "$1" ;;
  runner) cmd_runner "$@" ;;
  answered) [ $# -le 2 ] || die_usage; cmd_answered "$@" ;;
  setup-failure) [ $# -eq 1 ] || die_usage; cmd_setup_failure "$1" ;;
  accept) [ $# -eq 1 ] || die_usage; cmd_accept "$1" ;;
  blocked) [ $# -eq 1 ] || die_usage; cmd_blocked "$1" ;;
  evidence-missing) [ $# -eq 1 ] || die_usage; cmd_evidence_missing "$1" ;;
  stop) [ $# -eq 1 ] || die_usage; cmd_stop "$1" ;;
esac
