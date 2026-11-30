#!/bin/sh
#
# Shared runner, meant to be sourced (". testRunner.sh") by a test script.
# The calling script must define check() BEFORE sourcing this file:
#   check <label> <dir> <extension>   returns 0 on success, non-zero on failure
# Usage of the calling script: testX.sh [C|ASM]   (no argument = both)

GREEN='\033[32m'
RED='\033[31m'
VIOLET='\033[35m'
RESET='\033[0m'

# $0 is the caller's path, so ROOT is the project root wherever it is run from
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

test_c()
{
	check C "$ROOT/C" c
}

test_asm()
{
	check ASM "$ROOT/ASM" s
}

case "$1" in
	C)
		test_c
		;;
	ASM)
		test_asm
		;;
	"")
		status=0
		test_c || status=1
		test_asm || status=1
		exit $status
		;;
	*)
		printf "${RED}Unknown language: %s (use C or ASM)${RESET}\n" "$1"
		exit 2
		;;
esac
