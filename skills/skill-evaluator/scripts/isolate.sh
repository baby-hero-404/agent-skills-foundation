#!/usr/bin/env bash
# Make clean, isolated copies of a workspace for skill evaluation runs.
# Usage and exit codes: references/isolation.md. Run from the root of the repository that holds the skill.
# Writes only inside the folders it creates (mktemp) and the git worktree list; never uses the network.
# Needs bash, coreutils, git and awk.

set -o pipefail

usage() {
  cat <<'EOF2'
isolate.sh <command> [arguments]
  preflight                                     check that the tools the runs and scripts need are present
  runner                                        find the agent CLI that can start a fresh session for each run, and print the "exec" command; "runner: none" (exit 1) when there is none
  layout [<root>]                               list every skill and namespace folder under <root> (default .): the one place that says where skills live
  paths <skill-path>                            print the skill id, its cases, reports and runs (kept evidence) directories (the one place these paths are defined)
  paths --workflow <name>                       the same two directories for a multi-skill workflow
  paths --roots                                 print the evaluation root folders (evals, cases, workflows, reports, fixtures)
  baseline <skill-path>                         print commit, "uncommitted changes: yes|no" for the skill, and the snapshot file
  unchanged <skill-path> <commit> [case-N]      has the skill (without evals/), or one case and its fixtures, changed since <commit>?
                                                both forms also watch the companion skills (see companions); the case form also watches stage.sh
  case-change <skill-path> <commit> case-N      what changed in one case since <commit>: "unchanged" (exit 0), "criteria-only" (exit 3),
                                                or "changed: <parts>" (exit 4); the Why line is ignored; error exit 1
  companions <skill-path>                       list the skills the cases' stage.sh copies into every run (stage_add_skill, stage_repo_skills)
  scratch [<folder>]                            make a folder for TMPDIR with a name that does not tell a run it is a test, and print it. It stays inside
                                                <folder>, the one you may write in (default: this repository): in the git directory when that is inside, else in <folder>
  run <skill-path> <case-N> fixture [with]      new run folder with a fresh repository of the case's fixture files; "with" adds the skill copy
  run <skill-path> <case-N> project [with]      same, from a new repository of HEAD's files (no history) without the committed skill
  run <skill-path> <case-N> plain [with]        same, from a plain copy of the project (no git)
                                                each also writes the case's prompt to <run-dir>/prompt.md, with the case's Answers at its end. Add --replies
                                                last only when you can reply to the run while it works: the Answers then stay out, and you send them
  check <snapshot> [<run-dir>]                  compare the working tree (status and file contents) with the snapshot "baseline" printed, from any folder;
                                                with <run-dir>, also record the result there as check.txt, which "keep" needs
  cleanup <run-dir>                             remove a run folder made by "run" (and its worktree) or a "scratch" folder with no run folder left in it; refuses any other folder
  keep <run-dir> <skill-path> <label> [<evaluation>] [--made-by subagent|self [--same-answer]]  copy the run's prompt, output, stderr, exit code, check.txt, git status and diff to <runs dir>/<evaluation>/<label> (label: case-N-with|without[-rN]; evaluation: the report's file name without .md, default today's date); all or nothing, never overwrites; made-by.txt says who gave the answer: "exec" is seen from the run folder, any other needs --made-by; one that repeats an answer kept from an earlier evaluation also needs --same-answer
  finish                                        prune worktrees and list them
  quick-baseline <skill-path> [--scope <scope>] [<report>]
                                                newest eligible Full or just <report>; clean skill required except for --scope with-skill-only
  cases <skill-path>                            count the cases of the skill and list each one with its type; exit 1 when there is no cases.md
  quick-plan <skill-path> <report> failures-only|with-skill-only [case-N:with|without ...] [--fresh <text>]
                                                print the quick-mode run plan: rows to run and rows reused from <report>; blocked arms are found in <report>, the
                                                case-N:arm list adds more. An arm whose result can be reused is refused there, unless --fresh gives the user's own
                                                words that agree to run it again
  quick-plan <skill-path> <report> affected case-N=repro|changed|sentinel[+safety] ... [case-N:without=<evidence dir> ...]
                                                changed skill: run the with arm of the named cases (3 repeats with +safety), reuse every arm of the others
  quick-plan <skill-path> <report> regrade case-N:with|without=<evidence dir> ...
                                                unchanged skill, criteria-only cases: grade the earlier runs again from their evidence folders; an arm without a folder is run
  plan <skill-path> [repeats] [--can-be-met case-N:<criterion> '<words of the case>']...
                                                print the full run plan: a with row per case and repeat, a without row per should-trigger case.
                                                Refused, on stderr, while a criterion forbids text that a file of its fixture already holds
                                                (contradiction.sh scan): report the contradiction, or give the words that let a run remove it
  tick <plan> <label> pass|fail <run-dir> <questions>
                                                record a graded run in its plan line (label: as for "keep"; run-dir: its run folder or kept evidence).
                                                <questions>: no question, or each one as "<question>" — "<reply sent>" or "<question>" — run ended;
                                                refuses a question the run did not ask, "no question" when its answer ends with one, and a reply
                                                that cannot have been sent.
                                                Again for the same run: corrects the line
  tick <plan> <label> blocked <reason>          record a run that could not be made
  report-check <report> <plan> full|quick       check header, sections, verdict, Mode and each run's Diagnostics Questions against the plan, and the
                                                criterion lines against cases.md, and the comparison table, quotes, ticked criteria and check.txt against the kept evidence (report-evidence.sh)
  plan-check <plan>                             list unfinished rows and missing question logs; "plan: complete" when none
  diagnostics <plan> [<evidence folder>]        print the Diagnostics table of a complete plan: Run and Questions filled from the plan; with the folder
                                                that "keep" filled for this evaluation, also Skill loaded and Tokens where a run's trace shows them,
                                                and the Confidence line when a run was given something that limits it; placeholders for the rest
  exec <run-dir> -- <command...>                run <command> in <run-dir>/repo with <run-dir>/prompt.md on stdin; save output.md, stderr.txt, exit.txt
Exit: 0 ok, 1 refused or differs, 64 usage (case-change: 3 criteria-only, 4 changed).
EOF2
}
die_usage() { usage >&2; exit 64; }
case "$0" in */*) SELF="${0%/*}/.." ;; *) SELF=.. ;; esac; SELF="$(cd -P . && cd "$SELF" && pwd)"   # this skill's folder, by the name it was called with
RUN_ID=".isolate-run-id"   # which skill, case and arm `run` made the folder for, and where `keep` put it
PROMPT_COPY=".isolate-prompt"   # the prompt as `run` wrote it, when the case's answers are in it: `exec` names it when they are gone
MARKER=".isolate-run-dir"   # written by `run` at the top of each run folder (outside repo/); `cleanup` removes nothing else
# Single source of truth for the evaluation directory layout (AGENTS.md rule 9).
# Every script and checker reads these roots from `isolate.sh layout` / `isolate.sh paths`.
EVALS_ROOT="evals"
CASES_ROOT="$EVALS_ROOT/cases"
WORKFLOWS_ROOT="$EVALS_ROOT/workflows"
REPORTS_ROOT="$EVALS_ROOT/reports"
RUNS_ROOT="$EVALS_ROOT/runs"   # evidence kept from runs, for a later regrade (`keep`)
FIXTURES_SUB="files"
git_eval() { git -c user.name=eval -c user.email=eval@localhost "$@"; }

cmd_preflight() {
  local t missing=""
  for t in git awk sed find cp diff mktemp sha256sum; do command -v "$t" >/dev/null 2>&1 || missing="$missing $t"; done
  if [ -n "$missing" ]; then echo "missing:$missing"; return 1; fi
  echo "preflight: ok"
}

# The agents whose non-interactive command is known here. The command reads the prompt on stdin, prints the answer, and has
# no flag for the model, the sandbox or permissions: those stay as the user configured them.
runner_command() {
  case "$1" in
    codex) echo "codex exec --ephemeral --skip-git-repo-check -" ;;
    claude) echo "claude -p --no-session-persistence" ;;
  esac
}
# Print the CLIs that can start a session, one per line: only the calling agent's own when its variables name exactly one.
runner_agents() {
  local a me=""
  [ -z "${CODEX_THREAD_ID:-}${CODEX_CI:-}${CODEX_SANDBOX:-}" ] || me="$me codex"
  [ -z "${CLAUDECODE:-}" ] || me="$me claude"
  me="${me# }"; case "$me" in codex|claude) ;; *) me="codex claude" ;; esac
  for a in $me; do command -v "$a" >/dev/null 2>&1 && printf '%s\n' "$a"; done
  return 0
}
cmd_runner() {
  local a list; list="$(runner_agents)"
  if [ -z "$list" ]; then
    echo "runner: none (no codex or claude command here). If you are another agent with a non-interactive command, start each run with it: bash $0 exec <run-dir> -- <command>. If not, play each run yourself (limited confidence); this is no reason to stop"
    return 1
  fi
  for a in $list; do
    echo "runner: $a"
    if [ "$a" = claude ]; then
      echo "  first choice: a fresh subagent for each run. It has this session's permissions. Give it the text of <run-dir>/prompt.md and <run-dir>/repo as its folder, and save its answer unchanged as <run-dir>/output.md. If you can continue it (send it a message later), make its copy with \"run ... --replies\" and answer its questions"
      echo "  no subagents: bash $0 exec <run-dir> -- $(runner_command claude)"
      echo "  That session declines whatever the user's settings do not already allow, and still exits 0. An answer that says it could not read the SKILL.md or do the task for that reason is a setup failure, not a result. Do not add a flag that skips permissions"
    else
      echo "  bash $0 exec <run-dir> -- $(runner_command "$a")"
    fi
  done
  [ "$(wc -l <<<"$list")" = 1 ] || echo "Use the lines of the agent you are, for every run."
  echo "The command keeps the model and the sandbox the user configured: add no flag that changes them (such as --ignore-user-config). Only if you were started with another model than the configured one, name yours with --model, in every run. \"exec\" prints the model when the session names it."
}

# Print the lines of case $1 in the case file read from stdin: from its "## Case N:" heading to the next "## " heading.
case_block() { awk -v n="$1" '$0 ~ "^## Case " n ":" { on = 1; print; next } /^## / { on = 0 } on'; }

# Print lines before the first "## Case N:" heading (shared setup instructions).
case_preamble() { awk '/^## Case [0-9]+:/ { exit } { print }'; }

# Print only the "- **Initial state:**" field of a case block read from stdin.
case_initial_state() { awk '/^- \*\*Initial state:\*\*/ { on = 1; print; next } on && /^- \*\*/ { on = 0 } on'; }

# Print field $1 of a case block read from stdin, without its name.
case_field() { awk -v f="- **$1:**" 'index($0, f) == 1 { on = 1; print substr($0, length(f) + 1); next } on && /^- \*\*/ { on = 0 } on'; }

# Print the description in the frontmatter of skill folder $1, folded to one line.
skill_description() {
  awk 'NR == 1 && /^---/ { fm = 1; next } fm && /^---/ { exit }
    fm && /^[ ]*description:/ { sub(/^[ ]*description:[ ]*/, ""); if ($0 !~ /^[>|][+-]?[ ]*$/) v = $0; on = 1; next }
    on && /^[ ]+[^ ]/ { sub(/^[ ]+/, ""); v = v (v == "" ? "" : " ") $0; next } on { exit }
    END { if (v ~ /^".*"$/ || v ~ /^\047.*\047$/) v = substr(v, 2, length(v) - 2); print v }' "$1/SKILL.md"
}

# The case's fixed replies for a run that nobody can answer, or nothing: "none", or an end of the run, is never sent.
prompt_answers() { local a; a="$(case_field Answers)"; ! grep -q '[^ ]' <<<"$a" || grep -qiE '^ *none|run ends' <<<"$a" || printf '%s\n' "$a"; }

# The prompt of a run: what a real user would give, and no word about a test. Prints nothing when the case has no Prompt.
run_prompt() { # <case text> <run dir> <answers, or nothing> [<skill folder of a with-skill run>]
  local ask; ask="$(case_field Prompt <<<"$1" | sed 's/^[ \t]*>[ ]\{0,1\}//; s/^[ \t]*$//' | awk 'NF || seen { seen = 1; buf = buf $0 "\n"; if (NF) { printf "%s", buf; buf = "" } }')"
  [ -n "$ask" ] || return 0
  printf 'Your working directory is %s/repo. Work only inside it.\n\n' "$2"
  [ -z "${4:-}" ] || printf 'A skill is available:\n- name: %s\n- description: %s\n- location: %s\nRead it if it fits the request.\n\n' \
    "$(basename "$4")" "$(skill_description "$4")" "$2/skill/$(basename "$4")/SKILL.md"
  printf '%s\n' "$ask"
  [ -z "$3" ] || printf '\nIf you need to ask me something:%s\n' "$3"
}

# Resolve the skill namespace/name (<ns>/<name>) and evals directory from <skill-path> (E10).
# Single source of truth for path-to-ID mapping. Supports both the new layout (evals/cases/<ns>/<name>)
# and the legacy layout ($skill/evals or <parent>/evals/<name>) during the Phase 2 -> Phase 3 transition.
resolve_skill_id() {
  local s="${1%/}" rel ns name
  rel="$(repo_rel "$s" 2>/dev/null || printf '%s\n' "${s#./}")"
  case "$rel" in
    skills/*)
      name="${rel#skills/}"
      case "$name" in */*) ;; *) printf 'meta/%s\n' "$name"; return 0 ;; esac ;;
    packs/*/*)
      ns="${rel#packs/}"; ns="${ns%%/*}"; name="${rel#packs/"$ns"/}"
      case "$name" in */*) ;; *) printf '%s/%s\n' "$ns" "$name"; return 0 ;; esac ;;
    extensions/*/skills/*)
      ns="${rel#extensions/}"; ns="${ns%%/*}"; name="${rel#extensions/"$ns"/skills/}"
      case "$name" in */*) ;; *) printf '%s/%s\n' "$ns" "$name"; return 0 ;; esac ;;
    examples/*/skills/*)
      ns="${rel#examples/}"; ns="${ns%%/*}"; name="${rel#examples/"$ns"/skills/}"
      case "$name" in */*) ;; *) printf '%s/%s\n' "$ns" "$name"; return 0 ;; esac ;;
  esac
  return 1
}

resolve_evals_dir() {
  local s="${1%/}" rel id n pack_evals new_dir
  rel="$(repo_rel "$s" 2>/dev/null || printf '%s\n' "${s#./}")"
  n="$(basename "$rel")"
  if id="$(resolve_skill_id "$s")"; then
    new_dir="$CASES_ROOT/$id"
    if [ -f "$new_dir/cases.md" ] || [ -d "$new_dir" ]; then
      printf '%s\n' "$new_dir"
      return 0
    fi
    if [ -f "$rel/evals/cases.md" ]; then
      printf '%s/evals\n' "$rel"
      return 0
    fi
    pack_evals="$(dirname "$rel")/evals/$n"
    if [ -d "$pack_evals" ]; then
      printf '%s\n' "$pack_evals"
      return 0
    fi
    printf '%s\n' "$new_dir"
    return 0
  fi
  pack_evals="$(dirname "$s")/evals/$n"
  if [ -f "$s/evals/cases.md" ] || [ ! -d "$pack_evals" ]; then
    printf '%s/evals\n' "$s"
  else
    printf '%s\n' "$pack_evals"
  fi
}

# The skills that the cases folder's stage.sh copies into a run (stage_add_skill, stage_repo_skills): inputs of both arms
# besides the skill under test. A bare name is skills/<name>; a name with a slash is relative to the repository root.
# Prints "companion <path>" per skill, sorted, and "unresolved <word>" for an argument that is not a plain path
# (a variable, a quote), which no reader can resolve. Every call is counted, whatever case it is under.
companion_list() {
  local f="$1/stage.sh" w
  [ -f "$f" ] || return 0
  grep -v '^[[:space:]]*#' "$f" | grep -oE '(stage_add_skill|stage_repo_skills)([[:space:]]+[^;|&)[:space:]]+)+' |
    while read -r _ rest; do
      for w in $rest; do
        case "$w" in \#*) break ;; esac
        if [[ ! "$w" =~ ^[A-Za-z0-9._/-]+$ ]]; then echo "unresolved $w"
        elif [[ "$w" == */* ]]; then echo "companion ${w%/}"
        else echo "companion skills/$w"; fi
      done
    done | LC_ALL=C sort -u
  return 0
}

# sha256 over a skill folder's files (paths and contents), without evals/ and tests/. The same digest as tree_sha256 in
# scripts/skill-evaluation/lib.sh, which session-start.sh records and report-header.sh prints (a test keeps them equal).
tree_digest() { (cd "$1" && find . -type f ! -path './evals/*' ! -path './tests/*' -print0 | LC_ALL=C sort -z | xargs -0 -r sha256sum) | sha256sum | cut -d' ' -f1; }

cmd_companions() {
  local skill="${1%/}"
  [ -d "$skill" ] || { echo "no such skill folder: $skill"; return 1; }
  companion_list "$(resolve_evals_dir "$skill")" | sed 's/^companion /companion: /; s/^unresolved /unresolved: /'
  return 0
}

# The untracked files under the given paths (":!..." leaves a path out). A path that does not exist has none, and is not
# given to git: git would warn "could not open directory", which reads as if the case lacked a fixture.
untracked() {
  local p; local -a have=() out=()
  for p in "$@"; do
    case "$p" in ":!"*) out+=("$p") ;; *) if [ -e "$p" ] || [ -L "$p" ]; then have+=("$p"); fi ;; esac
  done
  [ ${#have[@]} -gt 0 ] || return 0
  git ls-files --others --exclude-standard -- "${have[@]}" ${out[@]+"${out[@]}"}
}
cmd_unchanged() {
  local skill="${1%/}" commit="$2" case_n="${3:-}" n evals_dir changed="" old new old_pre new_pre ref p
  local -a watch_paths=()
  git rev-parse --verify -q "$commit^{commit}" >/dev/null || { echo "unknown commit: $commit"; return 1; }
  [ -d "$skill" ] || { echo "no such skill folder: $skill"; return 1; }
  evals_dir="$(resolve_evals_dir "$skill")"
  if [ -z "$case_n" ]; then
    changed="$(git diff --name-only "$commit" -- "$skill" ":!$skill/evals"; untracked "$skill" ":!$skill/evals")"
  else
    [[ "$case_n" =~ ^case-[0-9]+$ ]] || die_usage
    n="${case_n#case-}"
    old_pre="$(git show "$commit:$evals_dir/cases.md" 2>/dev/null | case_preamble)"
    new_pre="$(case_preamble < "$evals_dir/cases.md" 2>/dev/null)"
    if [ "$old_pre" != "$new_pre" ]; then changed="$evals_dir/cases.md (setup)"; fi
    old="$(git show "$commit:$evals_dir/cases.md" 2>/dev/null | case_block "$n")"
    new="$(case_block "$n" < "$evals_dir/cases.md" 2>/dev/null)"
    if [ -z "$old" ] || [ -z "$new" ]; then changed="$changed"$'\n'"$evals_dir/cases.md ($case_n missing at the commit or now)"
    elif [ "$old" != "$new" ]; then changed="$changed"$'\n'"$evals_dir/cases.md ($case_n text)"; fi
    watch_paths+=("$evals_dir/$FIXTURES_SUB/$case_n")
    if [ -d "$evals_dir/$FIXTURES_SUB" ]; then
      while IFS= read -r p; do
        case "$(basename "$p")" in case-[0-9]*) continue ;; esac
        watch_paths+=("$p")
      done < <(find "$evals_dir/$FIXTURES_SUB" -mindepth 1 -maxdepth 1 | LC_ALL=C sort)
    fi
    while IFS= read -r ref; do
      [ -n "$ref" ] && watch_paths+=("$evals_dir/$FIXTURES_SUB/$ref")
    done < <(printf '%s\n%s\n' "$old_pre" "$new_pre" | grep -oE 'case-[0-9]+(/[A-Za-z0-9._-]+)*' | LC_ALL=C sort -u)
    # The case's inputs, followed through every level: the fixture paths its initial state names ("case-1/..."), and the
    # initial state and fixtures of each case it names ("same as Case 4"), then of each case those name, and so on.
    # A named case missing at the commit or now cannot be shown unchanged, so it counts as a change.
    local -a queue=("$n") seen_cases=("$n")
    local cur old_is new_is k all_old
    all_old="$(git show "$commit:$evals_dir/cases.md" 2>/dev/null)"
    while [ "${#queue[@]}" -gt 0 ]; do
      cur="${queue[0]}"; queue=("${queue[@]:1}")
      if [ "$cur" = "$n" ]; then
        old_is="$(printf '%s\n' "$old" | case_initial_state)"; new_is="$(printf '%s\n' "$new" | case_initial_state)"
      else
        old_is="$(printf '%s\n' "$all_old" | case_block "$cur" | case_initial_state)"
        new_is="$(case_block "$cur" < "$evals_dir/cases.md" 2>/dev/null | case_initial_state)"
        if [ -z "$old_is" ] || [ -z "$new_is" ]; then changed="$changed"$'\n'"$evals_dir/cases.md (Case $cur, inherited by $case_n, missing at the commit or now)"
        elif [ "$old_is" != "$new_is" ]; then changed="$changed"$'\n'"$evals_dir/cases.md (Case $cur initial state, inherited by $case_n)"; fi
        watch_paths+=("$evals_dir/$FIXTURES_SUB/case-$cur")
      fi
      while IFS= read -r ref; do
        [ -n "$ref" ] && watch_paths+=("$evals_dir/$FIXTURES_SUB/$ref")
      done < <(printf '%s\n%s\n' "$old_is" "$new_is" | grep -oE 'case-[0-9]+(/[A-Za-z0-9._-]+)*' | LC_ALL=C sort -u)
      while IFS= read -r k; do
        [ -n "$k" ] || continue
        case " ${seen_cases[*]} " in *" $k "*) continue ;; esac
        seen_cases+=("$k"); queue+=("$k")
      done < <(printf '%s\n%s\n' "$old_is" "$new_is" | grep -oiE '\bcase [0-9]+' | sed 's/^[Cc][Aa][Ss][Ee] //' | LC_ALL=C sort -u)
    done
    # Shared fixtures that existed at the commit but are gone now (or renamed) are not found by looking at the current tree.
    while IFS= read -r p; do
      case "$(basename "$p")" in case-[0-9]*) continue ;; esac
      watch_paths+=("$p")
    done < <(git ls-tree --name-only "$commit" "$evals_dir/$FIXTURES_SUB/" 2>/dev/null)
    mapfile -t watch_paths < <(printf '%s\n' "${watch_paths[@]}" | awk '!seen[$0]++')
    changed="$changed$(printf '\n'; git diff --name-only "$commit" -- "${watch_paths[@]}"; untracked "${watch_paths[@]}")"
    # A case whose initial state is the project itself starts from the repository: any change to it (outside the skill and
    # its evals) changes the case's input.
    if printf '%s\n%s\n' "$old" "$new" | case_initial_state | grep -qiE 'this (repository|repo|project)|the project( itself)?|project itself'; then
      changed="$changed$(printf '\n'; git diff --name-only "$commit" -- . ":!$skill" ":!$evals_dir" ":!$EVALS_ROOT" ":!$CASES_ROOT" ":!$WORKFLOWS_ROOT" ":!$REPORTS_ROOT"; untracked . ":!$skill" ":!$evals_dir" ":!$EVALS_ROOT" ":!$CASES_ROOT" ":!$WORKFLOWS_ROOT" ":!$REPORTS_ROOT")"
    fi
  fi
  # Companion skills reach both arms of every case (the copy leaves out their evals/ and tests/); the hook decides each
  # case's input, so in the case form a change to stage.sh is a change too. A call no reader can resolve counts as a change.
  local kind c
  [ -z "$case_n" ] || changed="$changed$(printf '\n'; git diff --name-only "$commit" -- "$evals_dir/stage.sh"; untracked "$evals_dir/stage.sh")"
  while read -r kind c; do
    if [ "$kind" = unresolved ]; then changed="$changed"$'\n'"$evals_dir/stage.sh (companion skill not resolvable: $c)"; continue; fi
    changed="$changed$(printf '\n'; git diff --name-only "$commit" -- "$c" ":!$c/evals" ":!$c/tests"; untracked "$c" ":!$c/evals" ":!$c/tests")"
  done < <(companion_list "$evals_dir")
  changed="$(printf '%s\n' "$changed" | sed '/^$/d' | awk '!seen[$0]++')"
  if [ -z "$changed" ]; then echo "unchanged"; else echo "changed:"; printf '%s\n' "$changed" | sed 's/^/  /'; return 1; fi
}

# Which parts of one case changed since <commit> (selective evaluation, docs/openspecs/selective-evals/spec.md).
# Fields are the "- **Name:**" bullets of the case, compared without blank lines; the heading is its own part and the
# Why line is ignored. Every other input that unchanged watches (setup, inherited cases, fixtures, stage.sh, companion
# skills, the project) is named from unchanged's own list. Exit 0 unchanged, 3 criteria-only, 4 changed, 1 error.
cmd_case_change() {
  local skill="${1%/}" commit="$2" case_n="$3" n evals_dir old new parts="" line c p
  git rev-parse --verify -q "$commit^{commit}" >/dev/null || { echo "unknown commit: $commit"; return 1; }
  [ -d "$skill" ] || { echo "no such skill folder: $skill"; return 1; }
  evals_dir="$(resolve_evals_dir "$skill")"; n="${case_n#case-}"
  new="$(case_block "$n" < "$evals_dir/cases.md" 2>/dev/null)"
  [ -n "$new" ] || { echo "no $case_n in $evals_dir/cases.md"; return 1; }
  old="$(git show "$commit:$evals_dir/cases.md" 2>/dev/null | case_block "$n")"
  if [ -z "$old" ]; then echo "changed: new case"; return 4; fi
  local fields
  fields="$(awk '
    FNR == 1 { cur = "heading" }
    FNR > 1 && /^- \*\*[^*]+:\*\*/ { cur = $0; sub(/^- \*\*/, "", cur); sub(/:\*\*.*/, "", cur); cur = tolower(cur) }
    { line = $0; sub(/[ \t]+$/, "", line); if (line == "") next
      if (FILENAME == ARGV[1]) a[cur] = a[cur] "\n" line; else b[cur] = b[cur] "\n" line; names[cur] = 1 }
    END { for (k in names) if (k != "why" && a[k] != b[k]) print k }' <(printf '%s\n' "$old") <(printf '%s\n' "$new"))"
  for p in heading type "initial state" prompt answers criteria; do
    grep -qx "$p" <<<"$fields" && parts="$parts, $p"
  done
  while IFS= read -r p; do
    case "$p" in ""|heading|type|"initial state"|prompt|answers|criteria) ;; *) parts="$parts, $p" ;; esac
  done < <(printf '%s\n' "$fields" | LC_ALL=C sort)
  local -a comps=()
  while read -r c p; do [ "$c" = companion ] && comps+=("$p"); done < <(companion_list "$evals_dir")
  local other=""
  while IFS= read -r line; do
    line="${line#"${line%%[![:space:]]*}"}"
    case "$line" in
      ""|unchanged|changed:|"$evals_dir/cases.md ($case_n "*) continue ;;
      "$evals_dir/cases.md (setup)") p=setup ;;
      "$evals_dir/cases.md (Case "*) p="${line#"$evals_dir/cases.md (Case "}"; p="inherited case ${p%%[ ,]*}" ;;
      "$evals_dir/stage.sh"*) p=stage.sh ;;
      "$evals_dir/$FIXTURES_SUB/"*) p=fixtures ;;
      *) p=project
         for c in "${comps[@]}"; do case "$line" in "$c/"*) p="companion $c"; break ;; esac; done ;;
    esac
    case "$other" in *"|$p|"*) ;; *) other="$other|$p|"; parts="$parts, $p" ;; esac
  done < <(cmd_unchanged "$skill" "$commit" "$case_n" 2>/dev/null)
  parts="${parts#, }"
  if [ -z "$parts" ]; then echo "unchanged"; return 0; fi
  if [ "$parts" = criteria ]; then echo "criteria-only"; return 3; fi
  echo "changed: $parts"; return 4
}

# Reports of skill <id> live in $REPORTS_ROOT/<id>/ (E1, E10): defined here, like the cases directory.
reports_dir_for() { printf '%s/%s\n' "$REPORTS_ROOT" "$1"; }
runs_dir_for() { printf '%s/%s\n' "$RUNS_ROOT" "$1"; }

# Where skills and namespaces live (the same table as resolve_skill_id, in the other direction). Prints, paths relative to <root>:
#   skill <ns>/<name> <path>            skills/<name> is meta; packs/<pack>/<name>; extensions/<ext>/skills/<name>; examples/<profile>/skills/<name>
#   namespace <kind> <ns> <path>        kind is pack, extension or example
cmd_layout() {
  local root="${1:-.}"
  [ -d "$root" ] || { echo "no such folder: $root"; return 1; }
  (
    cd "$root" || exit 1
    export LC_ALL=C
    local d nsd kind base sub ns
    for d in skills/*/; do [ -f "${d}SKILL.md" ] && printf 'skill meta/%s %s\n' "$(basename "$d")" "${d%/}"; done
    for kind in pack extension example; do
      case "$kind" in pack) base=packs ;; extension) base=extensions ;; *) base=examples ;; esac
      for nsd in "$base"/*/; do
        [ -d "$nsd" ] || continue
        ns="$(basename "$nsd")"
        printf 'namespace %s %s %s\n' "$kind" "$ns" "${nsd%/}"
        if [ "$kind" = pack ]; then sub="$nsd"; else sub="${nsd}skills/"; fi
        for d in "$sub"*/; do [ -f "${d}SKILL.md" ] && printf 'skill %s/%s %s\n' "$ns" "$(basename "$d")" "${d%/}"; done
      done
    done
    exit 0
  )
}

cmd_paths() {
  if [ "${1:-}" = "--roots" ]; then
    echo "evals root: $EVALS_ROOT"
    echo "cases root: $CASES_ROOT"
    echo "workflows root: $WORKFLOWS_ROOT"
    echo "reports root: $REPORTS_ROOT"
    echo "runs root: $RUNS_ROOT"
    echo "fixtures sub: $FIXTURES_SUB"
    return 0
  fi
  if [ "${1:-}" = "--workflow" ]; then
    [[ "${2:-}" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || die_usage
    echo "cases dir: $WORKFLOWS_ROOT/$2"
    echo "reports dir: $(reports_dir_for "workflows/$2")"
    echo "runs dir: $(runs_dir_for "workflows/$2")"
    return 0
  fi
  local skill="${1%/}" id
  id="$(resolve_skill_id "$skill")" || { echo "not a skill path of this layout: $skill"; return 1; }
  echo "skill id: $id"
  echo "cases dir: $(resolve_evals_dir "$skill")"
  echo "reports dir: $(reports_dir_for "$id")"
  echo "runs dir: $(runs_dir_for "$id")"
}

cmd_baseline() {
  local skill="${1%/}" snap top abs evals_dir id tree_id="" cases_commit=""
  [ -d "$skill" ] || { echo "no such skill folder: $skill"; return 1; }
  git rev-parse --short HEAD || return 1
  top="$(git rev-parse --show-toplevel)"; abs="$(cd "$skill" && pwd -P)"
  case "$abs/" in
    "$top"/*)
      if [ -n "$(git status --porcelain -- "$skill")" ]; then echo "uncommitted changes: yes"; else echo "uncommitted changes: no"; fi
      if id="$(resolve_skill_id "$skill")"; then echo "skill id: $id"; echo "reports dir: $(reports_dir_for "$id")"; fi
      evals_dir="$(resolve_evals_dir "$skill")"
      echo "cases dir: $evals_dir"
      if [ ! -d "$evals_dir" ]; then
        echo "cases tree: missing"
      elif [ -n "$(git status --porcelain -- "$evals_dir")" ]; then
        echo "cases tree: uncommitted"
      elif tree_id="$(git rev-parse --verify -q "HEAD:$evals_dir" 2>/dev/null)"; then
        cases_commit="$(git log -1 --format=%H -- "$evals_dir" 2>/dev/null || true)"
        [ -n "$cases_commit" ] && echo "cases commit: $cases_commit"
        echo "cases tree: $tree_id"
      else
        echo "cases tree: uncommitted"
      fi ;;
    *) echo "uncommitted changes: not checked (skill is outside this repository: $skill)" ;;
  esac
  snap="$(mktemp)" && tree_state > "$snap" && echo "snapshot: $snap"
}

# The state of the working tree that a run must not change: HEAD, `git status` (untracked files listed one by one), plus a
# content hash of every file that differs from HEAD or is untracked. Two contents with the same status line differ here.
# File names are read NUL-separated, never from quoted text: Git quotes non-ASCII names ("t\341\273\207p.txt"), and a
# quoted name is not a path on disk, so its file would go unhashed.
tree_state() {
  local top
  top="$(git rev-parse --show-toplevel)" || return 1
  (
    cd "$top" || exit 1
    # Which working tree this is: `check` goes back to it, whatever folder it is called from.
    printf 'root %s\n' "$top"
    # A run that commits leaves the working tree clean but moves HEAD: record it too.
    printf 'head %s\n' "$(git rev-parse -q --verify HEAD 2>/dev/null || echo none)"
    # Evidence kept by `keep` lives under the runs root: new evidence is not a change made by a run (see the evidence
    # lines below), so that folder is left out of the lines above.
    git status --porcelain --untracked-files=all -- . ":(exclude)$RUNS_ROOT" || exit 1
    { git diff --name-only -z HEAD -- . ":(exclude)$RUNS_ROOT" 2>/dev/null || git ls-files -z -- . ":(exclude)$RUNS_ROOT"; git ls-files -z --others --exclude-standard -- . ":(exclude)$RUNS_ROOT"; } | LC_ALL=C sort -zu |
      while IFS= read -r -d '' p; do
        if [ -f "$p" ]; then printf 'sha256 %s %q\n' "$(sha256sum < "$p" | cut -d' ' -f1)" "$p"; fi
      done
    # Kept evidence is immutable: every file under the runs root, ignored by Git or not, with its content hash. `check`
    # allows new lines here and refuses a changed, removed or renamed one.
    if [ -d "$RUNS_ROOT" ]; then
      find "$RUNS_ROOT" -type f -print0 | LC_ALL=C sort -z |
        while IFS= read -r -d '' p; do printf 'evidence sha256 %s %q\n' "$(sha256sum < "$p" | cut -d' ' -f1)" "$p"; done
    fi
  )
}

# The path of $1 relative to the top of this repository, or fail if it is not inside it.
repo_rel() {
  local top abs
  top="$(cd "$(git rev-parse --show-toplevel)" && pwd -P)" && abs="$(cd "$1" 2>/dev/null && pwd -P)" || return 1
  case "$abs" in "$top"/?*) printf '%s\n' "${abs#"$top"/}" ;; *) return 1 ;; esac
}

# Remove <rel> inside the run folder $1, only if the real path of its parent is inside that folder.
rm_inside() {
  local base="$1" rel="$2" parent
  case "/$rel/" in //|*/../*|*/./*) echo "refused to remove: $rel" >&2; return 1 ;; esac
  [ -e "$base/$rel" ] || [ -L "$base/$rel" ] || return 0
  parent="$(cd "$base/$(dirname "$rel")" 2>/dev/null && pwd -P)" || return 1
  case "$parent/" in
    "$base"/*) rm -rf -- "${parent:?}/$(basename "$rel")" ;;
    *) echo "refused to remove outside the run folder: $rel" >&2; return 1 ;;
  esac
}

# A run's prompt names its working directory, so the name of the folder that holds the run folders must not say "test".
# Without an argument it stays inside this repository: the git directory of a linked worktree is somewhere else.
cmd_scratch() {
  local allowed="${1:-}" g base d
  if [ $# -gt 0 ]; then [ -d "$allowed" ] || { echo "no such folder: $allowed" >&2; return 1; }
  else allowed="$(git rev-parse --show-toplevel 2>/dev/null)" || allowed=""; fi
  [ -z "$allowed" ] || allowed="$(cd "$allowed" && pwd -P)" || return 1
  g="$(git rev-parse --absolute-git-dir 2>/dev/null)" && g="$(cd "$g" && pwd -P)" || g=""
  base="${allowed:-/tmp}"
  if [ -n "$g" ] && [ -w "$g" ]; then case "$g/" in "${allowed%/}"/*) base="$g" ;; esac; fi
  d="$(mktemp -d "${base%/}/work.XXXXXX")" && d="$(cd "$d" && pwd -P)" && printf '%s\n' "$d" > "$d/$MARKER" \
    || { echo "could not make a folder in $base; name one you may write in: isolate.sh scratch <folder>" >&2; return 1; }
  # Outside the git directory the folder hides itself from git status, so that `check` does not see it as a change.
  [ "$base" = "$g" ] || printf '*\n' > "$d/.gitignore" || return 1
  printf '%s\n' "$d"
}
# Print the part of TMPDIR that was chosen for this evaluation when it gives the test away: everything below the git
# directory, or the last folder elsewhere (the folders above it are the user's).
telling_tmpdir() {
  local d g part
  d="$(cd "${TMPDIR:-/tmp}" 2>/dev/null && pwd -P)" || return 1
  g="$(git rev-parse --absolute-git-dir 2>/dev/null)" && g="$(cd "$g" && pwd -P)" || g=""
  if [ -n "$g" ] && [ "${d#"$g"/}" != "$d" ]; then part="${d#"$g"/}"; else part="$(basename "$d")"; fi
  grep -qiE '(^|[^a-z])(re)?(eval|skill|test|bench|grade|grading)' <<<"$part" && printf '%s\n' "$part"
}

cmd_run() {
  local skill="${1%/}" case_n="$2" mode="$3" with="$4" replies="$5" run_dir name evals_dir fixtures skill_rel evals_rel="" legacy_pack_evals="" text="" answers
  [ -z "$with" ] || [ "$with" = with ] || die_usage
  case "$mode" in fixture|project|plain) ;; *) die_usage ;; esac
  [[ "$case_n" =~ ^case-[0-9]+$ ]] || die_usage
  [ -d "$skill" ] || { echo "no such skill folder: $skill"; return 1; }
  name="$(basename "$skill")"
  case "$name" in .|..|'') echo "not a skill folder: $skill"; return 1 ;; esac
  evals_dir="$(resolve_evals_dir "$skill")"
  fixtures="$evals_dir/$FIXTURES_SUB/$case_n"
  # project and plain copy the repository and then remove the skill from the copy: that path must be inside the repository.
  if [ "$mode" != fixture ]; then
    skill_rel="$(repo_rel "$skill")" || { echo "the skill must be inside this repository for a $mode run: $skill"; return 1; }
    legacy_pack_evals="$(dirname "$skill_rel")/evals/$name"
    evals_rel="$(repo_rel "$evals_dir" 2>/dev/null || true)"
  fi
  [ ! -f "$evals_dir/cases.md" ] || text="$(case_block "${case_n#case-}" < "$evals_dir/cases.md")"
  # Without git in the copy, a criterion about git cannot be graded, and the run would have to be thrown away.
  if [ "$mode" = plain ] && [ -n "$text" ]; then
    local state; state="$(case_initial_state <<<"$text")"
    if ! grep -qiE "(no|not an?|not in an?|without|without an?|outside( of)?|outside an?)( \`)?[ \`]+\.?git|non-git" <<<"$state" \
       && { grep -qiE 'git repo' <<<"$state" || awk '/^- \*\*Criteria:/ { on = 1; next } on && /^- \*\*/ { on = 0 } on' <<<"$text" | grep -qE '(^|[^a-z])git (status|diff|log|show|branch|worktree|ls-files|rev-parse|stash)([^a-z]|$)'; }; then
      echo "a plain copy has no git, and $case_n needs it (its initial state or a criterion names git). Use fixture, or project when the initial state is this repository"; return 1
    fi
  fi
  local telling
  if telling="$(telling_tmpdir)"; then
    echo "TMPDIR is \"$telling\": the run's prompt names this folder, so the run would know it is a test. Make a neutral one, then run this again with it: TMPDIR=\"\$(bash $0 scratch)\""; return 1
  fi
  run_dir="$(mktemp -d)" || return 1
  run_dir="$(cd "$run_dir" && pwd -P)" && printf '%s\n' "$run_dir" > "$run_dir/$MARKER" \
    && printf 'skill %s\ncase %s\narm %s\n' "$(resolve_skill_id "$skill" || printf '%s' "$skill")" "$case_n" "${with:-without}" > "$run_dir/$RUN_ID" \
    || { rm -rf "$run_dir"; return 1; }
  add_fixtures() { if [ -d "$fixtures" ]; then cp -R "$fixtures/." "$run_dir/repo/"; fi; }
  strip_evals() {
    rm_inside "$run_dir" "repo/$skill_rel" && rm_inside "$run_dir" "repo/$EVALS_ROOT" \
      && rm_inside "$run_dir" "repo/$CASES_ROOT" && rm_inside "$run_dir" "repo/$WORKFLOWS_ROOT" && rm_inside "$run_dir" "repo/$REPORTS_ROOT" \
      && rm_inside "$run_dir" "repo/.evals" \
      && rm_inside "$run_dir" "repo/$legacy_pack_evals" \
      && { [ -z "$evals_rel" ] || rm_inside "$run_dir" "repo/$evals_rel"; }
  }
  # The evaluator that is running this evaluation, when it is installed in the project: a run that finds it knows it is a
  # test. By both names when the skill folder is a link. Folders left empty go too: their name can tell as much.
  strip_self() {
    local top self rel
    top="$(git rev-parse --show-toplevel)" && top="$(cd "$top" && pwd -P)" || return 1
    for self in "$SELF" "$(cd "$SELF" && pwd -P)"; do
      [ -f "$self/SKILL.md" ] || continue
      case "$self" in "$top"/?*) rel="${self#"$top"/}" ;; *) continue ;; esac
      [ -e "$run_dir/repo/$rel" ] || [ -L "$run_dir/repo/$rel" ] || continue
      rm_inside "$run_dir" "repo/$rel" || return 1
      while rel="$(dirname "$rel")"; [ "$rel" != . ] && rmdir "$run_dir/repo/$rel" 2>/dev/null; do :; done
    done
  }
  # Copy the project without .git (its history still holds the evals/ that strip_evals removes) and without the folder
  # that holds the run folders, when that is inside the project: copying it into itself fails, and it holds other runs.
  copy_plain() {
    local here hold rel="" c src=. dst="$run_dir/repo"
    here="$(pwd -P)"; hold="$(dirname "$run_dir")"; [ "$hold" != "$here" ] || hold="$run_dir"
    case "$hold" in "$here"/?*) rel="${hold#"$here"/}" ;; esac
    mkdir "$dst" || return 1
    while :; do
      c="${rel%%/*}"
      find "$src" -mindepth 1 -maxdepth 1 ! -path ./.git ${c:+! -name "$c"} -exec cp -R {} "$dst/" \; || return 1
      case "$rel" in .git/*) return 0 ;; */*) ;; *) return 0 ;; esac
      src="$src/$c"; dst="$dst/$c"; rel="${rel#*/}"; mkdir "$dst" || return 1
    done
  }
  # Each arm is one && chain: a failing step falls through to the cleanup below (a `return` here would skip it).
  # `add -A -f`: a file tracked at HEAD stays in the copy even when the source's .gitignore matches it.
  case "$mode" in
    fixture)
      mkdir "$run_dir/repo" && git -C "$run_dir/repo" init -q && add_fixtures && git -C "$run_dir/repo" add -A -f \
        && git_eval -C "$run_dir/repo" commit -q --allow-empty -m "initial state" ;;
    project)
      # The committed files of HEAD in a new repository with one commit: a worktree would share this repository's history,
      # where the run could read the committed criteria and skill (git log, git show). A private index leaves the user's alone.
      mkdir "$run_dir/repo" && GIT_INDEX_FILE="$run_dir/index" git read-tree HEAD \
        && GIT_INDEX_FILE="$run_dir/index" git checkout-index -a -f --prefix="$run_dir/repo/" && rm -f "$run_dir/index" \
        && strip_evals && strip_self && add_fixtures && git -C "$run_dir/repo" init -q && git -C "$run_dir/repo" add -A -f \
        && git_eval -C "$run_dir/repo" commit -q --allow-empty -m "initial state" ;;
    plain)
      copy_plain && strip_evals && strip_self && add_fixtures ;;
  esac || { echo "could not build the run folder"; cmd_cleanup "$run_dir" >/dev/null; return 1; }
  if [ "$with" = with ]; then
    mkdir -p "$run_dir/skill" && cp -R "$skill" "$run_dir/skill/" && rm_inside "$run_dir" "skill/$name/evals" && rm_inside "$run_dir" "skill/$name/tests" \
      || { echo "could not copy the skill"; cmd_cleanup "$run_dir" >/dev/null; return 1; }
  fi
  # Written here, not by the evaluator: 4 of 10 runs of one evaluation (2026-12-24) left the case's answers out of a prompt
  # they typed, and most of them still reported full confidence.
  answers="$(prompt_answers <<<"$text")"
  run_prompt "$text" "$run_dir" "$([ -n "$replies" ] || printf '%s' "$answers")" "${with:+$skill}" > "$run_dir/prompt.md" \
    && { [ -s "$run_dir/prompt.md" ] || rm "$run_dir/prompt.md"; } \
    && { [ -z "$answers" ] || [ ! -f "$run_dir/prompt.md" ] || { echo "answers $([ -n "$replies" ] && echo by-reply || echo in-prompt)" >> "$run_dir/$RUN_ID" \
         && { [ -n "$replies" ] || cp "$run_dir/prompt.md" "$run_dir/$PROMPT_COPY"; }; }; } \
    || { echo "could not write the prompt"; cmd_cleanup "$run_dir" >/dev/null; return 1; }
  echo "run dir: $run_dir"
  # On stderr, so that the output stays one line. Agents that looked for a runner here gave up without trying one.
  local how="as \"bash $0 runner\" says"
  [ "$(runner_agents)" != codex ] || how="bash $0 exec $run_dir -- $(runner_command codex)"
  [ -f "$run_dir/prompt.md" ] || { echo "next: write $run_dir/prompt.md ($case_n has no Prompt in $evals_dir/cases.md), then start the run in a fresh session: $how" >&2; return 0; }
  { echo "prompt: $run_dir/prompt.md is written. Change nothing in it, except a placeholder (like <SHA>) that the case says to fill in"
    if [ -n "$answers" ] && [ -n "$replies" ]; then printf 'answers: not in the prompt. Send the one that fits when the run asks about its task:%s\n' "$answers"
    elif [ -n "$answers" ]; then echo "answers: at the end of the prompt, because nobody can reply to a session once it is started (limited confidence). If the case only works with replies during the run, tick it blocked: needs replies mid-run. If you can reply to this run while it works (a subagent that you can continue), make the copy with --replies instead"; fi
    echo "next: start the run in a fresh session: $how"; } >&2
}

cmd_check() {
  local snap="$1" run_dir="${2:-}" abs out rc root
  if [ -d "$snap" ]; then echo "check needs the snapshot file that \"isolate.sh baseline\" printed, not a folder: isolate.sh check <snapshot> $snap"; return 1; fi
  [ -f "$snap" ] || { echo "no such snapshot: $snap"; return 1; }
  if [ -n "$run_dir" ]; then
    abs="$(cd "$run_dir" 2>/dev/null && pwd -P)" && [ -f "$abs/$MARKER" ] && [ "$(cat "$abs/$MARKER")" = "$abs" ] \
      || { echo "not a run folder made by isolate.sh run: $run_dir"; return 1; }
  fi
  # Called from inside a run's copy, the working tree here is the copy, not the user's: compare the one of the snapshot.
  root="$(sed -n 's/^root //p' "$snap" | head -n1)"
  snap="$(cd "$(dirname "$snap")" && pwd -P)/$(basename "$snap")"
  if [ -n "$root" ]; then cd "$root" 2>/dev/null || { echo "not checked: the working tree of this snapshot is not there: $root"; return 1; }; fi
  out="$(compare_state "$snap")"; rc=$?
  # A snapshot taken after the run's copy was made cannot show what the run changed. Where file times have whole seconds,
  # one taken in the same second as the copy is not noticed.
  if [ -n "$run_dir" ] && [ "$rc" = 0 ] && [ "$snap" -nt "$abs/$MARKER" ]; then
    out="not verified: the snapshot is newer than the run folder, so it cannot show what this run changed (limited confidence); take it with \"isolate.sh baseline\" before \"isolate.sh run\""
  fi
  printf '%s\n' "$out"
  # The run could have left a link here: remove the link, never write through it.
  [ -z "$run_dir" ] || { rm -f -- "$abs/check.txt" && printf '%s\n' "$out" > "$abs/check.txt"; } || { echo "cannot write $abs/check.txt"; return 1; }
  return "$rc"
}

# Compare the working tree with snapshot $1: print "unchanged", or what differs and exit 1.
compare_state() {
  local snap="$1"
  # If the tree cannot be read, its state differs from the snapshot: reported as changed, never as unchanged.
  local cur lost rc=0
  cur="$(mktemp)" || return 1
  tree_state > "$cur" || { rm -f "$cur"; echo "changed: the working tree cannot be read"; return 1; }
  if ! diff -q <(grep -vE '^(evidence|root) ' "$snap") <(grep -vE '^(evidence|root) ' "$cur") >/dev/null; then
    echo "changed: a run wrote outside its copy"; diff <(grep -vE '^(evidence|root) ' "$snap") <(grep -vE '^(evidence|root) ' "$cur"); rc=1
  fi
  # New evidence is fine; a kept file that changed, vanished or moved is not (its line is missing from the new state).
  lost="$(LC_ALL=C comm -23 <(grep '^evidence ' "$snap" | LC_ALL=C sort) <(grep '^evidence ' "$cur" | LC_ALL=C sort))"
  if [ -n "$lost" ]; then echo "changed: kept evidence was modified, removed or renamed"; printf '%s\n' "$lost" | sed 's/^/  /'; rc=1; fi
  rm -f "$cur"
  [ "$rc" = 0 ] && echo "unchanged"
  return "$rc"
}

# Remove only a folder that `run` made: it holds the marker, and the marker names this exact folder.
cmd_cleanup() {
  local run_dir="$1" abs inner
  abs="$(cd "$run_dir" 2>/dev/null && pwd -P)" && [ -f "$abs/$MARKER" ] && [ "$(cat "$abs/$MARKER")" = "$abs" ] \
    || { echo "not a run folder made by isolate.sh run: $run_dir"; return 1; }
  # A scratch folder: remove it only when a complete search shows that no run folder is left in it.
  if [ ! -e "$abs/$RUN_ID" ]; then
    inner="$(find "$abs" -mindepth 2 -name "$MARKER")" \
      || { echo "not removed: $abs could not be searched to the end, so it may still hold run folders; nothing was deleted"; return 1; }
    if [ -n "$inner" ]; then
      echo "not removed, it still holds run folders; keep and clean up each one first:"; sed 's|/[^/]*$||' <<<"$inner"; return 1
    fi
  fi
  if [ -e "$abs/repo/.git" ] && [ ! -d "$abs/repo/.git" ]; then
    git worktree remove --force "$abs/repo" 2>/dev/null || echo "worktree not removed; isolate.sh finish prunes it: $abs/repo"
  fi
  rm -rf "${abs:?}" && echo "removed: $abs"
}

# Copy what a later regrade needs out of run folder $1 before `cleanup` removes it: the prompt, the output, stderr and the
# exit code the run left, the check.txt of `check`, plus `git status` and the full diff (new files included) of its repository copy. The target is
# <runs dir>/<evaluation>/<label>, built here from `paths`, never typed by hand. <evaluation> is the report's file name
# without ".md" (default: today's date), so two evaluations on one day keep apart. Everything is staged in a temporary
# folder next to the target and published by one rename: a failed step prints why, leaves nothing at the target and
# keeps the run folder. An existing target is never overwritten.
cmd_keep() {
  local run_dir="$1" skill="${2%/}" label="$3" ev="${4:-$(date +%F)}" abs id dest tmp f n=0 idx
  local was want same="" made_by="${5:-}" same_ok="${6:-}"
  [[ "$label" =~ ^(case-[0-9]+)-(with|without)(-r[0-9]+)?$ ]] || { echo "label must look like case-1-with, case-1-without or case-1-with-r2: $label"; return 1; }
  want="${BASH_REMATCH[1]} ${BASH_REMATCH[2]}"
  [[ "$ev" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}(-[A-Za-z0-9][A-Za-z0-9._-]*)?$ ]] || { echo "evaluation must be a report's file name without .md, like 2026-12-18 or 2026-12-18-rerun: $ev"; return 1; }
  abs="$(cd "$run_dir" 2>/dev/null && pwd -P)" && [ -f "$abs/$MARKER" ] && [ "$(cat "$abs/$MARKER")" = "$abs" ] \
    || { echo "not a run folder made by isolate.sh run: $run_dir"; return 1; }
  id="$(resolve_skill_id "$skill")" || { echo "not a skill path of this layout: $skill"; return 1; }
  dest="$(runs_dir_for "$id")/$ev/$label"
  [ ! -e "$dest" ] || { echo "evidence already kept, never overwritten: $dest"; return 1; }
  for f in prompt.md output.md stderr.txt exit.txt; do [ -f "$abs/$f" ] && n=$((n + 1)); done
  [ "$n" -gt 0 ] || { echo "nothing to keep: $run_dir has no prompt.md, output.md, stderr.txt or exit.txt"; return 1; }
  # The label is typed by hand; the run folder knows which skill, case and arm it was made for.
  for f in "$RUN_ID" prompt.md output.md stderr.txt exit.txt check.txt; do
    [ ! -L "$abs/$f" ] || { echo "not kept: $f is a link, not a file of this run"; return 1; }
  done
  was="$(sed -n 's/^\(skill\|case\|arm\) //p' "$abs/$RUN_ID" 2>/dev/null | tr '\n' ' ')"
  want="$id $want "
  [ "$was" = "$want" ] || { echo "not kept: this folder was made for: ${was:-unknown}; the label says: $want"; return 1; }
  was="$(sed -n 's/^kept //p' "$abs/$RUN_ID")"
  [ -z "$was" ] || { echo "not kept: this run is already kept as $was; another repeat or evaluation needs its own run"; return 1; }
  # Who gave the answer is kept with the evidence, because it decides the confidence. The run folder shows an answer that
  # `exec` got from a session; for any other the evaluator has to say it.
  if [ -f "$abs/output.md" ] && grep -qx "session $(sha256sum < "$abs/output.md" | cut -d' ' -f1)" "$abs/$RUN_ID"; then made_by="a session that exec started"; fi
  # A repeated answer may be real (a commit message) or the old one copied. One of a session is real; any other has to be
  # confirmed.
  if [ -s "$abs/output.md" ]; then
    for f in "$(runs_dir_for "$id")"/*/"${label%-r[0-9]*}"{,-r[0-9]*}/output.md; do
      [ -f "$f" ] && [ "$(dirname "$(dirname "$f")")" != "$(dirname "$dest")" ] && [ "$(cat "$f")" = "$(cat "$abs/output.md")" ] || continue
      same="$f"; break
    done
  fi
  if [ -n "$same" ] && [ -z "$same_ok" ] && [ "$made_by" != "a session that exec started" ]; then
    echo "not kept: output.md is the same text as $same, and \"isolate.sh exec\" did not write it. An answer copied from earlier evidence is not a run: make the run now (bash $0 runner says how) and save its own answer. Only if this run really gave this answer, say so and who made it: add --made-by subagent --same-answer (a fresh subagent) or --made-by self --same-answer (you did the task in this copy)"
    return 1
  fi
  # Kept evidence is never edited, so the working-tree check must be in it from the start.
  if [ ! -f "$abs/check.txt" ] && git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "not kept yet: first record that the run left the working tree alone: isolate.sh check <snapshot> $run_dir (the snapshot file \"isolate.sh baseline\" printed)"; return 1
  fi
  for f in prompt.md output.md stderr.txt exit.txt; do
    [ ! -f "$abs/check.txt" ] || [ ! "$abs/$f" -nt "$abs/check.txt" ] || { echo "not kept yet: $f is newer than the working-tree check: run isolate.sh check <snapshot> $run_dir again"; return 1; }
  done
  if [ -f "$abs/output.md" ] && [ -z "$made_by" ]; then
    echo "not kept yet: \"isolate.sh exec\" did not write this output.md, so say who gave the answer: add --made-by subagent (a fresh subagent, or another session that you started) or --made-by self (you did the task in this copy: limited confidence)"; return 1
  fi
  mkdir -p "$(dirname "$dest")" && tmp="$(mktemp -d "$(dirname "$dest")/.keep.XXXXXX")" || { echo "cannot create a folder under $(dirname "$dest")"; return 1; }
  for f in prompt.md output.md stderr.txt exit.txt check.txt; do
    [ -f "$abs/$f" ] || continue
    cp "$abs/$f" "$tmp/$f" || { rm -rf "$tmp"; echo "keep failed: cannot copy $f; the run folder is kept"; return 1; }
  done
  if [ -n "$made_by" ]; then
    # The number of sessions stays with an answer of `exec`: only a run of more than one can have been sent a reply.
    { echo "made by: $made_by${same:+; same text as $same}"
      [ "$made_by" != "a session that exec started" ] || echo "sessions: $(grep -c '^session ' "$abs/$RUN_ID")"; } > "$tmp/made-by.txt" || { rm -rf "$tmp"; echo "keep failed: cannot write made-by.txt; the run folder is kept"; return 1; }
  fi
  if [ -e "$abs/repo/.git" ]; then
    git -C "$abs/repo" status --porcelain --untracked-files=all > "$tmp/git-status.txt" 2>/dev/null \
      || { rm -rf "$tmp"; echo "keep failed: git status of the run copy failed; the run folder is kept"; return 1; }
    # A temporary index sees new files without touching the copy's own index.
    idx="$(mktemp -d)" || { rm -rf "$tmp"; echo "keep failed: no temporary folder; the run folder is kept"; return 1; }
    if ! { GIT_INDEX_FILE="$idx/index" git -C "$abs/repo" read-tree HEAD \
           && GIT_INDEX_FILE="$idx/index" git -C "$abs/repo" add -A \
           && GIT_INDEX_FILE="$idx/index" git -C "$abs/repo" diff --cached --binary HEAD > "$tmp/changes.diff"; } 2>/dev/null; then
      rm -rf "$idx" "$tmp"; echo "keep failed: cannot write the diff of the run copy; the run folder is kept"; return 1
    fi
    rm -rf "$idx"
  fi
  chmod 755 "$tmp" && mv "$tmp" "$dest" || { rm -rf "$tmp"; echo "keep failed: cannot publish $dest; the run folder is kept"; return 1; }
  echo "kept $dest" >> "$abs/$RUN_ID"
  echo "kept: $dest"
  (cd "$dest" && ls -1 | sed 's/^/  /')
  [ -z "$same" ] || echo "note: the same answer as $same (made by: $made_by). Say so in Diagnostics"
}

cmd_finish() { git worktree prune && git worktree list; }

# Quick mode needs a previous full report whose snapshot header verifies (references/quick-mode.md, What it needs).
check_quick_baseline() { # <skill id> <cases dir> <report> <scope>
  local id="$1" cdir="$2" rep="$3" scope="$4" skill_line cases_line commit tree actual scommit
  grep -Eq '^- \*\*Mode:\*\* *full([[:space:],.;]|$)' "$rep" || { echo "baseline: not usable: its Mode line is not full: $rep"; return 1; }
  skill_line="$(grep -m1 '^- \*\*Skill:\*\*' "$rep" | tr -d '`')"
  case " ${skill_line//,/ } " in *" $id "*) ;; *) echo "baseline: not usable: its Skill line has no skill id $id: $rep"; return 1 ;; esac
  cases_line="$(grep -m1 '^- \*\*Cases:\*\*' "$rep" | tr -d '`')"
  [ -n "$cases_line" ] || { echo "baseline: not usable: no Cases line (cases commit and tree): $rep"; return 1; }
  commit="$(sed -nE 's/.*commit ([0-9a-f]{7,40}).*/\1/p' <<<"$cases_line")"
  tree="$(sed -nE 's/.*tree ([0-9a-f]{40}).*/\1/p' <<<"$cases_line")"
  [ -n "$commit" ] && [ -n "$tree" ] || { echo "baseline: not usable: the Cases line has no commit and tree id: $rep"; return 1; }
  actual="$(git rev-parse --verify -q "$commit:$cdir" 2>/dev/null)"
  [ "$actual" = "$tree" ] || { echo "baseline: not usable: the cases tree at $commit is ${actual:-missing}, the report says $tree: $rep"; return 1; }
  scommit="$(sed -nE 's/.*commit ([0-9a-f]{7,40}).*/\1/p' <<<"$skill_line")"
  [ -n "$scommit" ] && [ "$(git rev-parse --verify -q "$scommit:$cdir" 2>/dev/null)" = "$tree" ] \
    || { echo "baseline: not usable: skill commit ${scommit:-missing} does not resolve to the recorded cases tree: $rep"; return 1; }
  # The commit cannot identify uncommitted bytes used in an earlier with arm.
  if [ "$scope" != with-skill-only ] && ! [[ "$skill_line" =~ uncommitted\ changes:\ no([[:space:],.\;]|$) ]]; then
    echo "baseline: not usable: $scope needs a clean skill baseline; only with-skill-only may reuse controls: $rep"
    return 1
  fi
  # Companion skills reach both arms, and a report may have run them uncommitted: compare the fingerprints the report
  # recorded with the folders now, not the commit.
  local comp_line kind c want
  comp_line="$(grep -m1 '^- \*\*Companion skills:\*\*' "$rep" | tr -d '`')"
  while read -r kind c; do
    [ "$kind" = companion ] || { echo "baseline: not usable: the cases' stage.sh names a companion skill that cannot be resolved: $c"; return 1; }
    [ -n "$comp_line" ] || { echo "baseline: not usable: the cases use companion skills and the report records no fingerprints (no Companion skills line): $rep"; return 1; }
    want="$(sed -nE "s#.*(^|[ ,])${c//./\\.} sha256 ([0-9a-f]{64}).*#\\2#p" <<<"${comp_line#*:\*\* }")"
    [ -n "$want" ] || { echo "baseline: not usable: the report has no fingerprint for the companion skill $c: $rep"; return 1; }
    [ -d "$c" ] && [ "$(tree_digest "$c")" = "$want" ] || { echo "baseline: not usable: the companion skill $c differs from the one the report ran: $rep"; return 1; }
  done < <(companion_list "$cdir")
  echo "baseline: ok $rep"
  echo "skill commit: $scommit"
  echo "cases commit: $commit"
  echo "next: isolate.sh unchanged <skill-path> $scommit for the skill, then the same with case-N for each reusable case"
}

cmd_quick_baseline() {
  local skill="${1%/}" scope=default rep id cdir rdir
  shift
  if [ "${1:-}" = --scope ]; then
    case "${2:-}" in affected|regrade|failures-only|with-skill-only) scope="$2"; shift 2 ;; *) die_usage ;; esac
  fi
  [ $# -le 1 ] || die_usage
  rep="${1:-}"
  id="$(resolve_skill_id "$skill")" || { echo "not a skill path of this layout: $skill"; return 1; }
  cdir="$(resolve_evals_dir "$skill")"; rdir="$(reports_dir_for "$id")"
  if [ -n "$rep" ]; then
    [ -f "$rep" ] || { echo "no such report: $rep"; return 1; }
    check_quick_baseline "$id" "$cdir" "$rep" "$scope"; return
  fi
  local result newest_error=""
  while IFS= read -r rep; do
    [ -f "$rep" ] || continue
    if result="$(check_quick_baseline "$id" "$cdir" "$rep" "$scope")"; then
      printf '%s\n' "$result"; return 0
    fi
    [ -n "$newest_error" ] || newest_error="$result"
  done < <(printf '%s\n' "$rdir"/*.md | LC_ALL=C sort -Vr)
  echo "${newest_error:-baseline: none: no previous report in $rdir; run a full evaluation}"
  return 1
}

# The case rows ("| N. title | ...") of the Summary table of report $1.
summary_rows() { awk '/^## / { on = ($0 ~ /^## Summary *$/); next } on && /^\| *[0-9]+\. /' "$1"; }

# Print "case-N trigger|no-trigger" for each case of a cases.md, in file order.
case_types() {
  awk '/^## Case [0-9]+:/ { id = "case-" $3; sub(/:$/, "", id); next }
       /^- \*\*Type:\*\* should not trigger/ { if (id != "") { print id, "no-trigger"; id = "" } next }
       /^- \*\*Type:\*\* should trigger/ { if (id != "") { print id, "trigger"; id = "" } next }' "$1"
}

cmd_cases() {
  local skill="${1%/}" cdir list
  resolve_skill_id "$skill" >/dev/null || { echo "not a skill path of this layout: $skill"; return 1; }
  cdir="$(resolve_evals_dir "$skill")"
  [ -f "$cdir/cases.md" ] || { echo "cases: none (no cases.md in $cdir)"; return 1; }
  list="$(case_types "$cdir/cases.md")"
  echo "cases: $(grep -c . <<<"$list") in $cdir/cases.md ($(grep -c ' trigger$' <<<"$list") should trigger, $(grep -c ' no-trigger$' <<<"$list") should not trigger)"
  [ -n "$list" ] && awk '{ print $1, ($2 == "trigger" ? "should trigger" : "should not trigger") }' <<<"$list"
  local missing
  missing="$(awk '
    function chk() {
      m = ""; if (!t) m = m " Type"; if (!i) m = m " Initial state"
      if (!p) m = m " Prompt"; if (!c) m = m " Criteria"
      if (m != "") print id " lacks" m
    }
    /^## Case [0-9]+:/ {
      if (id != "") chk()
      id = "case-" $3; sub(/:$/, "", id)
      if (seen[id]++) print "duplicate " id
      t = i = p = c = 0; field = ""; next
    }
    /^- \*\*/ { field = "" }
    /^- \*\*Type:\*\* should (not )?trigger[[:space:]]*$/ { t = 1 }
    /^- \*\*Initial state:\*\*/ { field = "initial"; sub(/^- \*\*Initial state:\*\*/, "") }
    /^- \*\*Prompt:\*\*/ { field = "prompt"; sub(/^- \*\*Prompt:\*\*/, "") }
    /^- \*\*Criteria:\*\*/ {
      field = "criteria"; sub(/^- \*\*Criteria:\*\*/, "")
      if ($0 !~ /^[[:space:]]*every item must pass/ && /[^[:space:]]/) c = 1
      next
    }
    field == "initial" && /[^[:space:]]/ { i = 1 }
    field == "prompt" && /[^>[:space:]]/ { p = 1 }
    field == "criteria" && /^[[:space:]]*(-|[0-9]+\.) \[ \][[:space:]]+[^[:space:]]/ { c = 1 }
    END { if (id != "") chk() }' "$cdir/cases.md")"
  if [ -n "$missing" ]; then printf 'incomplete: %s\n' "$missing"
  elif [ "$(grep -c ' trigger$' <<<"$list")" -ge 1 ] && [ "$(grep -c ' no-trigger$' <<<"$list")" -ge 1 ] && [ "$(grep -c . <<<"$list")" -ge 3 ]; then echo "complete: every case has Type, Initial state, Prompt and Criteria"
  else echo "incomplete: needs at least three cases, with one should trigger and one should not trigger"; fi
  return 0
}

cmd_plan() {
  local skill="${1%/}" rep=1 cdir cid kind r; shift
  if [ $# -gt 0 ] && [ "$1" != --can-be-met ]; then rep="$1"; shift; fi
  [[ "$rep" =~ ^[1-9][0-9]?$ ]] || { echo "repeats must be a number from 1 to 99"; return 1; }
  resolve_skill_id "$skill" >/dev/null || { echo "not a skill path of this layout: $skill"; return 1; }
  cdir="$(resolve_evals_dir "$skill")"
  [ -f "$cdir/cases.md" ] || { echo "no cases.md in $cdir"; return 1; }
  # Every full evaluation comes through here once, before its first run (case 11 of 0.23.2: one of ten runs saw the text, went on).
  bash "$(dirname "$0")/contradiction.sh" "$skill" scan "$@" >&2 || { r=$?; echo "not planned: no run may start yet (SKILL.md, Step 2)" >&2; return "$r"; }
  while read -r cid kind; do
    for r in $(seq 1 "$rep"); do
      if [ "$rep" = 1 ]; then echo "$cid, with | questions: pending"; else echo "$cid, with, repeat $r | questions: pending"; fi
    done
    if [ "$kind" = trigger ]; then echo "$cid, without | questions: pending"; fi
  done < <(case_types "$cdir/cases.md")
}

# "case-N:arm" for each Summary cell of report $1 whose text matches the awk regex $2 (from "## Summary" to the next "## ").
summary_arms() {
  summary_rows "$1" | awk -F'|' -v re="$2" '{ n = $2; sub(/^ */, "", n); sub(/\..*/, "", n)
      if ($4 ~ re) print "case-" n ":with"
      if ($5 ~ re) print "case-" n ":without" }' | tr '\n' ' '
}

print_evidence() { # <case>:<arm> <folder>: which of the files `keep` saves the folder has, on stderr
  local f has="" lacks=""
  for f in prompt.md output.md stderr.txt exit.txt git-status.txt changes.diff; do
    if [ -f "$2/$f" ]; then has="$has $f"; else lacks="$lacks $f"; fi
  done
  echo "# evidence for $1: has:${has:- none}; lacks:${lacks:- none} ($2)" >&2
  [ -z "$lacks" ] || echo "#   a criterion of $1 that needs a lacking file cannot be graded from this folder: rebuild the plan without the folder, so the arm is run" >&2
}

# The two selective scopes (docs/openspecs/selective-evals/spec.md). affected: the skill changed; the named cases run
# their with arm (three repeats with +safety), their without arm follows case-change, every other case is reused.
# regrade: the skill is unchanged; each named case is criteria-only and its arms are graded again from the evidence
# folders given, or run when a folder is missing; any other changed case is refused.
cmd_quick_plan_selective() {
  local skill="${1%/}" rep="$2" scope="$3" id cdir base scommit a cid kind arm d st cc why; shift 3
  [ $# -ge 1 ] || die_usage
  local -A reason=() safety=() evid=() bare=() named=() type=()
  for a in "$@"; do
    if [ "$scope" = affected ] && [[ "$a" =~ ^(case-[0-9]+)=(repro|changed|sentinel)(\+safety)?$ ]]; then
      cid="${BASH_REMATCH[1]}"; [ -z "${named[$cid]-}" ] || { echo "$cid is named twice" >&2; die_usage; }
      reason[$cid]="${BASH_REMATCH[2]}"; named[$cid]=1; [ -z "${BASH_REMATCH[3]}" ] || safety[$cid]=1
    elif [[ "$a" =~ ^(case-[0-9]+):(with|without)=(.+)$ ]]; then
      cid="${BASH_REMATCH[1]}"; arm="${BASH_REMATCH[2]}"
      [ "$scope" = regrade ] || [ "$arm" = without ] || { echo "affected regrades only a without arm: $a" >&2; die_usage; }
      [ -z "${evid[$cid:$arm]-}${bare[$cid:$arm]-}" ] || { echo "$cid:$arm is named twice" >&2; die_usage; }
      evid[$cid:$arm]="${BASH_REMATCH[3]}"; [ "$scope" = affected ] || named[$cid]=1
    elif [[ "$a" =~ ^(case-[0-9]+):(with|without)=?$ ]]; then
      # An arm without a folder has no evidence: regrade runs it, like an arm whose folder is missing.
      cid="${BASH_REMATCH[1]}"; arm="${BASH_REMATCH[2]}"
      [ "$scope" = regrade ] || [ "$arm" = without ] || { echo "affected regrades only a without arm: $a" >&2; die_usage; }
      [ -z "${evid[$cid:$arm]-}${bare[$cid:$arm]-}" ] || { echo "$cid:$arm is named twice" >&2; die_usage; }
      bare[$cid:$arm]=1; [ "$scope" = affected ] || named[$cid]=1
    else
      echo "not a $scope argument: $a" >&2; die_usage
    fi
  done
  for a in "${!evid[@]}" "${!bare[@]}"; do [ -n "${named[${a%%:*}]-}" ] || { echo "$a: ${a%%:*} is not named" >&2; die_usage; }; done
  if [ "$scope" = regrade ] && [ ${#evid[@]} = 0 ]; then echo "no arm has an evidence folder, so there is nothing to regrade: use affected or a full evaluation" >&2; exit 64; fi
  id="$(resolve_skill_id "$skill")" || { echo "not a skill path of this layout: $skill"; return 1; }
  cdir="$(resolve_evals_dir "$skill")"
  [ -f "$cdir/cases.md" ] || { echo "no cases.md in $cdir"; return 1; }
  local -a order=()
  while read -r cid kind; do type[$cid]="$kind"; order+=("$cid"); done < <(case_types "$cdir/cases.md")
  for cid in "${!named[@]}"; do [ -n "${type[$cid]-}" ] || { echo "no $cid in $cdir/cases.md"; return 1; }; done
  for a in "${!evid[@]}" "${!bare[@]}"; do
    [ "${a#*:}" = with ] || [ "${type[${a%%:*}]}" = trigger ] || { echo "${a%%:*} is should not trigger: it has no without arm"; return 1; }
  done
  base="$(check_quick_baseline "$id" "$cdir" "$rep" "$scope")" || { printf '%s\n' "$base"; return 1; }
  scommit="$(sed -n 's/^skill commit: //p' <<<"$base")"
  if cmd_unchanged "$skill" "$scommit" >/dev/null 2>&1; then
    [ "$scope" = regrade ] || { echo "scope: affected needs a changed skill, and the skill is unchanged since $scommit; use failures-only or regrade"; return 1; }
  else
    [ "$scope" = affected ] || { echo "scope: regrade needs an unchanged skill, and the skill changed since $scommit; use affected"; return 1; }
  fi
  if [ "$scope" = affected ]; then
    local sentinel="" first=""
    for cid in "${!reason[@]}"; do
      [ "${reason[$cid]}" = sentinel ] || continue
      [ "${type[$cid]}" = trigger ] || { echo "sentinel must be a should-trigger case: $cid"; return 1; }
      sentinel="$cid"
    done
    for cid in "${order[@]}"; do [ "${type[$cid]}" = trigger ] && [ -z "${named[$cid]-}" ] && { first="$cid"; break; }; done
    [ -n "$sentinel" ] || [ -z "$first" ] || { echo "affected needs a sentinel case: add $first=sentinel (the first should-trigger case not named)"; return 1; }
  fi
  local results; results="$(summary_arms "$rep" '^ *(pass|fail)( |[(]|$)')"
  local has_res; has_res="$(summary_arms "$rep" '^ *(pass|fail|blocked)( |[(]|$)')"
  echo "# quick: $scope against $rep (skill commit $scommit)" >&2
  local rows="" refused=""
  for cid in "${order[@]}"; do
    kind="${type[$cid]}"
    if [ -z "${named[$cid]-}" ]; then
      # An arm is reused only for a case that is unchanged since the report and whose arms all have a result there
      # (pass, fail or blocked; "not run" or an empty cell is none): a new or changed case has nothing to carry forward,
      # and the plan must not claim a result. The reason is named for each refused case.
      st="$(cmd_case_change "$skill" "$scommit" "$cid" 2>&1)"; cc=$?
      why=""
      if [ "$cc" != 0 ]; then why="$st"
      elif ! case " $has_res " in *" $cid:with "*) true ;; *) false ;; esac; then why="no result for its with arm in $rep"
      elif [ "${type[$cid]}" = trigger ] && ! case " $has_res " in *" $cid:without "*) true ;; *) false ;; esac; then why="no result for its without arm in $rep"
      fi
      [ -z "$why" ] || { refused="$refused $cid ($why)"; continue; }
      rows="$rows""with reused $cid | reused from $rep"$'\n'
      [ "$kind" = trigger ] && rows="$rows""without reused $cid | reused from $rep"$'\n'
      continue
    fi
    st="$(cmd_case_change "$skill" "$scommit" "$cid" 2>&1)"; cc=$?
    case "$cc" in 0|3|4) ;; *) echo "$st"; return 1 ;; esac
    echo "# $cid: $st" >&2
    if [ "$scope" = regrade ]; then
      [ "$cc" = 3 ] || { echo "$cid is $st: regrade needs criteria-only; run it with affected or a full evaluation"; return 1; }
      for arm in with without; do
        [ "$arm" = without ] && [ "$kind" = no-trigger ] && continue
        d="${evid[$cid:$arm]-}"
        if [ -n "$d" ] && [ -d "$d" ]; then rows="$rows$cid, $arm, regrade from $d | questions: pending"$'\n'; print_evidence "$cid:$arm" "$d"
        else echo "# $cid:$arm: no evidence folder${d:+ at $d}, run it" >&2; rows="$rows$cid, $arm | questions: pending"$'\n'; fi
      done
      continue
    fi
    if [ -n "${safety[$cid]-}" ]; then
      for a in 1 2 3; do rows="$rows$cid, with, repeat $a, ${reason[$cid]}, safety | questions: pending"$'\n'; done
    else
      rows="$rows$cid, with, ${reason[$cid]} | questions: pending"$'\n'
    fi
    [ "$kind" = trigger ] || continue
    d="${evid[$cid:without]-}"
    if [ "$cc" = 3 ] && [ -n "$d" ] && [ -d "$d" ]; then rows="$rows$cid, without, regrade from $d | questions: pending"$'\n'; print_evidence "$cid:without" "$d"
    elif [ "$cc" = 0 ] && case " $results " in *" $cid:without "*) true ;; *) false ;; esac; then rows="$rows""without reused $cid | reused from $rep"$'\n'
      [ -z "${bare[$cid:without]-}" ] || echo "# $cid:without: the case is unchanged, so its earlier result is reused; it is not run" >&2
    else
      if [ "$cc" = 3 ] && [ -n "$d" ]; then echo "# $cid:without: no evidence folder at $d, run it" >&2
      elif [ -n "$d" ]; then echo "# $cid:without: $st, so the evidence is not used; run it" >&2; fi
      rows="$rows$cid, without | questions: pending"$'\n'
    fi
  done
  if [ -n "$refused" ]; then
    if [ "$scope" = regrade ]; then echo "changed cases not named for regrade:$refused; name them, or use affected or a full evaluation"
    else echo "cases not named that changed, are new or have no result in $rep:$refused; name them (repro or changed) or run a full evaluation"; fi
    return 1
  fi
  printf '%s' "$rows"
  printf '%s' "$rows" | awk '{ c = ($2 == "reused") ? $3 : $1; sub(/,$/, "", c); if (!(c in seen)) { seen[c] = 1; order[++k] = c } if ($2 != "reused") ran[c] = 1 }
       END { for (i = 1; i <= k; i++) if (!(order[i] in ran)) n = n " " order[i]; print "# cases not run (every arm reused):" (n == "" ? " none" : n) }' >&2
}

cmd_quick_plan() {
  local skill="${1%/}" rep="$2" scope="$3" id cdir base scommit cid kind arm rerun st; shift 3
  local a fresh="" named=" " again=""
  if [ "${*: -2:1}" = --fresh ]; then
    fresh="${*: -1}"; set -- "${@:1:$#-2}"; [[ "$fresh" == *[![:space:]]* ]] || die_usage
    case "$scope" in affected|regrade) echo "--fresh is only for failures-only and with-skill-only"; return 1 ;; esac
    [ $# -gt 0 ] || { echo "--fresh needs the arms that the user agreed to run again: case-N:with|without"; return 1; }
  fi
  case "$scope" in failures-only|with-skill-only) ;; affected|regrade) cmd_quick_plan_selective "$skill" "$rep" "$scope" "$@"; return ;; *) die_usage ;; esac
  for a in "$@"; do [[ "$a" =~ ^case-[0-9]+:(with|without)$ ]] || { echo "not a case-N:with|without arm: $a"; return 1; }; named="$named$a "; done
  id="$(resolve_skill_id "$skill")" || { echo "not a skill path of this layout: $skill"; return 1; }
  cdir="$(resolve_evals_dir "$skill")"
  [ -f "$cdir/cases.md" ] || { echo "no cases.md in $cdir"; return 1; }
  base="$(check_quick_baseline "$id" "$cdir" "$rep" "$scope")" || { printf '%s\n' "$base"; return 1; }
  scommit="$(sed -n 's/^skill commit: //p' <<<"$base")"
  if [ "$scope" = failures-only ] && ! cmd_unchanged "$skill" "$scommit" >/dev/null 2>&1; then
    echo "scope: failures-only is not allowed, the skill changed since $scommit; use with-skill-only"; return 1
  fi
  # Both lists come from the Summary table only (from "## Summary" to the next "## " heading), never from other tables.
  local blocked; blocked="$(summary_arms "$rep" '^ *(blocked|could not run)')"
  # Only an arm whose Summary cell holds a result (pass or fail) can be reused; any other arm is run.
  # A reusable result is exactly `pass` or `fail`, then a space, "(" or the cell's end: not "failed to start", "passing".
  local results; results="$(summary_arms "$rep" '^ *(pass|fail)( |[(]|$)')"
  echo "# quick: ${scope//-/ } against $rep (skill commit $scommit)" >&2
  echo "# blocked in the report (re-run): ${blocked:-none}" >&2
  local tmp_rows; tmp_rows="$(mktemp)" || return 1
  while read -r cid kind; do
    st=unchanged; cmd_unchanged "$skill" "$scommit" "$cid" >/dev/null 2>&1 || st=changed
    echo "# $cid: $st" >&2
    for arm in with without; do
      [ "$arm" = without ] && [ "$kind" = no-trigger ] && continue
      rerun=0
      [ "$st" = changed ] && rerun=1
      [ "$arm" = with ] && [ "$scope" = with-skill-only ] && rerun=1
      case " $blocked " in *" $cid:$arm "*) rerun=1 ;; esac
      if [ "$rerun" = 0 ]; then case " $results " in *" $cid:$arm "*) ;; *) rerun=1; echo "# $cid:$arm: no pass or fail result in the report's Summary, run it" >&2 ;; esac; fi
      # A named arm that would be reused: an extra run, which only the user can ask for.
      if [ "$rerun" = 0 ] && [[ "$named" == *" $cid:$arm "* ]]; then
        rerun=1; if [ -n "$fresh" ]; then echo "# $cid:$arm: run again although $rep has its result, as the user agreed: $fresh" >&2; else again="$again $cid:$arm"; fi
      fi
      if [ "$rerun" = 1 ]; then echo "$cid, $arm | questions: pending"
      else echo "$arm reused $cid | reused from $rep"; fi
    done
  done < <(case_types "$cdir/cases.md") > "$tmp_rows"
  if [ -n "$again" ]; then
    rm -f "$tmp_rows"
    echo "not planned: $rep already has a result for$again, and nothing it depends on changed, so it is reused, not run. Leave out:$again. Only when the user agreed to run it again: keep it and add --fresh \"<their words>\""; return 1
  fi
  cat "$tmp_rows"
  awk '{ c = ($2 == "reused") ? $3 : $1; sub(/,$/, "", c); if (!(c in seen)) { seen[c] = 1; order[++k] = c } if ($2 != "reused") ran[c] = 1 }
       END { for (i = 1; i <= k; i++) if (!(order[i] in ran)) n = n " " order[i]; print "# cases not run (every arm reused):" (n == "" ? " none" : n) }' "$tmp_rows" >&2
  rm -f "$tmp_rows"
}

# The Summary table of report $1 against the plan $2: every planned case has a row, and each arm's cell says what the plan
# says. Run arms: the word (pass or fail by the verdict rule, blocked when the runs left the case undecided) and, for
# repeats, the "(A/B runs)" count. Reused arms: (reused) and the result of the report named in the plan row. Regraded arms:
# (regraded) and the row's result. Arms the plan has no row for: "not run". Prints each difference; exit 1 if any.
check_summary() {
  awk '
    function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
    function problem(msg) { print "Summary: " msg; bad = 1 }
    function load(path,   line, on, parts, num) {
      if (path in loaded) return
      loaded[path] = 1; on = 0
      while ((getline line < path) > 0) {
        if (line ~ /^## /) { on = (line == "## Summary"); continue }
        if (on && line ~ /^[|] *[0-9]+\. /) {
          split(line, parts, /[|]/); num = trim(parts[2]); sub(/\..*/, "", num)
          basecell["case-" num SUBSEP "with" SUBSEP path] = trim(parts[4]); basecell["case-" num SUBSEP "without" SUBSEP path] = trim(parts[5])
        }
      }
      close(path)
    }
    function check_arm(id, arm, cell,   k, has, want, a, base, plain) {
      k = id SUBSEP arm; has = reused[k] + regr[k] + n[k]
      if (!has) { if (cell !~ /^not run/) problem(id ", " arm " skill: the plan has no row for this arm, the cell must be \"not run\" (found \"" cell "\")"); return }
      if (reused[k]) {
        if (cell !~ /[(]reused[)]$/) { problem(id ", " arm " skill: the plan reuses this arm, the cell must end with (reused) (found \"" cell "\")"); return }
        load(src[k])
        if (!((id SUBSEP arm SUBSEP src[k]) in basecell)) { problem(id ", " arm " skill: the plan reuses this arm from " src[k] ", which has no Summary result for it"); return }
        plain = cell; sub(/ *[(]reused[)]$/, "", plain); base = basecell[id SUBSEP arm SUBSEP src[k]]
        if (plain != base) problem(id ", " arm " skill: reused from " src[k] " where the cell says \"" base "\", the report says \"" plain "\"")
        return
      }
      if (regr[k]) {
        if (cell !~ /[(]regraded[)]/) problem(id ", " arm " skill: the plan regrades this arm, the cell must end with (regraded) (found \"" cell "\")")
        else if (regr[k] == 1 && cell !~ ("^" ((rp[k]) ? "pass" : "fail") "([ (]|$)")) problem(id ", " arm " skill: the regraded run is " ((rp[k]) ? "pass" : "fail") ", the cell says \"" cell "\"")
        return
      }
      if (cell ~ /[(](reused|regraded)[)]/) { problem(id ", " arm " skill: the cell is marked reused or regraded, the plan has fresh runs (found \"" cell "\")"); return }
      if (b[k] == n[k]) { if (cell !~ /^blocked([ (]|$)/) problem(id ", " arm " skill: every planned run is blocked, the cell must start with blocked (found \"" cell "\")"); return }
      if (cell !~ /^(pass|fail|blocked)([ (]|$)/) { problem(id ", " arm " skill: the cell must start with pass, fail or blocked (found \"" cell "\")"); return }
      want = ""
      if (arm == "with") {
        if (trigger[id]) want = (p[k] * 3 >= n[k] * 2) ? "pass" : (((p[k] + b[k]) * 3 < n[k] * 2) ? "fail" : "blocked")
        else want = (p[k] + b[k] < n[k]) ? "fail" : (b[k] ? "blocked" : "pass")
      } else if (!b[k]) {
        if (p[k] == n[k]) want = "pass"; else if (f[k] == n[k]) want = "fail"
      }
      if (want != "" && cell !~ ("^" want "([ (]|$)")) problem(id ", " arm " skill: the plan gives " want " (" p[k] + 0 " of " n[k] " runs pass, " b[k] + 0 " blocked), the cell says \"" cell "\"")
      if (n[k] > 1 && cell !~ /^blocked/) {
        if (!match(cell, /[(][0-9]+\/[0-9]+ runs[)]/)) problem(id ", " arm " skill: " n[k] " runs are planned, the cell must give their count as (A/B runs) (found \"" cell "\")")
        else {
          split(substr(cell, RSTART + 1, RLENGTH - 7), a, "/")
          if (a[1] != p[k] + 0 || a[2] != n[k]) problem(id ", " arm " skill: the plan has " p[k] + 0 " of " n[k] " runs passing, the cell says \"" cell "\"")
        }
      }
    }
    FILENAME == ARGV[2] {
      if (!NF) next
      id = $3; sub(/,$/, "", id)
      if (id !~ /^case-[0-9]+$/ || ($1 != "with" && $1 != "without")) next
      meta = $0; sub(/[|].*/, "", meta); k = id SUBSEP $1
      cases[id] = 1; if ($1 == "without") trigger[id] = 1
      if ($2 == "reused") { reused[k]++; if (!(k in src)) { t = $0; sub(/^[^|]*[|][ \t]*reused from[ \t]*/, "", t); src[k] = trim(t) } next }
      if (meta ~ /, regrade from /) { regr[k]++; if ($2 == "pass") rp[k]++; next }
      n[k]++
      if ($2 == "pass") p[k]++; else if ($2 == "fail") f[k]++; else if ($2 == "blocked") b[k]++
      next
    }
    /^## / { on = ($0 == "## Summary"); next }
    on && /^[|] *[0-9]+\. / {
      split($0, cell, /[|]/); num = trim(cell[2]); sub(/\..*/, "", num); id = "case-" num
      if (id in rows) { problem("duplicate row for " id); next }
      rows[id] = 1; wcell[id] = trim(cell[4]); ocell[id] = trim(cell[5])
    }
    END {
      for (id in cases) {
        if (!(id in rows)) { problem("no row for " id ", which the plan has"); continue }
        check_arm(id, "with", wcell[id]); check_arm(id, "without", ocell[id])
      }
      for (id in rows) if (!(id in cases)) problem("row for " id ", which the plan does not have")
      exit bad ? 1 : 0
    }' "$1" "$2" | sort -t- -k2 -n
  [ "${PIPESTATUS[0]}" = 0 ]
}

cmd_report_check() {
  local rep="$1" plan="$2" mode="$3" bad=0 want got k mline cid nr
  case "$mode" in full|quick) ;; *) die_usage ;; esac
  [ -f "$rep" ] || { echo "no such report: $rep"; return 1; }
  for k in Date Skill Cases Mode Verdict Confidence; do
    grep -q "^- \*\*$k:\*\*" "$rep" || { echo "missing header line: - **$k:**"; bad=1; }
  done
  for k in "## Summary" "## Diagnostics" "## Notes on the criteria"; do
    grep -qx "$k" "$rep" || { echo "missing section heading (exact): $k"; bad=1; }
  done
  want="$(bash "$(dirname "$0")/verdict.sh" "$mode" "$plan" 2>&1)" || { echo "the plan is not complete: $want"; return 1; }
  got="$(sed -n 's/^- \*\*Verdict:\*\* *//p' "$rep" | head -n1)"
  [ "$got" = "$want" ] || { echo "Verdict line is \"$got\", verdict.sh gives \"$want\""; bad=1; }
  mline="$(grep -m1 '^- \*\*Mode:\*\*' "$rep")"
  if [ "$mode" = full ]; then
    grep -Eq '^- \*\*Mode:\*\* *full' <<<"$mline" || { echo "Mode line does not start with full"; bad=1; }
    ! grep -q ', regrade from ' "$plan" || { echo "a full report has no regrade rows: regrading is a quick scope"; bad=1; }
  else
    grep -Eq '^- \*\*Mode:\*\* *quick: (failures only|with skill only|affected cases|regrade)' <<<"$mline" || { echo "Mode line does not start with quick: failures only, quick: with skill only, quick: affected cases or quick: regrade"; bad=1; }
    # The selective scopes name their cases in the Mode line (affected: "reasons:", regrade: "regraded:"), as the plan does.
    local label want_set got_set seg e
    for label in "affected cases:reasons" "regrade:regraded"; do
      grep -Eq "^- \\*\\*Mode:\\*\\* *quick: ${label%%:*}" <<<"$mline" || continue
      if [ "${label#*:}" = reasons ]; then
        want_set="$(awk '{ m = $0; sub(/[|].*/, "", m); if ($1 != "with" || $2 == "reused" || m ~ /, regrade from /) next
                           c = $3; sub(/,$/, "", c); r = ""; s = ""; n = split(m, t, /, */)
                           for (i = 2; i <= n; i++) { x = t[i]; sub(/ +$/, "", x); if (x ~ /^(repro|changed|sentinel)$/) r = x; if (x == "safety") s = " safety" }
                           if (r != "") print c " " r s }' "$plan" | sort -u)"
      else
        want_set="$(awk '{ m = $0; sub(/[|].*/, "", m); if (m !~ /, regrade from /) next; c = $3; sub(/,$/, "", c); print c " " $1 }' "$plan" | sort -u)"
      fi
      seg="${mline#*"${label#*:}":}"
      if [ "$seg" = "$mline" ]; then
        echo "Mode line: quick: ${label%%:*} needs \"${label#*:}:\" listing every case the plan names that way, or none"; bad=1; continue
      fi
      seg="${seg%%not run*}"
      # A regrade plan whose every evidence folder was missing has only run rows: it names no regraded arm.
      if [ -z "$want_set" ]; then
        grep -Eq '^ *none *;? *$' <<<"$seg" || { echo "Mode line: the plan has no ${label#*:} row: write \"${label#*:}: none\""; bad=1; }
        continue
      fi
      got_set="$(tr ',' '\n' <<<"${seg%;*}" | awk '{$1=$1; print}' | sort)"
      if [ "$got_set" != "$want_set" ]; then
        while IFS= read -r e; do
          grep -Fxq "$e" <<<"$got_set" || echo "Mode line: ${label#*:}: does not give \"$e\" as the plan does"
        done <<<"$want_set"
        echo "Mode line: ${label#*:} must match the plan exactly, without extras or duplicates"; bad=1
      fi
    done
    local d
    while IFS=$'\t' read -r e d; do
      [ -n "$d" ] && grep -qF -- "$d" "$rep" || { echo "the evidence folder of the regrade of $e is not in the report: $d"; bad=1; }
    done < <(awk '{ m = $0; sub(/[ \t]*[|].*/, "", m); if (!match(m, /, regrade from /)) next
                    d = substr(m, RSTART + RLENGTH); c = $3; sub(/,$/, "", c); print c " " $1 "\t" d }' "$plan")
    case "$rep" in *-quick.md) ;; *) echo "a quick report is saved as <date>-quick.md"; bad=1 ;; esac
    nr="$(awk '!NF { next } { c = ""; for (i = 1; i <= NF; i++) if ($i ~ /^case-[0-9]+,?$/) { c = $i; break } sub(/,$/, "", c); if (c == "") next
                 seen[c] = 1; if ($2 != "reused") ran[c] = 1 }
               END { for (c in seen) if (!(c in ran)) print c }' "$plan" | sort -t- -k2 -n | tr '\n' ' ')"
    local after="${mline#*not run:}"
    if [ "$after" = "$mline" ]; then
      echo "Mode line does not list the cases not run"; bad=1
    else
      # Normalize spelling, not membership. Never discard duplicates or a mixed "none" list.
      got_set="$(awk '{
        gsub(/^[ \t]+|[ \t]+$/, ""); sub(/[.]$/, "")
        if (tolower($0) == "none") next
        gsub(/,?[ \t]+and[ \t]+/, ",")
        n = split($0, a, /[ \t]*,[ \t]*/)
        if (!n) exit 1
        for (i = 1; i <= n; i++) {
          sub(/^case-/, "", a[i])
          if (a[i] !~ /^[0-9]+$/) exit 1
          print "case-" a[i]
        }
      }' <<<"$after" | sort -t- -k2 -n | tr '\n' ' ')" || { echo "Mode line: invalid not run list"; bad=1; }
      if [ "$got_set" != "$nr" ]; then
        for cid in $nr; do
          [[ " $got_set" == *" $cid "* ]] || echo "Mode line: $cid had every arm reused, list it as not run"
        done
        echo "Mode line: not run must list exactly the fully reused cases"; bad=1
      fi
    fi
  fi
  check_summary "$rep" "$plan" || bad=1
  cmd_plan_check "$plan" "$rep" || bad=1
  # <reports root>/<id>/<name>.md has its evidence in <runs root>/<id>/<name>/; a report saved elsewhere names its folder itself.
  local ev="" id="" cases="" path
  case "/$rep" in */"$REPORTS_ROOT"/*.md) id="$(dirname "${rep##*"$REPORTS_ROOT"/}")"; ev="${rep%"$REPORTS_ROOT"/*}"; ev="$ev$RUNS_ROOT${rep#"$ev$REPORTS_ROOT"}"; ev="${ev%.md}" ;; esac   # the last one in the path
  [ -n "$id" ] || id="$(sed -n 's/^- \*\*Skill:\*\*//p' "$rep" | grep -oE '[A-Za-z0-9._-]+/[A-Za-z0-9._-]+' | head -n1)"
  case "$id" in
    '') ;;
    workflows/*) cases="$WORKFLOWS_ROOT/${id#workflows/}/cases.md" ;;
    *) path="$(cmd_layout . | awk -v id="$id" '$1 == "skill" && $2 == id { print $3; exit }')"
       if [ -n "$path" ]; then cases="$(resolve_evals_dir "$path")/cases.md"; else cases="$CASES_ROOT/$id/cases.md"; fi ;;
  esac
  bash "$(dirname "$0")/report-evidence.sh" "$rep" "$plan" "$ev" "$cases" || bad=1
  [ "$bad" = 0 ] && echo "report: ok"
  [ "$bad" = 0 ]
}

# Reads one plan row into: ok (0 = not ticked), id, arm, status, rep, hasrep, key, tail (text after the first "|"),
# and q, the Questions cell the report must hold ("" when the question log is unfinished). Used by plan-check,
# report-check and diagnostics, so all three read a row the same way.
PLAN_ROW_AWK='
  function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
  function parse_row(   meta, lq) {
    ok = ($1 ~ /^(with|without)$/ && $2 ~ /^(pass|fail|blocked|reused)$/ && $3 ~ /^case-[0-9]+,?$/)
    if (!ok) return
    id = $3; sub(/,$/, "", id); arm = $1; status = $2
    meta = $0; sub(/[|].*/, "", meta)
    hasrep = match(meta, /, repeat [0-9]+/)
    regraded = (meta ~ /, regrade from /)
    rep = hasrep ? substr(meta, RSTART + length(", repeat "), RLENGTH - length(", repeat ")) : 1
    key = "Case " substr(id, 6) ", " arm " skill · r" rep
    tail = index($0, "|") ? trim(substr($0, index($0, "|") + 1)) : ""
    q = match($0, /[|][ \t]*questions:[ \t]*/) ? trim(substr($0, RSTART + RLENGTH)) : ""
    # A pipe escaped for a table is the same pipe; any spelling of the "no question" sentinel means none.
    gsub(/\\[|]/, "|", q)
    lq = tolower(q)
    if (lq == "pending" || lq == "none") q = ""
    else if (lq ~ /^no questions?(\.?$|:[ \t]*[^ \t])/) q = "none"   # "no question: <why>" when the answer looks like one
  }
'

# The optional report uses the same question log as plan-check. Match repeats by identity, not table order.
cmd_plan_check() {
  [ -f "$1" ] && [ -r "$1" ] || { echo "cannot read plan: $1"; return 1; }
  awk "$PLAN_ROW_AWK"'
    function problem(msg) { print msg; bad = 1 }
    FILENAME == ARGV[1] {
      if (!NF) next
      rows++
      parse_row()
      if (!ok) { left++; print "pending row " NR ": " $0; next }
      if (key in status_of) { problem("duplicate plan row: " key); next }
      status_of[key] = status; regraded_of[key] = regraded
      if (status == "blocked" || status == "reused") next
      if (q == "") { problem("unfinished Questions for " key ": record no question or the questions and replies from the trace"); next }
      expected[key] = q
      next
    }
    /^## / { diagnostics = ($0 == "## Diagnostics"); next }
    !diagnostics || !/^[|]/ { next }
    {
      # Protect escaped pipes before splitting the Markdown row.
      gsub(/\\[|]/, SUBSEP)
      n = split($0, cell, /[|]/)
      run = trim(cell[2])
      if (run == "Run") {
        width = n; questions = loaded = 0
        for (i = 3; i < n; i++) {
          if (trim(cell[i]) == "Questions") questions = i
          if (trim(cell[i]) == "Skill loaded") loaded = i
        }
        if (!questions) problem("Diagnostics: missing Questions column")
        next
      }
      if (run !~ /^Case [0-9]+, (with|without) skill/) next
      skipped = sub(/ \((reused|blocked)\)$/, "", run)
      relabel = sub(/ \(regraded\)$/, "", run)
      if (run !~ /^Case [0-9]+, (with|without) skill$/) {
        problem("Diagnostics: the Run cell is \"" run "\"; write \"Case N, with skill\" or \"Case N, without skill\" and put a repeat as \" · rN\" at the end of Skill loaded")
        next
      }
      label = trim(cell[loaded])
      r = match(label, / · r[0-9]+$/) ? substr(label, RSTART + length(" · r")) : 1
      k = run " · r" r
      if (!(k in status_of)) { problem("Questions: unplanned run " k); next }
      if (status_of[k] == "blocked" || status_of[k] == "reused") { listed[k] = 1; next }
      if (skipped || label ~ /(^| )\((reused|blocked)\)$/) { problem("Questions: expected a fresh run for " k); next }
      if (relabel && !regraded_of[k]) { problem("Diagnostics: " k " is labelled (regraded), but its plan row is not a regrade"); next }
      if (!relabel && regraded_of[k]) { problem("Diagnostics: " k " is a regrade: write its Run cell as \"Case N, with skill (regraded)\" or \"Case N, without skill (regraded)\""); next }
      if (seen[k]++) { problem("duplicate Questions row: " k); next }
      for (i = 3; i < n; i++) if (i != questions && trim(cell[i]) ~ /^<.*>/) problem("Diagnostics: fill the placeholder in " k ": " trim(cell[i]))
      actual = trim(cell[questions]); gsub(SUBSEP, "|", actual)
      if (!questions || n != width) problem("Questions for " k ": the row has a different number of cells than the header; escape a | inside a cell as \\|")
      else if (actual != expected[k]) problem("Questions for " k ": expected " expected[k] ", found " actual)
    }
    END {
      if (!rows) problem("plan: no rows")
      if (left) problem("plan: " left " of " rows " rows not done; make those runs before the verdict")
      if (ARGC == 3)
        for (k in expected) if (!(k in seen)) problem("missing Questions row: " k)
      if (ARGC == 3)
        for (k in status_of) if ((status_of[k] == "blocked" || status_of[k] == "reused") && !(k in listed)) problem("missing Diagnostics row for the " status_of[k] " run: " k " (paste the table `isolate.sh diagnostics` prints)")
      if (bad) exit 1
      if (ARGC == 2) print "plan: complete"
    }' "$@"
}

# Tick the line of one run, so that no plan is edited by hand. The questions are compared with the run's own answer: a
# blanket edit of several lines once recorded "no question" for a run that had asked for its task.
cmd_tick() {
  local plan="$1" label="$2" outcome="$3" dir="" q id arm rep tmp was one=""
  [ -f "$plan" ] && [ -w "$plan" ] || { echo "cannot write the plan: $plan"; return 1; }
  [[ "$label" =~ ^case-([0-9]+)-(with|without)(-r([0-9]+))?$ ]] || { echo "label must look like case-1-with, case-1-without or case-1-with-r2: $label"; return 1; }
  id="${BASH_REMATCH[1]}"; arm="${BASH_REMATCH[2]}"; rep="${BASH_REMATCH[4]}"
  if [ "$outcome" = blocked ]; then q="$4"; else dir="${4%/}"; q="$5"; fi
  q="$(tr '\n\t' '  ' <<<"$q" | sed 's/  */ /g; s/^ //; s/ $//')"
  [ -n "$q" ] || { echo "not ticked: $([ "$outcome" = blocked ] && echo "give the reason" || echo "say what the run asked, or: no question")"; return 1; }
  if [ "$outcome" = blocked ]; then q="blocked: ${q#blocked: }"
  else
    [ -f "$dir/output.md" ] || { echo "not ticked: no output.md in $dir; name the run's folder, or its kept evidence"; return 1; }
    if [ -f "$dir/$RUN_ID" ]; then
      was="$(sed -n 's/^\(case\|arm\) //p' "$dir/$RUN_ID" | tr '\n' ' ')"
      [ "$was" = "case-$id $arm " ] || { echo "not ticked: this folder was made for: $was; the label says: case-$id $arm"; return 1; }
    elif [ "$(basename "$dir")" != "$label" ]; then echo "not ticked: $dir is neither a run folder of isolate.sh run nor the kept evidence of $label"; return 1; fi
    grep -qE '^([Nn]o questions?(\.?$|: *[^ ])|["“].* — )' <<<"$q" \
      || { echo "not ticked: write: no question, or each question as \"<question>\" — \"<reply sent>\" or \"<question>\" — run ended"; return 1; }
    # output.md is what the only session of `exec` wrote: it read its prompt and ended, so no reply reached it.
    [ "$(grep '^session ' "$dir/$RUN_ID" 2>/dev/null)" != "session $(sha256sum < "$dir/output.md" | cut -d' ' -f1)" ] || one="one-session"
    bash "$(dirname "$0")/report-evidence.sh" --question "$dir" "$q" $one || { echo "not ticked: $label"; return 1; }
  fi
  tmp="$(mktemp "$plan.XXXXXX")" || return 1
  if ! Q="$q" awk -v id="$id" -v arm="$arm" -v rep="$rep" -v outcome="$outcome" '
    { row = $0; sub(/^(with|without) (pass|fail|blocked) /, "", row); meta = row; sub(/[ \t]*[|].*/, "", meta) }
    meta == "case-" id ", " arm (rep == "" ? "" : ", repeat " rep) && match(row, /[|][ \t]*questions:/) {
      print arm " " outcome " " substr(row, 1, RSTART + RLENGTH - 1) " " ENVIRON["Q"]; n++; next }
    { print }
    END { exit n != 1 }' "$plan" > "$tmp"; then
    rm -f "$tmp"; echo "not ticked: the plan has no single line for $label. Its lines are those \"isolate.sh plan\" prints; quick.sh ticks its own"; return 1
  fi
  mv "$tmp" "$plan" || { rm -f "$tmp"; return 1; }
  echo "ticked: $label $outcome; lines left: $(grep -cvE '^((with|without) (pass|fail|blocked|reused) |[[:space:]]*$)' "$plan")"
}

# Print the Diagnostics table from a complete plan: the Run and Questions cells come from the plan, so they are
# never typed by hand. With the evidence folder of the evaluation, Skill loaded and Tokens come from the kept trace of each
# run (report-evidence.sh --trace). The evaluator fills only the placeholders that are left (Skill loaded, keeping its
# " · rN", Tokens, Step-ins).
cmd_diagnostics() {
  local out facts="" d name
  out="$(cmd_plan_check "$1")" || { printf '%s\n' "$out"; return 1; }
  if [ $# = 2 ]; then
    name="$(basename "$(dirname "$(cd "$2" 2>/dev/null && pwd -P)")")"   # <runs root>/<group>/<skill>/<evaluation>
    for d in "$2"/case-*/; do
      [ ! -d "$d" ] || facts="$facts$(bash "$(dirname "$0")/report-evidence.sh" --trace "${d%/}" "$name" | sed "s/^/$(basename "$d") /")"$'\n'
    done
    [ -n "$facts" ] || { echo "no kept run in $2: name the folder that holds case-1-with and the others (\"isolate.sh keep\" printed it)"; return 1; }
  elif grep -qE '^(with|without) (pass|fail) ' "$1"; then
    echo "note: with the evidence folder of this evaluation as a second argument, Skill loaded and Tokens are filled in from the traces" >&2
  fi
  FACTS="$facts" awk "$PLAN_ROW_AWK"'
    function esc(s) { gsub(/[|]/, "\\|", s); return s }
    function fact(what, other) { return ((label " " what) in facts) ? facts[label " " what] : other }
    BEGIN {
      n = split(ENVIRON["FACTS"], line, "\n")   # <label> <what>: <value>
      for (i = 1; i <= n; i++) if (match(line[i], /^[^ ]+ (tokens|loaded): /)) facts[substr(line[i], 1, RLENGTH - 2)] = substr(line[i], RLENGTH + 1)
      print "| Run | Skill loaded | Tokens | Questions | Step-ins |"; print "| --- | --- | --- | --- | --- |"
    }
    !NF { next }
    {
      parse_row()
      suffix = hasrep ? " · r" rep : ""
      run = "Case " substr(id, 6) ", " arm " skill"; label = id "-" arm (hasrep ? "-r" rep : "")
      if (status == "blocked" || status == "reused") {
        t = tail; sub(/^questions:[ \t]*/, "", t)
        print "| " run " (" status ") | not measurable" suffix " | not available | " esc(t) " | none |"
      } else if (regraded)
        # A regrade reads an earlier run: Skill loaded and Step-ins come from that run, its tokens belong to its report.
        print "| " run " (regraded) | <yes: evidence, no, or not measurable, from the earlier run>" suffix " | not available | " esc(q) " | <none or \"Continue.\" from the earlier run> |"
      else
        print "| " run " | " fact("loaded", "<yes: evidence, no, or not measurable>") suffix " | " fact("tokens", "<number or not available>") " | " esc(q) " | <none or \"Continue.\" after what the run said> |"
      if (status == "pass" || status == "fail") for (i = 1; i <= n; i++) if (index(line[i], label " limited: ") == 1) {
        why = substr(line[i], length(label " limited: ") + 1)
        if (!(why in runs)) order[++whys] = why
        runs[why] = runs[why] (why in runs && runs[why] != "" ? ", " : "") label
      }
    }
    END {
      if (!whys) exit
      for (i = 1; i <= whys; i++) reasons = reasons " " toupper(substr(order[i], 1, 1)) substr(order[i], 2) ": " runs[order[i]] "."
      print ""; print "For the header of the report, not the table:"; print "- **Confidence:** limited." reasons
    }' "$1"
}

cmd_exec() {
  local run_dir="$1" abs rc refused model; shift
  abs="$(cd "$run_dir" 2>/dev/null && pwd -P)" && [ -f "$abs/$MARKER" ] && [ "$(cat "$abs/$MARKER")" = "$abs" ] \
    || { echo "not a run folder made by isolate.sh run: $run_dir"; return 1; }
  [ -f "$abs/prompt.md" ] || { echo "write the run's prompt to $abs/prompt.md first"; return 1; }
  [ -d "$abs/repo" ] || { echo "no repo/ in $abs"; return 1; }
  [ -f "$abs/$RUN_ID" ] && [ ! -L "$abs/$RUN_ID" ] || { echo "no $RUN_ID of isolate.sh run in $abs"; return 1; }
  # A later session of the same run is a reply, so only the first one needs the case's answers in its prompt.
  if ! grep -q '^session ' "$abs/$RUN_ID" && ! grep -q '^If you need to ask me something:' "$abs/prompt.md"; then
    case "$(sed -n 's/^answers //p' "$abs/$RUN_ID") $* " in
      "in-prompt "*) echo "not started: prompt.md lost the case's answers, and nobody can reply to this session. Put back the prompt that \"run\" wrote (then fill in any placeholder again): cp $abs/$PROMPT_COPY $abs/prompt.md"; return 1 ;;
      "by-reply "*" --ephemeral "*|"by-reply "*" --no-session-persistence "*) echo "not started: this command starts a session that nobody can reply to, and the case's answers are not in the prompt. Make the copy again without --replies"; return 1 ;;
    esac
  fi
  # An earlier check says nothing about this run, and a link an earlier run left must not be written through.
  rm -f -- "$abs/output.md" "$abs/stderr.txt" "$abs/check.txt" || return 1
  # The run folder may sit inside a git directory (scratch): without the ceiling, git in a copy that is no repository of
  # its own would open the user's, whose history holds the criteria.
  (cd "$abs/repo" && GIT_CEILING_DIRECTORIES="$abs" "$@") < "$abs/prompt.md" > "$abs/output.md" 2> "$abs/stderr.txt"
  rc=$?
  { rm -f -- "$abs/exit.txt" && echo "$rc" > "$abs/exit.txt"; } || { echo "cannot write $abs/exit.txt"; return 1; }
  # `keep` tells an answer that a session gave from one written by hand: only the first has this line with its hash.
  echo "session $(sha256sum < "$abs/output.md" | cut -d' ' -f1)" >> "$abs/$RUN_ID" || { echo "cannot write $abs/$RUN_ID"; return 1; }
  echo "exec: exit $rc, output: $abs/output.md"
  model="$(sed -n '1,40s/^\(model\|reasoning effort\): *\([^ ].*\)$/\1: \2/p' "$abs/stderr.txt" | head -n 2 | paste -sd ';' - | sed 's/;/; /')"
  [ -z "$model" ] || echo "exec: ${model:0:200}"
  # A sandbox can refuse every command of a run that still answers with exit 0. A with-skill run that was refused its
  # SKILL.md never had the skill, so point at the refusal; whether it hit SKILL.md is for the grader to read.
  if grep -q '^A skill is available:' "$abs/prompt.md"; then
    refused="$(grep -m1 -iE '^bwrap: |permission denied|operation not permitted|no permissions to|read-only file system|sandbox.*(denied|refused)' "$abs/stderr.txt")" \
      && echo "exec: warning: with-skill run, and stderr.txt shows a refused command: ${refused:0:200}. If the run could not read its SKILL.md, it is a setup failure, not a result (SKILL.md, Step 3)"
  fi
  [ "$rc" -eq 0 ]
}

[ $# -ge 1 ] || die_usage
cmd="$1"; shift
case "$cmd" in
  runner) [ $# -eq 0 ] || die_usage; cmd_runner ;;
  preflight) [ $# -eq 0 ] || die_usage; cmd_preflight ;;
  unchanged) [ $# -ge 2 ] && [ $# -le 3 ] || die_usage; cmd_unchanged "$@" ;;
  case-change) [ $# -eq 3 ] && [[ "$3" =~ ^case-[0-9]+$ ]] || die_usage; cmd_case_change "$@" ;;
  companions) [ $# -eq 1 ] || die_usage; cmd_companions "$1" ;;
  layout) [ $# -le 1 ] || die_usage; cmd_layout "$@" ;;
  paths) if [ "${1:-}" = "--roots" ]; then [ $# -eq 1 ] || die_usage; elif [ "${1:-}" = "--workflow" ]; then [ $# -eq 2 ] || die_usage; else [ $# -eq 1 ] || die_usage; fi; cmd_paths "$@" ;;
  baseline) [ $# -eq 1 ] || die_usage; cmd_baseline "$@" ;;
  run)
    replies=""; if [ $# -ge 4 ] && [ "${*: -1}" = --replies ]; then replies=1; set -- "${@:1:$#-1}"; fi
    [ $# -ge 3 ] && [ $# -le 4 ] || die_usage; cmd_run "$1" "$2" "$3" "${4:-}" "$replies" ;;
  check) [ $# -ge 1 ] && [ $# -le 2 ] || die_usage; cmd_check "$@" ;;
  cleanup) [ $# -eq 1 ] || die_usage; cmd_cleanup "$@" ;;
  keep)
    made_by=""; same_ok=""
    if [ $# -ge 6 ] && [ "${*: -1}" = --same-answer ]; then same_ok=1; set -- "${@:1:$#-1}"; [ "${*: -2:1}" = --made-by ] || die_usage; fi
    if [ $# -ge 5 ] && [ "${*: -2:1}" = --made-by ]; then
      made_by="${*: -1}"; case "$made_by" in subagent|self) ;; *) die_usage ;; esac
      set -- "${@:1:$#-2}"
    fi
    [ $# -ge 3 ] && [ $# -le 4 ] && [[ "${4:-}" != --* ]] || die_usage; cmd_keep "$1" "$2" "$3" "${4:-}" "$made_by" "$same_ok" ;;
  scratch) [ $# -le 1 ] || die_usage; cmd_scratch "$@" ;;
  finish) [ $# -eq 0 ] || die_usage; cmd_finish ;;
  quick-baseline) [ $# -ge 1 ] || die_usage; cmd_quick_baseline "$@" ;;
  cases) [ $# -eq 1 ] || die_usage; cmd_cases "$1" ;;
  quick-plan) [ $# -ge 3 ] || die_usage; cmd_quick_plan "$@" ;;
  plan) [ $# -ge 1 ] || die_usage; cmd_plan "$@" ;;
  report-check) [ $# -eq 3 ] || die_usage; cmd_report_check "$@" ;;
  tick)
    [ $# -ge 4 ] || die_usage
    case "$3" in pass|fail) [ $# -eq 5 ] || die_usage ;; blocked) [ $# -eq 4 ] || die_usage ;; *) die_usage ;; esac
    cmd_tick "$@" ;;
  plan-check) [ $# -eq 1 ] || die_usage; cmd_plan_check "$1" ;;
  diagnostics) [ $# -ge 1 ] && [ $# -le 2 ] || die_usage; cmd_diagnostics "$@" ;;
  exec) [ $# -ge 3 ] && [ "$2" = "--" ] || die_usage; rd="$1"; shift 2; cmd_exec "$rd" "$@" ;;
  *) die_usage ;;
esac
