%{
#include "miniC.tab.h"
int ncaracteres();
int intervalonumero();
%}
digito              [0-9]
letra               [a-zA-Z]
entero              {digito}+
%x COMENT
%option yylineno
%%
[ \n\t]+                                    ;
"//"(.*)[\n]                                ;
"/*"                                        {yymore();BEGIN COMENT;}
<COMENT>"*"+"/"                             BEGIN 0;
<COMENT>[^*]*                               ;
<COMENT>"*"+[^/*]*                          ;
read                                        return READ;
print                                       return PRINT;
void                                        return VOID;
var                                         return VAR;
const                                       return CONST;
if                                          return IF;
else                                        return ELSE;
while                                       return WHILE;
do											return DO;
for											return FOR;
\"(\\.|[^"\n])*\"                           {yylval.cadena=strdup(yytext); return STRING;}
({letra}|_|\$)({letra}|_|\$|{digito})*      {if (ncaracteres()) yylval.cadena=strdup(yytext); else yylval.cadena=NULL; return ID;}
{entero}                                    {yylval.entero=strdup(yytext); return NUM;}
"("                                         return LPAREN;		
")"                                         return RPAREN;
";"                                         return SEMICOLON;
","                                         return COMMA;
"="                                         return ASSIGNOP;
"+"                                         return PLUSOP;
"-"                                         return MINUSOP;
"{"                                         return LLLAVE;
"}"                                         return RLLAVE;
"/"                                         return DIVOP;
"*"                                         return MULOP;
"!="										return NOTEQUALOP;
"<"											return LESSEROP;
"<="										return LESSEREQUALOP;
">"											return GREATEROP;
">="										return GREATEREQUALOP;
"=="										return EQUALOP;
[^"/*();,=+\-{}a-zA-Z0-9_$ \n\t]*           {printf("ERROR LEXICO: Error en carácter %s en la linea %d\n", yytext, yylineno); yylval.cadena=NULL; return ID;}
%%

int ncaracteres() {
	if(yyleng>16) {
		printf("Error: identificador con más de 16 caracteres en linea %d\n", yylineno);
		return 0;
	} else {
		return 1;
	}
}
