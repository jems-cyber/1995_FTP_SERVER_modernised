CC = gcc
CFLAGS = -Wall -Wextra -I../../include

# ptin je sais pas si il fallait une .a par biblio ou pas, je fourre comlib et scklib
# dans la même pour l'instant, on verra si le prof râle

all: ../../lib/libcomlib.a

../../lib/libcomlib.a: ../../obj/comlib.o ../../obj/scklib.o
	ar rcs $@ $^

../../obj/%.o: %.c
	$(CC) $(CFLAGS) -c $< -o $@

clean:
	rm -f ../../obj/comlib.o ../../obj/scklib.o

fclean: clean
	rm -f ../../lib/libcomlib.a
