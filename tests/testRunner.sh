#!/bin/sh
#
# Shared runner, meant to be sourced (". testRunner.sh") by a test script.
# The calling script must define check() BEFORE sourcing this file:
#   check <label> <dir> <extension>   returns 0 on success, non-zero on failure
# Usage of the calling script: testX.sh <C|ASM|RUST>   (the language is required)

GREEN='\033[32m'
RED='\033[31m'
VIOLET='\033[35m'
BOLD='\033[1m'
RESET='\033[0m'

# $0 is the caller's path, so ROOT is the project root wherever it is run from
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

# ---- reporting helpers (each returns 0 on pass, 1 on fail) ----

pass()
{
	printf "  ${GREEN}✔${RESET} %s\n" "$1"
}

fail()
{
	printf "  ${RED}✘${RESET} %s\n" "$1"
}

# expect_ok <description> <status>: pass when <status> is 0
expect_ok()
{
	if [ "$2" -eq 0 ]; then
		pass "$1"
	else
		fail "$1"
		return 1
	fi
}

# expect_count <label> <expected> <actual>: pass when both numbers are equal
expect_count()
{
	if [ "$3" -eq "$2" ]; then
		pass "$3 $1"
	else
		fail "$3 $1 (expected $2)"
		return 1
	fi
}

# expect_min <label> <minimum> <actual>: pass when <actual> is at least <minimum>
expect_min()
{
	if [ "$3" -ge "$2" ]; then
		pass "$3 $1"
	else
		fail "$3 $1 (expected at least $2)"
		return 1
	fi
}

# only_digits_differ <fileA> <fileB>: exactly one line differs, and only by its digits
only_digits_differ()
{
	[ "$(diff "$1" "$2" | grep -c '^<')" -eq 1 ] || return 1
	left="$(diff "$1" "$2" | grep '^<' | sed 's/^< //; s/[0-9]//g')"
	right="$(diff "$1" "$2" | grep '^>' | sed 's/^> //; s/[0-9]//g')"
	[ "$left" = "$right" ]
}

# summary <program> <label> <status>: final OK/KO line of a program
summary()
{
	if [ "$3" -eq 0 ]; then
		printf "${BOLD}${GREEN}%s [%s]: OK${RESET}\n\n" "$1" "$2"
	else
		printf "${BOLD}${RED}%s [%s]: KO${RESET}\n\n" "$1" "$2"
		return 1
	fi
}

# a C function definition starts at column 0 and ends with ")" (no ";")
FUNC_RE='^[A-Za-z_][A-Za-z0-9_ *]*[ *][A-Za-z_][A-Za-z0-9_]* ?\(.*\) *$'

test_c()
{
	check C "$ROOT/C" c
}

test_asm()
{
	check ASM "$ROOT/ASM" s
}

test_rust()
{
	check RUST "$ROOT/RUST" rs
}

case "$1" in
	C)
		test_c
		;;
	ASM)
		test_asm
		;;
	RUST)
		test_rust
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
