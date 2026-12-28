%{
/* Lab experiment 6: count the special symbols in a C program
   CSA1412 Compiler Design
   Name: Vino Aldrin E   Reg. No.: 192511481 */
#include <stdio.h>
int count = 0;
%}
%%
[(){}\[\];,#&]  { printf("%s ", yytext); count++; }
.|\n            ;
%%
int main()
{
	yylex();
	printf("\nSpecial symbols = %d\n", count);
	return 0;
}
int yywrap()
{
	return 1;
}
