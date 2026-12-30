%{
/* the identifier rule stands before the keyword rule: wrong on purpose
   Vino Aldrin E, 192511481 */
#include <stdio.h>
%}
%option noyywrap
%%
[A-Za-z_][A-Za-z0-9_]*  { printf("%-9s IDENTIFIER\n", yytext); }
MISSION|IF|AND|OR|THEN|GOTO|ALT|LOG|LAND|RETURN  { printf("%-9s KEYWORD\n", yytext); }
[ \t\r\n]+              ;
%%
int main() { yylex(); return 0; }
