#!/bin/sh

. "$(dirname "$0")/utils.sh"

PROGRAM=Sully

# check <label> <dir> <extension>: run ./Sully in <dir> and verify the generated chain
# The generated files stay in <dir> so they can be inspected ("make clean" removes them)
check()
{
	label="$1"
	dir="$2"
	ext="$3"
	rc=0

	(
		cd "$dir" || exit 1
		# remove leftovers so an old run can't make this one pass
		rm -f Sully_*
		./Sully > /dev/null
	)
	expect_ok "Sully runs" $? || rc=1

	if [ "$ext" = "c" ]; then
		grep -q -E 'i = 5;' "$dir/Sully.$ext"
	elif [ "$ext" = "s" ]; then
		grep -q -E '%define I 5$' "$dir/Sully.$ext"
	elif [ "$ext" = "rs" ]; then
		grep -q -E 'i = 5;' "$dir/Sully.$ext"
	fi
	expect_ok "starts at 5" $? || rc=1

	missing=0
	for k in 0 1 2 3 4; do
		[ -f "$dir/Sully_$k.$ext" ] || missing=1
	done
	expect_ok "Sully_4 to Sully_0 generated" $missing || rc=1

	[ ! -f "$dir/Sully_-1.$ext" ]
	expect_ok "stops at Sully_0 (no Sully_-1)" $? || rc=1

	differs=0
	only_digits_differ "$dir/Sully.$ext" "$dir/Sully_0.$ext" || differs=1
	for k in 4 3 2 1; do
		only_digits_differ "$dir/Sully_$k.$ext" "$dir/Sully_$((k - 1)).$ext" || differs=1
	done
	expect_ok "each file differs from the next only by the integer" $differs || rc=1

	summary Sully "$label" $rc
}

. "$(dirname "$0")/testRunner.sh"
