# Checks for the whole repository. Spec: docs/openspecs/repository-foundation/spec.md
SKILLS_REF ?= .tools/agentskills/skills-ref/.venv/bin/skills-ref
SKILL_DIRS := $(sort $(dir $(wildcard skills/*/SKILL.md extensions/*/skills/*/SKILL.md examples/*/skills/*/SKILL.md packs/*/*/SKILL.md)))
TESTS := $(sort $(wildcard scripts/*.test.sh skills/*/evals/*.test.sh extensions/*/skills/*/evals/*.test.sh examples/*/skills/*/evals/*.test.sh examples/*/*.test.sh packs/*/evals/*/*.test.sh packs/*/*/evals/*.test.sh scripts/skill-evaluation/*.test.sh)) adapters/tests/adapter.test.sh

.PHONY: help verify verify-fast validate copies pins test

help: ## List targets
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F ':.*## ' '{ printf "  %-12s %s\n", $$1, $$2 }'

verify: validate copies pins test ## Everything: validate skills, shared copies, pack pins, all tests

verify-fast: validate copies pins ## Only validate, shared copies, and pack pins (for Markdown-only changes)

validate: ## skills-ref validate every skill (skill-standard B6)
	@echo "== validate"
	@[ -x "$(SKILLS_REF)" ] || { echo "skills-ref not found at $(SKILLS_REF)."; \
	  echo "Install it as in core/standards/skill-standard.md, section 'Using skills-ref'."; exit 1; }
	@for d in $(SKILL_DIRS); do "$(SKILLS_REF)" validate "$$d" >/dev/null || { echo "invalid: $$d"; "$(SKILLS_REF)" validate "$$d"; exit 1; }; done
	@echo "$(words $(SKILL_DIRS)) skills valid (skills/, extensions/*/skills/, examples/*/skills/ and packs/*/*/)"

copies: ## Shared copies of scripts and references are identical (skill-standard B7)
	@echo "== copies"
	@bash scripts/check-copies.sh .

pins: ## Pinned published skills match packs/*/pins.md (published-skills D2)
	@echo "== pins"
	@bash scripts/check-pins.sh .

test: ## Run every *.test.sh
	@echo "== test"
	@for t in $(TESTS); do out="$$(bash "$$t" 2>&1)" || { echo "failed: $$t"; echo "$$out"; exit 1; }; echo "$$out" | tail -1; done
