.DEFAULT_GOAL := check

NODE_IMAGE := node:26.15.1
SHELLCHECK_IMAGE := koalaman/shellcheck:v0.12.0
CHECK_IMAGE := dotfiles-check:local

export NODE_IMAGE SHELLCHECK_IMAGE CHECK_IMAGE
export CHECK_CPUS CHECK_MEMORY CHECK_NOFILE CHECK_TIMEOUT_SECONDS
export CHECK_SCRATCH_SIZE CHECK_WORK_SIZE CHECK_TMP_SIZE

.PHONY: check lint

check lint:
	@./tests/container/check-stock $@
