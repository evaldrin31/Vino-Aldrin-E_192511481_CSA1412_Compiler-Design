%{
/* Lab experiment 3: valid or invalid identifier using LEX
   CSA1412 Compiler Design
   Name: Vino Aldrin E   Reg. No.: 192511481 */
#include <stdio.h>
#include <stdlib.h>
%}
%%
^(auto|break|case|char|const|continue|default|do|double|else|enum|extern|float|for|goto|if|int|long|register|return|short|signed|sizeof|static|struct|switch|typedef|union|unsigned|void|volatile|while)$ { printf("%-10s Invalid identifier (keyword)\n",yytext); }
^[a-zA-Z_][a-zA-Z0-9_]*$ { printf("%-10s Valid identifier\n",yytext); }
^.+$ { printf("%-10s Invalid identifier\n",yytext); }
\n ;
%%
int main( )
{
	printf("Enter the identifiers :\n");
	yylex();
	return 0;
}
int yywrap( )
{
	return 1;
}
