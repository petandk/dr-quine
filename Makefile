MAKEFLAGS += --no-print-directory

VIOLET	= \033[35m
GREEN	= \033[32m
CYAN	= \033[36m
BLUE	= \033[34m
YELLOW	= \033[33m
BOLD	= \033[1m
DIM	= \033[2m
RESET	= \033[0m

# ASM is x86-64 Linux only: build and test it only on such a machine
OS		:= $(shell uname -s)
ARCH	:= $(shell uname -m)

LANGS	= C
ifeq ($(OS)-$(ARCH),Linux-x86_64)
LANGS	+= ASM
endif

all clean fclean re:
ifneq ($(OS)-$(ARCH),Linux-x86_64)
	@printf "$(DIM)ASM skipped: needs Linux on x86_64 (this is $(OS) $(ARCH))$(RESET)\n"
endif
	@for lang in $(LANGS); do $(MAKE) -C $$lang $@ || exit 1; done

clean: bonus-clean
fclean: bonus-fclean

test tst: all
	@printf "$(VIOLET)----- Testing Colleen -----$(RESET)\n"
	@for lang in $(LANGS); do $(MAKE) test-colleen -C $$lang || exit 1; done

	@printf "$(VIOLET)----- Testing Grace -----$(RESET)\n"
	@for lang in $(LANGS); do $(MAKE) test-grace -C $$lang || exit 1; done

	@printf "$(VIOLET)----- Testing Sully -----$(RESET)\n"
	@for lang in $(LANGS); do $(MAKE) test-sully -C $$lang || exit 1; done

bonus:
	@$(MAKE) -C RUST $@

bonus-test: bonus
	@printf "$(YELLOW)----- Testing Colleen -----$(RESET)\n"
	@$(MAKE) test-colleen -C RUST
	@printf "$(YELLOW)----- Testing Grace -----$(RESET)\n"
	@$(MAKE) test-grace -C RUST
	@printf "$(YELLOW)----- Testing Sully -----$(RESET)\n"
	@$(MAKE) test-sully -C RUST

bonus-clean:
	@$(MAKE) -C RUST clean

bonus-fclean:
	@$(MAKE) -C RUST fclean

bonus-re: bonus-fclean bonus

help:
	@printf "\n$(BOLD)$(VIOLET)  dr-quine$(RESET) $(DIM)- project rules$(RESET)\n\n"
	@printf "$(BOLD)  Project$(RESET)\n"
	@printf "    $(GREEN)make all$(RESET)      $(DIM)build every program$(RESET)\n"
	@printf "    $(GREEN)make clean$(RESET)    $(DIM)remove generated files (bonus too)$(RESET)\n"
	@printf "    $(GREEN)make fclean$(RESET)   $(DIM)clean + remove binaries (bonus too)$(RESET)\n"
	@printf "    $(GREEN)make re$(RESET)       $(DIM)fclean + all (bonus untouched)$(RESET)\n"
	@printf "    $(GREEN)make help$(RESET)     $(DIM)show this menu$(RESET)\n\n"
	@printf "$(BOLD)  Bonus$(RESET) $(DIM)(Rust)$(RESET)\n"
	@printf "    $(YELLOW)make bonus$(RESET)         $(DIM)build every bonus program$(RESET)\n"
	@printf "    $(YELLOW)make bonus-clean$(RESET)   $(DIM)remove bonus generated files$(RESET)\n"
	@printf "    $(YELLOW)make bonus-fclean$(RESET)  $(DIM)bonus-clean + remove bonus binaries$(RESET)\n"
	@printf "    $(YELLOW)make bonus-re$(RESET)      $(DIM)bonus-fclean + bonus$(RESET)\n\n"
	@printf "$(BOLD)  Tests$(RESET)\n"
	@printf "    $(BLUE)make test$(RESET)       $(DIM)run every test$(RESET)\n"
	@printf "    $(BLUE)make bonus-test$(RESET) $(DIM)run every bonus test$(RESET)\n\n"
	@printf "$(BOLD)  One program / one language$(RESET) $(DIM)(<lang> = C, ASM or RUST)$(RESET)\n"
	@printf "    $(CYAN)make -C <lang> Colleen$(RESET)       $(DIM)build Colleen$(RESET)\n"
	@printf "    $(CYAN)make -C <lang> test-colleen$(RESET)  $(DIM)test Colleen only$(RESET)\n"
	@printf "    $(CYAN)make -C <lang> test-grace$(RESET)    $(DIM)test Grace only$(RESET)\n"
	@printf "    $(CYAN)make -C <lang> test-sully$(RESET)    $(DIM)test Sully only$(RESET)\n\n"

.PHONY: all clean fclean re test tst bonus bonus-test bonus-clean bonus-fclean bonus-re help


# ASM websites:
# https://wiki.osdev.org/System_V_ABI		the registers/variables
# https://cs.brown.edu/courses/cs033/docs/guides/x64_cheatsheet.pdf		full cheatsheet for registers and instructions
# https://blog.rchapman.org/posts/Linux_System_Call_Table_for_x86_64/	system call table (not used, nice to have)