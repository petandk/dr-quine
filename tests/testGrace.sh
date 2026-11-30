#!/bin/sh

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
	else
		expect_count "macros" 3 "$(grep -c -E '^[[:space:]]*%macro' "$src")" || rc=1
	fi

	summary Grace "$label" $rc
}

. "$(dirname "$0")/testRunner.sh"
