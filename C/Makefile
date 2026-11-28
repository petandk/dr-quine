CC		= cc
CFLAGS	= -Wall -Werror -Wextra
NAMES	= Colleen

all: $(NAMES)

%: %.c
	$(CC) $(CFLAGS) $< -o $@

test-colleen: Colleen
	./Colleen > Colleen_out.c
	diff Colleen.c Colleen_out.c

test: Colleen
	@sh test.sh Colleen

fclean: clean
	rm -f $(NAMES)

clean:
	rm -f Colleen_out.c

re: fclean all

.PHONY: all clean fclean re test-colleen test
