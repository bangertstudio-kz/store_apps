SHELL :=/bin/bash -e -o pipefail
PWD   := $(shell pwd)

.DEFAULT_GOAL := all
.PHONY: all
all: ## build pipeline
all: setup format analyze test dartdoc releasedryrun

.PHONY: precommit
precommit: ## validate the branch before commit
precommit: all

.PHONY: ci
ci: ## CI build pipeline
ci: analyze test

.PHONY: git-hooks
git-hooks: ## install git hooks
	@git config --local core.hooksPath .githooks/

.PHONY: help
help:
	@echo 'Usage: make <OPTIONS> ... <TARGETS>'
	@echo ''
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'

.PHONY: setup
setup: ## setup environment
	$(call print-target)
	@fvm dart --disable-analytics
	$(call get)

.PHONY: version
version: ## show current dart version
	$(call print-target)
	@fvm dart --version

.PHONY: get
get: ## get dependencies
	$(call print-target)
	@fvm dart pub get

.PHONY: upgrade
upgrade: get ## upgrade dependencies
	$(call print-target)
	@fvm dart pub get

.PHONY: outdated
outdated: ## check for outdated dependencies
	$(call print-target)
	@fvm dart pub outdated

.PHONY: fix
fix: get ## format and fix code
	$(call print-target)
	@fvm dart format -l 80 lib/ test/ example/
	@fvm dart fix --apply lib/
	@fvm dart fix --apply test/

.PHONY: format
format: fix

.PHONY: fmt
fmt: fix

.PHONY: clean
clean: ## remove files created during build pipeline
	$(call print-target)
	@rm -rf .dart_tool build coverage
	$(call get)

.PHONY: analyze
analyze: get ## check source code for errors and warnings
	$(call print-target)
	@fvm dart format --set-exit-if-changed -l 80 -o none lib/ test/ example/
	@fvm dart analyze --fatal-infos --fatal-warnings lib/ test/ example/

.PHONY: check
check: analyze

.PHONY: lint
lint: analyze

.PHONY: test
test: ## run tests
	$(call print-target)
	@fvm dart test --reporter=compact --timeout=30s

.PHONY: diff
diff: ## git diff
	$(call print-target)
	@git diff --exit-code
	@RES=$$(git status --porcelain) ; if [ -n "$$RES" ]; then echo $$RES && exit 1 ; fi

define print-target
    @printf "Executing target: \033[36m$@\033[0m\n"
endef


.PHONY: dartdoc
dartdoc: ## generate dart documentation
	$(call print-target)
	@rm -rf doc
	@fvm dart doc .

.PHONY: releasedryrun
releasedryrun:
	$(call print-target)
	@fvm dart pub publish -n

