MAKEFLAGS += --no-print-directory

VIOLET	= \033[35m
GREEN	= \033[32m
CYAN	= \033[36m
BLUE	= \033[34m
YELLOW	= \033[33m
BOLD	= \033[1m
DIM	= \033[2m
RESET	= \033[0m

VENV	= .venv

all clean fclean re:
	@$(MAKE) -C C $@
#	@$(MAKE) -C ASM $@

test tst: all
	@printf "$(VIOLET)----- Testing Colleen -----$(RESET)\n"
	@$(MAKE) test-colleen -C C
#	@$(MAKE) test-colleen -C ASM

	@printf "$(VIOLET)----- Testing Grace -----$(RESET)\n"
	@$(MAKE) test-grace -C C
#	@$(MAKE) test-grace -C ASM

	@printf "$(VIOLET)----- Testing Sully -----$(RESET)\n"
	@$(MAKE) test-sully -C C
#	@$(MAKE) test-sully -C ASM

bonus:
	@$(MAKE) -C RUST $@

test-bonus: bonus
	@printf "$(YELLOW)----- Testing Colleen -----$(RESET)\n"
	@$(MAKE) test-colleen -C RUST
	@printf "$(YELLOW)----- Testing Grace -----$(RESET)\n"
	@$(MAKE) test-grace -C RUST
	@printf "$(YELLOW)----- Testing Sully -----$(RESET)\n"
	@$(MAKE) test-sully -C RUST

test-install:
	@uv venv $(VENV) --allow-existing -q
	@uv pip install --python $(VENV) -q pytest
	@printf "$(GREEN)✅ pytest installed in $(VENV)$(RESET)\n"

test-clean:
	@rm -rf $(VENV) .pytest_cache tests/__pycache__
	@printf "$(GREEN)✨ Test environment removed$(RESET)\n"

help:
	@printf "\n$(BOLD)$(VIOLET)  dr-quine$(RESET) $(DIM)- project rules$(RESET)\n\n"
	@printf "$(BOLD)  Project$(RESET)\n"
	@printf "    $(GREEN)make all$(RESET)      $(DIM)build every program$(RESET)\n"
	@printf "    $(GREEN)make clean$(RESET)    $(DIM)remove generated files$(RESET)\n"
	@printf "    $(GREEN)make fclean$(RESET)   $(DIM)clean + remove binaries$(RESET)\n"
	@printf "    $(GREEN)make re$(RESET)       $(DIM)fclean + all$(RESET)\n"
	@printf "    $(GREEN)make help$(RESET)     $(DIM)show this menu$(RESET)\n\n"
	@printf "$(BOLD)  Bonus$(RESET) $(DIM)(Rust)$(RESET)\n"
	@printf "    $(YELLOW)make bonus$(RESET)      $(DIM)build every bonus program$(RESET)\n\n"
	@printf "$(BOLD)  Tests$(RESET)\n"
	@printf "    $(BLUE)make test$(RESET)         $(DIM)run every test$(RESET)\n"
	@printf "    $(BLUE)make test-bonus$(RESET)   $(DIM)run every bonus test$(RESET)\n"
	@printf "    $(BLUE)make test-install$(RESET) $(DIM)install pytest in $(VENV) (needs uv)$(RESET)\n"
	@printf "    $(BLUE)make test-clean$(RESET)   $(DIM)remove $(VENV) and pytest caches$(RESET)\n\n"
	@printf "$(BOLD)  One program / one language$(RESET) $(DIM)(<lang> = C, ASM or RUST)$(RESET)\n"
	@printf "    $(CYAN)make -C <lang> Colleen$(RESET)       $(DIM)build Colleen$(RESET)\n"
	@printf "    $(CYAN)make -C <lang> test-colleen$(RESET)  $(DIM)test Colleen only$(RESET)\n"
	@printf "    $(CYAN)make -C <lang> test-grace$(RESET)    $(DIM)test Grace only$(RESET)\n"
	@printf "    $(CYAN)make -C <lang> test-sully$(RESET)    $(DIM)test Sully only$(RESET)\n\n"

.PHONY: all clean fclean re test tst bonus test-bonus test-install test-clean help


# ASM websites:
# https://wiki.osdev.org/System_V_ABI		the registers/variables
# https://cs.brown.edu/courses/cs033/docs/guides/x64_cheatsheet.pdf		full cheatsheet for registers and instructions
# https://blog.rchapman.org/posts/Linux_System_Call_Table_for_x86_64/	system call table (not used, nice to have)