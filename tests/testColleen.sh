#!/bin/sh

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

# check <label> <dir> <extension>: run ./Colleen in <dir>, compare its output with its source
# and check the constraints of the subject
check()
{
	label="$1"
	dir="$2"
	ext="$3"
	src="$dir/Colleen.$ext"
	rc=0

	(
		cd "$dir" || exit 1
		./Colleen > "Colleen_out.$ext" && diff "Colleen.$ext" "Colleen_out.$ext" > /dev/null
	)
	expect_ok "output identical to the source" $? || rc=1

	if [ "$ext" = "rs" ]; then
		expect_min "functions (main + another one)" 2 "$(grep -c -E '^[[:space:]]*(pub )?fn ' "$src")" || rc=1
		expect_min "comment(s)" 2 "$(grep -c -E '^[[:space:]]*//' "$src")" || rc=1
		awk '/^fn main *\(/ {m=1; next} m && /^[ \t]+\/\// {f=1} END {exit !f}' "$src"
		expect_ok "one comment inside main" $? || rc=1
		grep -q -E '^//' "$src"
		expect_ok "one comment outside the program" $? || rc=1
		called=1
		for name in $(grep -E '^(pub )?fn ' "$src" | sed -E 's/^(pub )?fn ([A-Za-z_][A-Za-z0-9_]*).*/\2/' | grep -v '^main$'); do
			awk -v n="$name" '/^fn main *\(/ {m=1; next} m && $0 ~ "^[ \t]+" n " *\\(.*\\);" {f=1} END {exit !f}' "$src" && called=0
		done
		expect_ok "main calls the other function" $called || rc=1
	elif [ "$ext" = "c" ]; then
		expect_min "functions (main + another one)" 2 "$(grep -c -E "$FUNC_RE" "$src")" || rc=1
		expect_min "comment(s)" 2 "$(grep -c -E '^[[:space:]]*/\*' "$src")" || rc=1
		awk '/^[A-Za-z_].*main *\(/ {m=1; next} m && /^[ \t]+\/\*/ {f=1} END {exit !f}' "$src"
		expect_ok "one comment inside main" $? || rc=1
		grep -q -E '^/\*' "$src"
		expect_ok "one comment outside the program" $? || rc=1
		called=1
		for name in $(grep -E "$FUNC_RE" "$src" | sed -E 's/.*[ *]([A-Za-z_][A-Za-z0-9_]*) ?\(.*/\1/' | grep -v '^main$'); do
			awk -v n="$name" '/^[A-Za-z_].*main *\(/ {m=1; next} m && $0 ~ "^[ \t]+" n " *\\(.*\\);" {f=1} END {exit !f}' "$src" && called=0
		done
		expect_ok "main calls the other function" $called || rc=1
	else
		report="$(asm_report "$src")"
		entry="$(fact "$report" entry)"
		[ -n "$entry" ]
		expect_ok "clear entry point (global main or _start): ${entry:-none}" $? || rc=1
		expect_min "different comments" 2 "$(fact "$report" distinct)" || rc=1
		[ "$(fact "$report" inside)" -eq 1 ]
		expect_ok "one comment in the entry point or a routine it calls" $? || rc=1
		[ "$(fact "$report" outside)" -eq 1 ]
		expect_ok "one comment outside the entry point routine" $? || rc=1
		called="$(fact "$report" called)"
		[ -n "$called" ]
		expect_ok "entry point calls another routine: ${called:-none}" $? || rc=1
	fi

	summary Colleen "$label" $rc
}

. "$(dirname "$0")/testRunner.sh"
