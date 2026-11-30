#!/bin/sh

# check <label> <dir> <extension>: run ./Sully in <dir> and verify the generated chain
# The generated files stay in <dir> so they can be inspected ("make clean" removes them)
check()
{
	label="$1"
	dir="$2"
	ext="$3"

	(
		cd "$dir" || exit 1
		# remove leftovers so an old run can't make this one pass
		rm -f Sully_*
		./Sully > /dev/null || exit 1
		for k in 0 1 2 3 4; do
			[ -f "Sully_$k.$ext" ] || exit 1
		done
		# the source and Sully_0 differ only by the integer (one line changed)
		[ "$(diff "Sully.$ext" "Sully_0.$ext" | grep -c '^<')" -eq 1 ] || exit 1
		# two consecutive generations differ only by the integer too
		[ "$(diff "Sully_3.$ext" "Sully_2.$ext" | grep -c '^<')" -eq 1 ] || exit 1
	)
	if [ $? -eq 0 ]; then
		printf "${GREEN}Sully [%s]: OK${RESET}\n" "$label"
	else
		printf "${RED}Sully [%s]: KO${RESET}\n" "$label"
		return 1
	fi
}

. "$(dirname "$0")/testRunner.sh"
