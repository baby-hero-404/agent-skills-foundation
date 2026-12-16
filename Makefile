# Checks for the whole repository. Spec: docs/openspecs/repository-foundation/spec.md
SKILLS_REF ?= .tools/agentskills/skills-ref/.venv/bin/skills-ref
# Where skills live is defined once, in isolate.sh (the `layout` command).
SKILL_DIRS := $(sort $(addsuffix /,$(shell bash skills/skill-evaluator/scripts/isolate.sh layout . | awk '$$1=="skill"{print $$3}')))
TESTS := $(sort $(shell [ -d tests ] && find tests -name '*.test.sh') $(wildcard examples/*/*.test.sh))
# The evaluation temp folder is named once, in lib.sh (AGENTS.md rule 9).
EVAL_TMP := $(shell sed -n 's/^EVAL_TMP_DIR=//p' scripts/skill-evaluation/lib.sh | head -n1)
OUT ?= $(EVAL_TMP)/smoke
AICLI_TAG := $(shell sed -n 's/^tag=//p' scripts/skill-evaluation/aicli.pin | head -n1)
AICLI_CACHED := $(HOME)/.cache/asf-eval/aicli-$(AICLI_TAG)/bin/aicli-run
AICLI_RUN ?= $(if $(wildcard $(AICLI_CACHED)),$(AICLI_CACHED),)

.PHONY: help verify verify-fast validate copies pins catalog tool-catalog file-size test eval-smoke eval-clean

help: ## List targets (verify never runs LLM evaluations)
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F ':.*## ' '{ printf "  %-12s %s\n", $$1, $$2 }'

verify: validate copies pins catalog tool-catalog file-size test ## Everything (no LLM evals): validate skills, shared copies, pack pins, catalogs, file sizes, all tests

verify-fast: validate copies pins catalog tool-catalog file-size ## Only validate, shared copies, pack pins, catalogs, and file sizes (for Markdown-only changes)

validate: ## skills-ref validate every skill (skill-standard B6) and check skill layout (B8, E9, E12, E15) and relative Markdown links
	@echo "== validate"
	@[ -x "$(SKILLS_REF)" ] || { echo "skills-ref not found at $(SKILLS_REF)."; \
	  echo "Install it as in core/standards/skill-standard.md, section 'Using skills-ref'."; exit 1; }
	@for d in $(SKILL_DIRS); do "$(SKILLS_REF)" validate "$$d" >/dev/null || { echo "invalid: $$d"; "$(SKILLS_REF)" validate "$$d"; exit 1; }; done
	@echo "$(words $(SKILL_DIRS)) skills valid (skills/, extensions/*/skills/, examples/*/skills/ and packs/*/*/)"
	@bash scripts/check-skill-layout.sh .
	@bash scripts/check-doc-links.sh .

copies: ## Shared copies of scripts and references are identical (skill-standard B7)
	@echo "== copies"
	@bash scripts/check-copies.sh .

pins: ## Pinned published skills match packs/*/pins.md (published-skills D2)
	@echo "== pins"
	@bash scripts/check-pins.sh .

catalog: ## docs/catalog.md and packs/*/README.md: one row per skill with the version in SKILL.md; each PASS links a report of that version
	@echo "== catalog"
	@bash scripts/check-catalog.sh .

tool-catalog: ## scripts/tools/catalog.json: format, checksums, privacy evidence (D28), and references to tools, skills and profiles
	@echo "== tool-catalog"
	@python3 -I -B scripts/tools/tools.py check-catalog

file-size: ## No *.md, *.sh, *.py or *.json over 512 KiB (a block repeated by a scripted edit)
	@echo "== file-size"
	@bash scripts/check-file-size.sh .

test: ## Run every *.test.sh
	@echo "== test"
	@for t in $(TESTS); do out="$$(bash "$$t" </dev/null 2>&1)" || { echo "failed: $$t"; echo "$$out"; exit 1; }; echo "$$out" | tail -1; done

eval-smoke: ## Offline Docker smoke test (OUT defaults to <evaluation temp folder>/smoke, auto-detects cached aicli-run; requires IMAGE=<image>)
	@[ -n "$(IMAGE)" ] || { echo "usage: make eval-smoke IMAGE=<image> [OUT=$(EVAL_TMP)/smoke] [AICLI_RUN=<path>] [SMOKE_ARGS=<extra smoke.sh arguments, e.g. --live ...>]" >&2; exit 64; }
	@bash scripts/skill-evaluation/smoke.sh --out "$(OUT)" --image "$(IMAGE)" $(if $(AICLI_RUN),--aicli-run "$(AICLI_RUN)") $(SMOKE_ARGS)

eval-clean: ## Remove the temporary evaluation folder (see lib.sh) and its artifacts, then prune leftover git worktrees
	@bash scripts/skill-evaluation/finish-run.sh all
