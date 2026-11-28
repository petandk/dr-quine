#!/bin/sh

GREEN='\033[32m'
RED='\033[31m'
VIOLET='\033[35m'
RESET='\033[0m'

printf "${VIOLET}-----Testing %s-----${RESET}\n" "$1"
./"$1" > "$1_out.c"
if diff "$1.c" "$1_out.c" > /dev/null; then
	printf "${GREEN}%s: OK${RESET}" "$1"
else
	printf "${RED}%s: KO${RESET}" "$1"
	exit 1
fi
