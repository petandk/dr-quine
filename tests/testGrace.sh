#!/bin/sh

. "$(dirname "$0")/utils.sh"

PROGRAM=Grace

# check <label> <dir> <extension>: run ./Grace in <dir>, compare Grace_kid with its source
# and check the constraints of the subject
check()
{
	label="$1"
	dir="$2"
	ext="$3"
	src="$dir/Grace.$ext"
	rc=0

	(
		cd "$dir" || exit 1
		rm -f "Grace_kid.$ext"
		./Grace && diff "Grace.$ext" "Grace_kid.$ext" > /dev/null
	)
	expect_ok "Grace_kid.$ext identical to the source" $? || rc=1

	if [ "$ext" = "c" ]; then
		expect_count "#define" 3 "$(grep -c -E '^[[:space:]]*#[[:space:]]*define' "$src")" || rc=1
		expect_count "comment" 1 "$(grep -c -E '^[[:space:]]*(/\*|//)' "$src")" || rc=1
		expect_count "functions declared" 0 "$(grep -c -E "$FUNC_RE" "$src")" || rc=1
		last="$(grep -v '^[[:space:]]*$' "$src" | tail -1)"
		name="$(printf '%s' "$last" | sed -E 's/^([A-Za-z_][A-Za-z0-9_]*).*/\1/')"
		grep -q -E "^#[[:space:]]*define[[:space:]]+$name([[:space:](]|$)" "$src"
		expect_ok "runs by calling a macro ($name)" $? || rc=1
	elif [ "$ext" = "s" ]; then
		expect_count "macros" 3 "$(grep -c -E '^[[:space:]]*%(define|macro)[[:space:]]' "$src")" || rc=1
		# drop "..." strings first: the CODE string contains a copy of the comment and the calls
		code="$(sed 's/"[^"]*"//g' "$src")"
		expect_count "comment" 1 "$(printf '%s\n' "$code" | grep -c ';')" || rc=1
		# a call to anything not declared extern is a routine of our own
		own="$(printf '%s\n' "$code" | awk '
			$1 == "extern" { for (i = 2; i <= NF; i++) { gsub(/,/, "", $i); ext[$i] = 1 } }
			$1 == "call" { calls[++n] = $2 }
			END { for (i = 1; i <= n; i++) if (!(calls[i] in ext)) print calls[i] }')"
		[ -z "$own" ]
		expect_ok "no extra routines (only calls to extern functions)${own:+: calls }$(printf '%s' "$own" | tr '\n' ' ')" $? || rc=1
	elif [ "$ext" = "rs" ]; then
		expect_count "macro_rules!" 3 "$(grep -c -E '^[[:space:]]*macro_rules!' "$src")" || rc=1
		expect_count "comment" 1 "$(grep -c -E '^[[:space:]]*//' "$src")" || rc=1
		expect_count "functions declared at column 0" 0 "$(grep -c -E '^(pub )?fn ' "$src")" || rc=1
		last="$(grep -v '^[[:space:]]*$' "$src" | tail -1)"
		name="$(printf '%s' "$last" | sed -E 's/^([A-Za-z_][A-Za-z0-9_]*)!.*/\1/')"
		grep -q -E "^[[:space:]]*macro_rules![[:space:]]+$name([[:space:]{(]|$)" "$src"
		expect_ok "runs by calling a macro ($name!)" $? || rc=1
	fi

	summary Grace "$label" $rc
}

. "$(dirname "$0")/testRunner.sh"
