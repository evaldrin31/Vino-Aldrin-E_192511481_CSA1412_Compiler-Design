/* Name: Vino Aldrin E, Reg. No.: 192511481 */
#include <stdio.h>
#include <string.h>
#include <ctype.h>
char *kw[]={"auto","break","case","char","const","continue","default","do","double","else","enum","extern","float","for","goto","if","int","long","register","return","short","signed","sizeof","static","struct","switch","typedef","union","unsigned","void","volatile","while"};
int count=0;
int iskeyword(char *s)
{
	int i;
	for(i=0;i<32;i++)
		if(strcmp(s,kw[i])==0) return 1;
	return 0;
}
void show(char *s,char *type)
{
	printf("%-12s %s\n",s,type);
	count++;
}
int main(int argc,char *argv[])
{
	FILE *fp;
	char s[200];
	int c,d,i;
	if(argc<2 || (fp=fopen(argv[1],"r"))==NULL)
	{
		printf("Cannot open input file\n");
		return 1;
	}
	printf("%-12s %s\n","LEXEME","TOKEN TYPE");
	while((c=fgetc(fp))!=EOF)
	{
		if(isspace(c)) continue;
		i=0;
		if(c=='/')
		{
			d=fgetc(fp);
			if(d=='/')
			{
				while((c=fgetc(fp))!=EOF && c!='\n');
				continue;
			}
			if(d=='*')
			{
				c=fgetc(fp);
				while(c!=EOF)
				{
					d=fgetc(fp);
					if(c=='*' && d=='/') break;
					c=d;
				}
				continue;
			}
			ungetc(d,fp);
		}
		if(isalpha(c) || c=='_')
		{
			while(isalnum(c) || c=='_')
			{
				if(i<199) s[i++]=c;
				c=fgetc(fp);
			}
			ungetc(c,fp);
			s[i]='\0';
			show(s,iskeyword(s)?"Keyword":"Identifier");
		}
		else if(isdigit(c))
		{
			while(isdigit(c) || c=='.')
			{
				if(i<199) s[i++]=c;
				c=fgetc(fp);
			}
			ungetc(c,fp);
			s[i]='\0';
			show(s,"Constant");
		}
		else if(c=='"')
		{
			s[i++]=c;
			while((c=fgetc(fp))!=EOF && c!='"')
				if(i<198) s[i++]=c;
			s[i++]='"';
			s[i]='\0';
			show(s,"String");
		}
		else if(strchr("+-*/%=<>!&|",c))
		{
			s[i++]=c;
			d=fgetc(fp);
			if(d=='=' || (d==c && strchr("+-&|",c))) s[i++]=d;
			else ungetc(d,fp);
			s[i]='\0';
			show(s,"Operator");
		}
		else
		{
			s[0]=c;
			s[1]='\0';
			show(s,"Special symbol");
		}
	}
	printf("\nTotal number of tokens = %d\n",count);
	fclose(fp);
	return 0;
}
