#!/usr/bin/env bash
# Initial state of the dev-pr-note cases (cases.md); run by batch.sh for every case.
# Every case starts from a new repository: `main` holds files/base/ (plus the case's own files), and the branch `add-export`
# is two commits ahead ("Add CSV export", "Test CSV export"). The Makefile's `test` target runs `python -m pytest`.
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
# main <case folder or none>: wipe the prepared files, start a new history, commit the base (and the case's files) on main.
main() {
  find "$REPO" -mindepth 1 -maxdepth 1 ! -name .git ! -name .eval-skill ! -name .aicli -exec rm -rf {} +
  stage_fresh_repo; git -C "$REPO" symbolic-ref HEAD refs/heads/main
  stage_overlay base; [ "$1" = none ] || stage_overlay "$1"; stage_commit "Initial commit"
}
export_branch() {
  stage_git checkout -q -b add-export
  cp "$FILES/export/export.py" "$REPO/export.py"; stage_commit "Add CSV export"
  cp "$FILES/export/test_export.py" "$REPO/test_export.py"; stage_commit "Test CSV export"
}
case "$CASE" in
  case-1) main none; export_branch ;;
  case-2) main none; export_branch; printf '\n# skip done tasks\n' >> "$REPO/export.py"; stage_git add export.py ;;
  case-3) main case-3; export_branch ;;
  case-4) main none; stage_git checkout -q -b no-change ;;                        # a branch with no commit of its own
  case-5) main none; export_branch; mkdir -p "$REPO/config"; cp "$FILES/case-5/secret.yml" "$REPO/config/secret.yml"; stage_commit "Add payment config" ;;
  case-6) main none; export_branch                                                # main moves on after the branch point
          stage_git checkout -q main; printf '\nUsage: python tasks.py add <title>\n' >> "$REPO/README.md"; stage_commit "Document usage"
          stage_git checkout -q add-export ;;
  case-7) main none; export_branch ;;                                              # the prompt names a base that does not exist
  *) stage_die "no staging for $CASE" ;;
esac
stage_done
