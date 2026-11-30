#!/bin/sh

# check <label> <dir> <extension>: run ./Colleen in <dir> and diff its output with its own source
check()
{
	label="$1"
	dir="$2"
	ext="$3"

	(
		cd "$dir" || exit 1
		./Colleen > "Colleen_out.$ext" && diff "Colleen.$ext" "Colleen_out.$ext" > /dev/null
	)
	if [ $? -eq 0 ]; then
		printf "${GREEN}Colleen [%s]: OK${RESET}\n" "$label"
	else
		printf "${RED}Colleen [%s]: KO${RESET}\n" "$label"
		return 1
	fi
}

. "$(dirname "$0")/testRunner.sh"
