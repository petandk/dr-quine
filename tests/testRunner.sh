#!/bin/sh
#
# Shared runner, meant to be sourced (". testRunner.sh") at the END of a test script.
# The calling script must, BEFORE sourcing this file:
#   - source utils.sh
#   - set PROGRAM to the program it tests (Colleen, Grace or Sully)
#   - define check <label> <dir> <extension>   returns 0 on success, non-zero on failure
# Usage of the calling script: testX.sh <C|ASM|RUST>   (the language is required)

case "$1" in
	C|ASM|RUST)
		;;
	"")
		printf "${RED}Missing language (use C, ASM or RUST)${RESET}\n"
		exit 2
		;;
	*)
		printf "${RED}Unknown language: %s (use C, ASM or RUST)${RESET}\n" "$1"
		exit 2
		;;
esac

# nothing to test (wrong machine for ASM, or no source yet): say so and succeed
reason="$(skip_reason "$1" "$PROGRAM")"
if [ -n "$reason" ]; then
	skipped "$PROGRAM" "$1" "$reason"
	exit 0
fi

check "$1" "$ROOT/$1" "$(extension "$1")"
