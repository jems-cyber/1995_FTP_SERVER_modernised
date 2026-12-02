CC = gcc
CFLAGS = -Wall -Wextra -I../../include

all: ../../bin/actsrv ../../bin/ftpcd liens

../../bin/actsrv: ../../obj/actsrv.o ../../lib/libcomlib.a
	$(CC) $(CFLAGS) -o $@ $< -L../../lib -lcomlib

../../bin/ftpcd: ../../obj/ftp_cmd.o ../../lib/libcomlib.a
	$(CC) $(CFLAGS) -o $@ $< -L../../lib -lcomlib

# l'executable unique, ftpls et ftpcat sont juste des liens symboliques (argv[0])
liens:
	ln -sf ftpcd ../../bin/ftpls
	ln -sf ftpcd ../../bin/ftpcat

../../obj/%.o: %.c
	$(CC) $(CFLAGS) -c $< -o $@

clean:
	rm -f ../../obj/actsrv.o ../../obj/ftp_cmd.o

fclean: clean
	rm -f ../../bin/actsrv ../../bin/ftpcd
