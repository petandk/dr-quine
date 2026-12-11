#!/bin/sh
#
# Shared helpers, meant to be sourced (". utils.sh") at the top of every test script.

GREEN='\033[32m'
RED='\033[31m'
VIOLET='\033[35m'
YELLOW='\033[33m'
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

# ---- skip checks: is there anything to test for this language? ----

# extension <lang>: source file extension of a language (c, s or rs)
extension()
{
	case "$1" in
		C) echo c ;;
		ASM) echo s ;;
		RUST) echo rs ;;
	esac
}

# skip_reason <lang> <program>: print why <program> can't be tested in <lang>, nothing if it can
skip_reason()
{
	if [ "$1" = "ASM" ] && [ "$(uname -s)-$(uname -m)" != "Linux-x86_64" ]; then
		echo "needs Linux on x86_64, this is $(uname -s) $(uname -m)"
	elif [ ! -f "$ROOT/$1/$2.$(extension "$1")" ]; then
		echo "no $2.$(extension "$1")"
	fi
}

# skipped <program> <label> <reason>: final SKIPPED line of a program
skipped()
{
	printf "${BOLD}${YELLOW}%s [%s]: SKIPPED${RESET} (%s)\n\n" "$1" "$2" "$3"
}

# ---- ASM analysis (used by Colleen) ----

# asm_report <file>: read a NASM source and print one "key value" line per fact:
#   entry    <name>   the entry point: a global main or _start defined in .text
#   distinct <n>      number of different full-line comments (lines starting with ";")
#   inside   0|1      a comment is in the entry point or in a routine it calls
#   outside  0|1      a comment is outside the entry point routine
#   called   <names>  routines defined in .text that the entry point calls
# A routine is a column-0 label in .text; it runs until the next one or a section change.
# Local labels (.loop) belong to the routine above them.
asm_report()
{
	awk '
	function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t]+$/, "", s); return s }
	/^[ \t]*section[ \t]/ { text = ($2 ~ /^\.text/); cur = ""; next }
	/^[ \t]*global[ \t]/ {
		g = $0; sub(/^[ \t]*global[ \t]+/, "", g)
		n = split(g, a, /[ \t,]+/)
		for (i = 1; i <= n; i++) glob[a[i]] = 1
		next
	}
	/^[ \t]*;/ {
		ncom++
		where[ncom] = cur
		txt = trim(substr($0, index($0, ";") + 1))
		if (!(txt in seen)) { seen[txt] = 1; distinct++ }
		next
	}
	text && /^[A-Za-z_][A-Za-z0-9_]*:/ { cur = $0; sub(/:.*/, "", cur); routine[cur] = 1; next }
	text && cur != "" && /^[ \t]*call[ \t]/ { calls[cur, $2] = 1 }
	END {
		entry = ""
		if (("main" in routine) && ("main" in glob)) entry = "main"
		else if (("_start" in routine) && ("_start" in glob)) entry = "_start"
		list = ""
		for (r in routine)
			if (r != entry && ((entry, r) in calls)) { iscalled[r] = 1; list = list " " r }
		inside = 0; outside = 0
		for (i = 1; i <= ncom; i++) {
			if (entry != "" && (where[i] == entry || (where[i] in iscalled))) inside = 1
			if (where[i] != entry) outside = 1
		}
		print "entry " entry
		print "distinct " distinct + 0
		print "inside " inside
		print "outside " outside
		print "called" list
	}' "$1"
}

# fact <report> <key>: value of <key> in an asm_report output
fact()
{
	printf '%s\n' "$1" | sed -n "s/^$2 *//p"
}
