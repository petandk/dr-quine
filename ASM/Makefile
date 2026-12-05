COMPILER = nasm
LINKER	= gcc
#NAMES	= Colleen Grace Sully
NAMES = Colleen Grace

GREEN	= \033[32m
CYAN	= \033[36m
VIOLET	= \033[35m
RESET	= \033[0m

TAG	= [ASM]

all: $(NAMES)
	@:
%: %.s
	$(COMPILER) -f elf64 $< -o $@.o && $(LINKER) $@.o -o $@

test-colleen: Colleen
	@sh ../tests/testColleen.sh ASM

test-grace: Grace
	@sh ../tests/testGrace.sh ASM

#test-sully: Sully
#	@sh ../tests/testSully.sh ASM

#test: test-colleen test-grace test-sully
test: test-colleen test-grace

clean:
	@rm -fv Colleen_out.s Grace_kid.s $(NAMES:=.o)
#	@rm -fv Colleen_out.s Grace_kid.s Sully_*
	@printf "$(CYAN)🧹 $(TAG) Generated files removed$(RESET)\n"

fclean: clean
	@rm -fv $(NAMES)
	@printf "$(GREEN)✨ $(TAG) All cleared$(RESET)\n"

re: fclean
	@printf "$(VIOLET)🔁 $(TAG) Rebuilding...$(RESET)\n"
	@$(MAKE) all

.PHONY: all clean fclean re test-colleen test-grace test-sully test
