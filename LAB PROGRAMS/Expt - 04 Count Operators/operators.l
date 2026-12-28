%{
/* Lab experiment 4: count arithmetic, relational and assignment operators
   CSA1412 Compiler Design
   Name: Vino Aldrin E   Reg. No.: 192511481 */
#include <stdio.h>
int a = 0, r = 0, s = 0;
%}
%%
"<="|">="|"=="|"!="|"<"|">"   { printf("%-3s relational operator\n", yytext); r++; }
"="|"+="|"-="|"*="|"/="|"%="  { printf("%-3s assignment operator\n", yytext); s++; }
"+"|"-"|"*"|"/"|"%"           { printf("%-3s arithmetic operator\n", yytext); a++; }
.|\n                          ;
%%
int main()
{
	yylex();
	printf("Arithmetic = %d\nRelational = %d\nAssignment = %d\n", a, r, s);
	return 0;
}
int yywrap()
{
	return 1;
}
