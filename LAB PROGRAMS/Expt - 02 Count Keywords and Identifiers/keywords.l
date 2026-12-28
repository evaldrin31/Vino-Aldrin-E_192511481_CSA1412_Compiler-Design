%{
/* Name: Vino Aldrin E, Reg. No.: 192511481 */
#include <stdio.h>
#include <stdlib.h>
int k=0,id=0;
%}
%%
^[ \t]*#.* ;
"//".* ;
"/*"([^*]|\*+[^*/])*\*+"/" ;
\"[^"\n]*\" ;
auto|break|case|char|const|continue|default|do|double|else|enum|extern|float|for|goto|if|int|long|register|return|short|signed|sizeof|static|struct|switch|typedef|union|unsigned|void|volatile|while { k++; printf("%-10s keyword\n",yytext); }
[a-zA-Z_][a-zA-Z0-9_]* { id++; printf("%-10s identifier\n",yytext); }
[0-9]+ ;
.|\n ;
%%
int main(int argc,char *argv[])
{
	if(argc<2 || (yyin=fopen(argv[1],"r"))==NULL)
	{
		printf("Cannot open input file\n");
		return 1;
	}
	yylex();
	printf("\nNumber of keywords = %d\n",k);
	printf("Number of identifiers = %d\n",id);
	return 0;
}
int yywrap( )
{
	return 1;
}
