#!/bin/sh

. "$(dirname "$0")/utils.sh"

PROGRAM=Colleen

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
		# compare the output straight from the pipe: no Colleen_out file is left behind
		./Colleen | diff "Colleen.$ext" - > /dev/null
	)
	expect_ok "output identical to the source" $? || rc=1

	if [ "$ext" = "c" ]; then
		expect_min "functions (main + another one)" 2 "$(grep -c -E "$FUNC_RE" "$src")" || rc=1
		# a comment line starts with /* or // (both are valid C); identical lines count once
		expect_min "different comments" 2 "$(grep -E '^[[:space:]]*(/\*|//)' "$src" | sed -E 's/^[[:space:]]*//' | sort -u | wc -l)" || rc=1
		awk '/^[A-Za-z_].*main *\(/ {m=1; next} m && /^[ \t]+(\/\*|\/\/)/ {f=1} END {exit !f}' "$src"
		expect_ok "one comment inside main" $? || rc=1
		grep -q -E '^(/\*|//)' "$src"
		expect_ok "one comment outside the program" $? || rc=1
		called=1
		for name in $(grep -E "$FUNC_RE" "$src" | sed -E 's/.*[ *]([A-Za-z_][A-Za-z0-9_]*) ?\(.*/\1/' | grep -v '^main$'); do
			awk -v n="$name" '/^[A-Za-z_].*main *\(/ {m=1; next} m && $0 ~ "^[ \t]+" n " *\\(.*\\);" {f=1} END {exit !f}' "$src" && called=0
		done
		expect_ok "main calls the other function" $called || rc=1
	elif [ "$ext" = "s" ]; then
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
	elif [ "$ext" = "rs" ]; then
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
	fi

	summary Colleen "$label" $rc
}

. "$(dirname "$0")/testRunner.sh"
