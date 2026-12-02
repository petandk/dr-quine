CC		= cc
CFLAGS	= -Wall -Werror -Wextra
NAMES	= Colleen Grace Sully

GREEN	= \033[32m
CYAN	= \033[36m
VIOLET	= \033[35m
RESET	= \033[0m

all: $(NAMES)

%: %.c
	$(CC) $(CFLAGS) $< -o $@

test-colleen: Colleen
	@sh ../tests/testColleen.sh C

test-grace: Grace
	@sh ../tests/testGrace.sh C

test-sully: Sully
	@sh ../tests/testSully.sh C

test: test-colleen test-grace test-sully

clean:
	@rm -fv Colleen_out.c Grace_kid.c Sully_*
	@printf "$(CYAN)🧹 Generated files removed$(RESET)\n"

fclean: clean
	@rm -fv $(NAMES)
	@printf "$(GREEN)✨ All cleared$(RESET)\n"

re: fclean
	@printf "$(VIOLET)🔁 Rebuilding...$(RESET)\n"
	@$(MAKE) all

.PHONY: all clean fclean re test-colleen test-grace test-sully test
