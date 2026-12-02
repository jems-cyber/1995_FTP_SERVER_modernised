# Makefile racine, hiérarchie comme demandé (le global était moche ok)
# (la flemme de faire des dépendances croisées entre les deux, make all marche dans l'ordre)

all:
	mkdir -p obj bin lib
	$(MAKE) -C src/biblio
	$(MAKE) -C src/cmd

clean:
	$(MAKE) -C src/biblio clean
	$(MAKE) -C src/cmd clean

fclean: clean
	rm -rf obj bin lib

re: fclean all

.PHONY: all clean fclean re
