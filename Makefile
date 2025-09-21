miniC: main.c lex.yy.c miniC.tab.c miniC.tab.h listasimbolos.c listasimbolos.h listacodigo.c listacodigo.h
	gcc main.c lex.yy.c miniC.tab.c listasimbolos.c listacodigo.c -lfl -o miniC

lex.yy.c: miniC.l miniC.tab.h
	flex miniC.l

miniC.tab.c miniC.tab.h: miniC.y
	bison -d -v miniC.y

clear:
	rm -f miniC lex.yy.c miniC.tab.c miniC.tab.h


# HAY QUE DOCUMENTAR EL WARNING QUE SALE QUE ES POR EL IF ELSE
