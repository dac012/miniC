%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "listasimbolos.h"
#include "listacodigo.h"
int perteneceTablaS(char* id);
void anadeEntrada(char* id, Tipo tipo, int valor);
int esConstante(char* id);
void imprimirTablaS();
void imprimirTablaC(ListaC listac);
char* obtenerReg();
void liberaReg(char* reg);
char* obtenerVariable(char* var);
char* obtenerCadena();
char* obtenerEtiqueta();
char* obtenerEtiquetaDosPuntos(char* var);
int compruebaRangoNum(char* num);
Lista tablaSimb;
Tipo tipo;
int contadorCadenas = 1;
int contadorEtiquetas = 0;
int registros[10] = {0,0,0,0,0,0,0,0,0,0};
int error = 0;
void yyerror();
extern int yylex();
extern int yylineno;
int neg = 0;
%}

%code requires {
#include "listacodigo.h"
}

%union {
char* cadena;
char* entero;					
ListaC codigo;
}

%type <codigo> expression statement statement_list print_item print_list read_list declarations identifier_list asig asig_for;
%token VOID LPAREN RPAREN LLLAVE RLLAVE VAR CONST COMMA ASSIGNOP IF SEMICOLON ELSE WHILE PRINT READ DO FOR
%token <cadena> ID STRING
%token <entero> NUM
%left NOTEQUALOP LESSEROP LESSEREQUALOP GREATEROP GREATEREQUALOP EQUALOP
%left PLUSOP MINUSOP
%left MULOP DIVOP
%left UMENOS

%%

program : {tablaSimb=creaLS();} VOID ID LPAREN RPAREN LLLAVE declarations statement_list RLLAVE {if ($3==NULL) error=1; if (error==0) {imprimirTablaS(); concatenaLC($7,$8); imprimirTablaC($7); liberaLC($7); liberaLC($8);} liberaLS(tablaSimb);}
        ;

declarations : declarations VAR {tipo=VARIABLE;} identifier_list SEMICOLON {$$=$1; concatenaLC($$,$4); liberaLC($4);}
             | declarations CONST {tipo=CONSTANTE;} identifier_list SEMICOLON {$$=$1; concatenaLC($$,$4); liberaLC($4);}
             | {$$=creaLC();}
             ;

identifier_list : asig {$$=$1;}
				| asig_for {$$=$1;}
                | identifier_list COMMA asig {$$=$1; concatenaLC($$,$3); liberaLC($3);}
                ;

asig : ID {
					if ($1==NULL) error=1; 
					if (!(perteneceTablaS($1))) 
						anadeEntrada($1, tipo, -1); 
					else {
						printf("ERROR SEMANTICO: Variable %s ya declarada. Error en linea %d\n", $1, yylineno); 
						error=1;
					} 
					$$=creaLC();
	}
     | ID ASSIGNOP expression {
     				if ($1==NULL) 
     					error=1; 
 					if (!(perteneceTablaS($1))) 
 						anadeEntrada($1, tipo, -1); 
					else {
						printf("ERROR SEMANTICO: Variable %s ya declarada. Error en linea %d\n", $1, yylineno); 
						error=1;
					} 
					$$=$3; 
					Operacion oper; 
					oper.op="sw"; 
					oper.res=recuperaResLC($3); 
					oper.arg1=obtenerVariable($1); 
					oper.arg2=NULL; 
					insertaLC($$, finalLC($$), oper); 
					liberaReg(recuperaResLC($3));
				}
     ;
     
asig_for: ID {
					if($1 == NULL) error = 1;
					if(!perteneceTablaS($1)){
						printf("ERROR SEMANTICO: Variable %s no declarada. Error en linea %d\n", $1, yylineno); 
						error=1;
					}
					$$ = creaLC();
					guardaResLC($$, obtenerVariable($1));
						
		}
		| ID ASSIGNOP expression {
					if ($1==NULL) 
     					error=1; 
 					if (!(perteneceTablaS($1))) 
 						anadeEntrada($1, tipo, -1); 
					else {
						printf("ERROR SEMANTICO: Variable %s ya declarada. Error en linea %d\n", $1, yylineno); 
						error=1;
					} 
					$$=$3; 
					Operacion oper; 
					oper.op="sw"; 
					oper.res=recuperaResLC($3); 
					oper.arg1=obtenerVariable($1); 
					oper.arg2=NULL; 
					insertaLC($$, finalLC($$), oper); 
					liberaReg(recuperaResLC($3));
					guardaResLC($$, obtenerVariable($1));
		}
		;

statement_list : statement_list statement {$$=$1; concatenaLC($$,$2); liberaLC($2);}
               | {$$=creaLC();}
               ;

statement : ID ASSIGNOP expression SEMICOLON {
				if ($1==NULL) 
					error=1; 
				if (!(perteneceTablaS($1))) {
					printf("ERROR SEMANTICO: Variable %s no declarada. Error en linea %d\n", $1, yylineno); 
					error=1;
				} else if (esConstante($1)) {
					printf("ERROR SEMANTICO: Asignacion a constante. Error en linea %d\n", yylineno); 
					error=1;
				} 
				$$=$3; 
				Operacion oper; 
				oper.op="sw"; 
				oper.res=recuperaResLC($3); 
				oper.arg1=obtenerVariable($1); 
				oper.arg2=NULL; 
				insertaLC($$, finalLC($$), oper);
				liberaReg(oper.res);
			}
          | LLLAVE statement_list RLLAVE {$$=$2;}
          | IF LPAREN expression RPAREN statement ELSE statement {
          		$$=$3; 
          		Operacion oper1; 
          		oper1.op="beqz"; 
          		oper1.res=recuperaResLC($3); 
          		oper1.arg1=obtenerEtiqueta(); 
          		oper1.arg2=NULL; 
          		insertaLC($$, finalLC($$), oper1); 
          		liberaReg(oper1.res);
          		concatenaLC($$,$5); 
          		liberaLC($5); 
          		Operacion oper2; 
          		oper2.op="b"; 
          		oper2.res=obtenerEtiqueta(); 
          		oper2.arg1=NULL; 
          		oper2.arg2=NULL; 
          		insertaLC($$, finalLC($$), oper2); 
          		oper1.op=obtenerEtiquetaDosPuntos(oper1.arg1); 
          		oper1.res=NULL; 
          		oper1.arg1=NULL; 
          		oper1.arg2=NULL; 
          		insertaLC($$, finalLC($$), oper1); 
          		concatenaLC($$,$7); 
          		liberaLC($7); 
          		oper2.op=obtenerEtiquetaDosPuntos(oper2.res); 
          		oper2.res=NULL; 
          		oper2.arg1=NULL; 
          		oper2.arg2=NULL; 
          		insertaLC($$, finalLC($$), oper2);
      		}
          | IF LPAREN expression RPAREN statement {
  				$$=$3; 
          		Operacion oper; 
          		oper.op="beqz"; 
          		oper.res=recuperaResLC($3); 
          		oper.arg1=obtenerEtiqueta(); 
          		oper.arg2=NULL; 
          		insertaLC($$, finalLC($$), oper); 
          		concatenaLC($$,$5); 
          		liberaLC($5); 
          		liberaReg(oper.res);
          		oper.op=obtenerEtiquetaDosPuntos(oper.arg1); 
          		oper.res=NULL; 
          		oper.arg1=NULL; 
          		oper.arg2=NULL; 
          		insertaLC($$, finalLC($$), oper);
      		}
          | WHILE LPAREN expression RPAREN statement {
          		$$=creaLC(); 
          		Operacion oper; 
          		char* etiqueta1=obtenerEtiqueta(); 
          		oper.op=obtenerEtiquetaDosPuntos(etiqueta1); 
          		oper.res=NULL; 
          		oper.arg1=NULL; 
          		oper.arg2=NULL; 
          		insertaLC($$, finalLC($$), oper); 
          		concatenaLC($$,$3); 
          		oper.op="beqz"; 
          		oper.res=recuperaResLC($3); 
          		char* etiqueta2=obtenerEtiqueta(); 
          		oper.arg1=etiqueta2; 
          		oper.arg2=NULL; 
          		insertaLC($$, finalLC($$), oper); 
          		liberaReg(oper.res);
          		liberaLC($3); concatenaLC($$,$5); 
          		liberaLC($5); oper.op="b"; 
          		oper.res=etiqueta1; oper.arg1=NULL; 
          		oper.arg2=NULL; insertaLC($$, finalLC($$), oper); 
          		oper.op=obtenerEtiquetaDosPuntos(etiqueta2); 
          		oper.res=NULL; oper.arg1=NULL; oper.arg2=NULL; 
          		insertaLC($$, finalLC($$), oper); 
          	}
          |	DO statement WHILE  LPAREN expression RPAREN SEMICOLON {
          		$$=creaLC(); //DO-WHILE
          		Operacion oper; 
          		char* etiqueta1=obtenerEtiqueta(); 
          		oper.op=obtenerEtiquetaDosPuntos(etiqueta1); 
          		oper.res=NULL; oper.arg1=NULL; oper.arg2=NULL; 
          		insertaLC($$, finalLC($$), oper); 
          		concatenaLC($$,$2); liberaLC($2); concatenaLC($$,$5); 
          		oper.op="bnez"; oper.res=recuperaResLC($5); oper.arg1=etiqueta1; oper.arg2=NULL; 
          		insertaLC($$, finalLC($$), oper); liberaLC($5);
          		liberaReg(oper.res);
          	}
          | FOR LPAREN asig_for SEMICOLON expression RPAREN statement {
            	$$ = $3;
            	char* id = recuperaResLC($3);
            	char* etiqueta1 = obtenerEtiqueta();
            	Operacion o = {obtenerEtiquetaDosPuntos(etiqueta1), NULL, NULL, NULL};
            	insertaLC($$, finalLC($$), o);
            	concatenaLC($$, $5);
            	char* etiqueta2 = obtenerEtiqueta();
            	Operacion beqz = {"beqz", recuperaResLC($3), etiqueta2, NULL };
            	insertaLC($$, finalLC($$), beqz);
            	concatenaLC($$, $7);
            	Operacion lw = {"lw", obtenerReg(), id, NULL};
            	insertaLC($$, finalLC($$), lw);
            	Operacion addi = {"addi", lw.res, lw.res, "1"};
            	insertaLC($$, finalLC($$), addi);
            	Operacion sw = {"sw", lw.res, id, NULL};
            	insertaLC($$, finalLC($$), sw);
            	Operacion b = {"b", etiqueta1, NULL, NULL};
            	insertaLC($$, finalLC($$), b);
            	Operacion o2 = {obtenerEtiquetaDosPuntos(etiqueta2), NULL, NULL, NULL};
            	insertaLC($$, finalLC($$), o2);
            	liberaLC($7);
            	liberaLC($5);
            	liberaReg(lw.res);
            	liberaReg(recuperaResLC($3));
}
          | PRINT print_list SEMICOLON {$$=$2;}
          | READ read_list SEMICOLON {$$=$2;}
          ;

print_list : print_item {$$=$1;}
           | print_list COMMA print_item {$$=$1; concatenaLC($$,$3); liberaLC($3);}
           ;

print_item : expression {
				$$=$1; Operacion oper; oper.op="li"; oper.res="$v0"; oper.arg1="1"; oper.arg2=NULL; 
				insertaLC($$, finalLC($$), oper); 
				oper.op="move"; oper.res="$a0"; oper.arg1=recuperaResLC($1); oper.arg2=NULL; 
				insertaLC($$, finalLC($$), oper); liberaReg(oper.arg1); 
				oper.op="syscall"; oper.res=NULL; oper.arg1=NULL; oper.arg2=NULL; 
				insertaLC($$, finalLC($$), oper);
			}
           | STRING {
           		anadeEntrada($1, CADENA, contadorCadenas); 
           		$$=creaLC(); Operacion oper; oper.op="li"; oper.res="$v0"; oper.arg1="4"; oper.arg2=NULL; 
           		insertaLC($$, finalLC($$), oper); oper.op="la"; oper.res="$a0"; oper.arg1=obtenerCadena(); oper.arg2=NULL; 
           		insertaLC($$, finalLC($$), oper); oper.op="syscall"; oper.res=NULL; oper.arg1=NULL; oper.arg2=NULL; insertaLC($$, finalLC($$), oper);
       		}
           ;

read_list : ID {if ($1==NULL) error=1; if (!(perteneceTablaS($1))) {
					printf("ERROR SEMANTICO: Variable %s no declarada. Error en linea %d\n", $1, yylineno); error=1;
				} else if (esConstante($1)) {
					printf("ERROR SEMANTICO: Asignacion a constante\n"); error=1;
				} 
				$$=creaLC(); Operacion oper; oper.op="li"; oper.res="$v0"; oper.arg1="5"; oper.arg2=NULL; 
				insertaLC($$, finalLC($$), oper); 
				oper.op="syscall"; oper.res=NULL; oper.arg1=NULL; oper.arg2=NULL; 
				insertaLC($$, finalLC($$), oper); 
				oper.op="sw"; oper.res="$v0"; oper.arg1=obtenerVariable($1); oper.arg2=NULL; 
				insertaLC($$, finalLC($$), oper);
			}
          | read_list COMMA ID {if ($3==NULL) error=1; if (!(perteneceTablaS($3))) {
          		printf("ERROR SEMANTICO: Variable %s no declarada. Error en linea %d\n", $3, yylineno); 
          		error=1;
      			} else if (esConstante($3)) {
      				printf("ERROR SEMANTICO: Asignacion a constante. Error en linea %d\n", yylineno); 
      				error=1;
  				} 
  				$$=$1; 
  				Operacion oper; oper.op="li"; oper.res="$v0"; oper.arg1="5"; oper.arg2=NULL; 
  				insertaLC($$, finalLC($$), oper); 
  				oper.op="syscall"; oper.res=NULL; oper.arg1=NULL; oper.arg2=NULL; 
  				insertaLC($$, finalLC($$), oper); 
  				oper.op="sw"; oper.res="$v0"; oper.arg1=obtenerVariable($3); oper.arg2=NULL; 
  				insertaLC($$, finalLC($$), oper);
			}
          ;

expression : expression PLUSOP expression {
				$$=$1; 
				concatenaLC($$,$3); 
				Operacion oper; 
				oper.op="add"; oper.res=recuperaResLC($1); oper.arg1=recuperaResLC($1); oper.arg2=recuperaResLC($3); 
				insertaLC($$, finalLC($$), oper); 
				liberaLC($3); 
				liberaReg(oper.arg2);}
           | expression MINUSOP expression {
           		$$=$1; 
           		concatenaLC($$,$3); 
           		Operacion oper; oper.op="sub"; oper.res=recuperaResLC($1); oper.arg1=recuperaResLC($1); oper.arg2=recuperaResLC($3); 
           		insertaLC($$, finalLC($$), oper); 
           		liberaLC($3); 
           		liberaReg(oper.arg2);
       		}
           | expression MULOP expression {
           		$$=$1; 
           		concatenaLC($$,$3); 
           		Operacion oper; oper.op="mul"; oper.res=recuperaResLC($1); oper.arg1=recuperaResLC($1); oper.arg2=recuperaResLC($3); 
           		insertaLC($$, finalLC($$), oper); 
           		liberaLC($3); 
           		liberaReg(oper.arg2);
       		}
           | expression DIVOP expression {
           		$$=$1; 
           		concatenaLC($$,$3); 
           		Operacion oper; oper.op="div"; oper.res=recuperaResLC($1); oper.arg1=recuperaResLC($1); oper.arg2=recuperaResLC($3); 
           		insertaLC($$, finalLC($$), oper); 
           		liberaLC($3); 
           		liberaReg(oper.arg2);
       		}
           | expression NOTEQUALOP expression {
           		$$ = $1; 
           		concatenaLC($$, $3); 
           		Operacion oper = {"sne", recuperaResLC($1), recuperaResLC($1), recuperaResLC($3)}; 
           		insertaLC($$, finalLC($$), oper); 
           		liberaLC($3); 
           		liberaReg(oper.arg2);
       		}
           | expression LESSEROP expression {
           		$$ = $1; 
           		concatenaLC($$, $3); 
           		Operacion oper = {"slt", recuperaResLC($1), recuperaResLC($1), recuperaResLC($3)}; 
           		insertaLC($$, finalLC($$), oper); 
           		liberaLC($3); 
           		liberaReg(oper.arg2);
       		}
           | expression LESSEREQUALOP expression {
           		$$ = $1; 
           		concatenaLC($$, $3); 
           		Operacion oper = {"sle", recuperaResLC($1), recuperaResLC($1), recuperaResLC($3)}; 
           		insertaLC($$, finalLC($$), oper); 
           		liberaLC($3); 
           		liberaReg(oper.arg2);
       		}
           | expression GREATEROP expression {
           		$$ = $1; 
           		concatenaLC($$, $3); 
           		Operacion oper = {"sgt", recuperaResLC($1), recuperaResLC($1), recuperaResLC($3)}; 
           		insertaLC($$, finalLC($$), oper); 
           		liberaLC($3); 
           		liberaReg(oper.arg2);
       		}
           | expression GREATEREQUALOP expression {
           		$$ = $1; 
           		concatenaLC($$, $3); 
           		Operacion oper = {"sge", recuperaResLC($1), recuperaResLC($1), recuperaResLC($3)}; 
           		insertaLC($$, finalLC($$), oper); 
           		liberaLC($3); 
           		liberaReg(oper.arg2);
       		}
           | expression EQUALOP expression {
           		$$ = $1; 
           		concatenaLC($$, $3); 
           		Operacion oper = {"seq", recuperaResLC($1), recuperaResLC($1), recuperaResLC($3)}; 
           		insertaLC($$, finalLC($$), oper); 
           		liberaLC($3); 
           		liberaReg(oper.arg2);
       		}
           | MINUSOP {neg = 1;} expression  %prec UMENOS {
           		$$=$3;
           		Operacion oper; 
           		oper.op="neg"; oper.res=recuperaResLC($3); oper.arg1=recuperaResLC($3); oper.arg2=NULL; 
           		insertaLC($$, finalLC($$), oper);
       		}
           | LPAREN {neg = 0;} expression RPAREN {$$=$3;}
           | ID {if ($1==NULL) error=1; if (!(perteneceTablaS($1))) {printf("ERROR SEMANTICO: Variable %s no declarada\n", $1); error=1;} 
           		$$=creaLC(); 
           		Operacion oper; oper.op="lw"; oper.res=obtenerReg(); oper.arg1=obtenerVariable($1); oper.arg2=NULL; 
           		insertaLC($$, finalLC($$), oper); 
           		guardaResLC($$, oper.res);
       		}
           | NUM {compruebaRangoNum($1); $$=creaLC(); Operacion oper; oper.op="li"; oper.res=obtenerReg(); oper.arg1=$1; oper.arg2=NULL; insertaLC($$, finalLC($$), oper); guardaResLC($$, oper.res);}
           ;
%%

void yyerror()
{
	printf("ERROR SINTACTICO: Se ha producido un error en esta expresion %d\n", yylineno);
}

int perteneceTablaS(char* id) {
	if(buscaLS(tablaSimb, id)==finalLS(tablaSimb)) {
		return 0;
	} else {
		return 1;
	}
}

void anadeEntrada(char* id, Tipo tipo, int valor) {
	Simbolo s;
	s.nombre = id;
	s.tipo = tipo;
	s.valor = valor;
	insertaLS(tablaSimb, finalLS(tablaSimb), s);
}

int esConstante(char* id) {
	if(recuperaLS(tablaSimb, buscaLS(tablaSimb, id)).tipo==CONSTANTE) {
		return 1;
	} else {
		return 0;
	}
}

void imprimirTablaS() { //ME IMPRIME PRIMERO LOS DATOS Y LUEGOS LAS CADENAS
	printf("##################\n# Seccion de datos\n\t.data\n");
	PosicionLista p = inicioLS(tablaSimb);
  	while (p != finalLS(tablaSimb)) {
    		Simbolo aux = recuperaLS(tablaSimb,p);
    		switch (aux.tipo) {
        		case CADENA:
        		printf("$str%d:\n\t.asciiz %s\n", aux.valor, aux.nombre);
            		break;
        		default:
            		printf("%s:\n\t.word 0\n", obtenerVariable(aux.nombre));
    		}   
    		p = siguienteLS(tablaSimb,p);
	}
	printf("\n");
}

void imprimirTablaC(ListaC listac) {
	printf("##################\n# Seccion de codigo\n\t.text\n\t.globl main\nmain:\n");
	PosicionListaC p = inicioLC(listac);
	while (p != finalLC(listac)) {
		Operacion oper = recuperaLC(listac,p);
		if (!oper.res && !oper.arg1 && !oper.arg2 && oper.op!="syscall") printf ("%s",oper.op); else printf("\t%s",oper.op);
		if (oper.res) printf(" %s",oper.res);
		if (oper.arg1) printf(", %s",oper.arg1);
		if (oper.arg2) printf(", %s",oper.arg2);
		printf("\n");
		p = siguienteLC(listac,p);
	}
	printf("\n##################\n# Fin\n\tli $v0, 10\n\tsyscall\n");
}

char* obtenerReg() {
	int i = 0;
	char aux[32];
	while(registros[i]==1) {
		i = i+1;
		if(i==10) {
			error = 1;
			printf("ERROR: limite de registros excedido\n");
		}
	}
	//printf("ANTES: registros[%d] = %d\n", i, registros[i]);
	registros[i]=1;
	//printf("DESPUÉS: registros[%d] = %d\n", i, registros[i]);
	sprintf(aux, "$t%d", i);
	return strdup(aux);
}

void liberaReg(char* reg) {
	//printf("Registro: %s\n", reg);
	//printf("ANTES DE LIBERO[%d]: %d\n", reg[2]-'0', registros[reg[2]]);
	registros[reg[2]-'0'] = 0;
	//printf("DESPUÉS DE LIBERO[%d]: %d\n", reg[2]-'0', registros[reg[2]]);
}

char* obtenerVariable(char* var) {
	char aux[32];
	sprintf(aux, "_%s", var);
	return strdup(aux);
}

char* obtenerCadena() { // QUÉ ES ESO DE TERMINAR POR UN CARÁCTER NULO
	char aux[32];
	sprintf(aux, "$str%d", contadorCadenas++);
	return strdup(aux);
}

char* obtenerEtiqueta() {
	char aux[32];
	sprintf(aux, "$l%d", contadorEtiquetas++);
	return strdup(aux);
}

char* obtenerEtiquetaDosPuntos(char* var) {
	char aux[32];
	sprintf(aux, "%s:", var);
	return strdup(aux);
}

int compruebaRangoNum(char* num){

	long long limite = 1LL << 31;
	if(neg == 1){
		if(atoll(num) > limite){
			printf("Numero fuera de rango en linea %d: %s\n", yylineno, num);
			error = 1;
		}
	}else{
		if(atoll(num) > limite-1){
			printf("Numero fuera de rango en linea %d: %s\n", yylineno, num);
			error = 1;
		}
	}
	neg = 0;
}





