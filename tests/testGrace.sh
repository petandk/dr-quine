#!/bin/sh

# check <label> <dir> <extension>: run ./Grace in <dir> and diff the generated kid with its own source
check()
{
	label="$1"
	dir="$2"
	ext="$3"

	(
		cd "$dir" || exit 1
		rm -f "Grace_kid.$ext"
		./Grace && diff "Grace.$ext" "Grace_kid.$ext" > /dev/null
	)
	if [ $? -eq 0 ]; then
		printf "${GREEN}Grace [%s]: OK${RESET}\n" "$label"
	else
		printf "${RED}Grace [%s]: KO${RESET}\n" "$label"
		return 1
	fi
}

. "$(dirname "$0")/testRunner.sh"
