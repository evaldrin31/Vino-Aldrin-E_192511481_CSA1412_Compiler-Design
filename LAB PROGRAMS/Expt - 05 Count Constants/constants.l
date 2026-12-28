%{
/* Lab experiment 5: count integer and floating-point constants
   CSA1412 Compiler Design
   Name: Vino Aldrin E   Reg. No.: 192511481 */
#include <stdio.h>
int i = 0, f = 0;
%}
%%
[A-Za-z_][A-Za-z0-9_]*  ;
[0-9]+"."[0-9]+         { printf("%-6s floating-point constant\n", yytext); f++; }
[0-9]+                  { printf("%-6s integer constant\n", yytext); i++; }
.|\n                    ;
%%
int main()
{
	yylex();
	printf("Integer = %d\nFloating-point = %d\n", i, f);
	return 0;
}
int yywrap()
{
	return 1;
}
