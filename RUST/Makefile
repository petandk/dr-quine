RC		= rustc
RFLAGS	= -D warnings
NAMES	= Colleen Grace Sully

GREEN	= \033[32m
CYAN	= \033[36m
VIOLET	= \033[35m
RESET	= \033[0m

TAG	= [RUST]

all bonus: $(NAMES)
	@:

%: %.rs
	$(RC) $(RFLAGS) $< -o $@

test-colleen: Colleen
	@sh ../tests/testColleen.sh RUST

test-grace: Grace
	@sh ../tests/testGrace.sh RUST

test-sully: Sully
	@sh ../tests/testSully.sh RUST

test: test-colleen test-grace test-sully

clean:
	@rm -fv Colleen_out.rs Grace_kid.rs Sully_*
	@printf "$(CYAN)🧹 $(TAG) Generated files removed$(RESET)\n"

fclean: clean
	@rm -fv $(NAMES)
	@printf "$(GREEN)✨ $(TAG) All cleared$(RESET)\n"

re: fclean
	@printf "$(VIOLET)🔁 $(TAG) Rebuilding...$(RESET)\n"
	@$(MAKE) all

.PHONY: all bonus clean fclean re test-colleen test-grace test-sully test
