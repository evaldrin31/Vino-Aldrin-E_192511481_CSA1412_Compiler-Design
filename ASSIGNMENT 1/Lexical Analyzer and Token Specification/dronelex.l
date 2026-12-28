%{
/* Lexical analyzer for DroneScript - CSA1412 Compiler Design, Assignment 1 (CO1)
   Name: Vino Aldrin E   Reg. No.: 192511481
   run: flex dronelex.l
        gcc -std=gnu99 lex.yy.c -o dronelex
        dronelex sample.txt        prints every token
        dronelex -speed            tests 100 to 100000 missions */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
enum {END, KEYWORD, IDENTIFIER, INTEGER, DECIMAL, TIME, STRING, RELOP, SEMI, BAD};
const char *tname[] = {"END", "KEYWORD", "IDENTIFIER", "INTEGER", "DECIMAL", "TIME", "STRING", "RELOP", "SEMICOLON"};
int line = 1, col = 1, start, errors, comments;
const char *why;
#define YY_USER_ACTION { start = col; col += yyleng; }
%}
%option noyywrap
letter    [A-Za-z_]
digit     [0-9]
hour      [01][0-9]|2[0-3]
minute    [0-5][0-9]
id        {letter}({letter}|{digit})*
integer   -?{digit}+
decimal   -?{digit}+\.{digit}+
time      ({hour}):{minute}
string    \"[^"\n]*\"
relop     "<="|">="|"=="|"!="|"<"|">"
comment   ("#"|"//").*
space     [ \t\r]+
%%
"MISSION"|"IF"|"AND"|"OR"|"THEN"|"GOTO"|"ALT"|"LOG"|"LAND"|"RETURN"  { return KEYWORD; }
{id}            { return IDENTIFIER; }
{time}          { return TIME; }
{decimal}       { return DECIMAL; }
{integer}       { return INTEGER; }
{string}        { return STRING; }
{relop}         { return RELOP; }
";"             { return SEMI; }
{comment}       { comments++; }
{space}         ;
\n              { line++; col = 1; }
{digit}+:[0-9A-Za-z_:]*       { why = "wrong time, HH:MM from 00:00 to 23:59 is needed"; return BAD; }
{integer}\.[0-9A-Za-z_.]*     { why = "wrong decimal number"; return BAD; }
{integer}{id}                 { why = "a name cannot start with a digit"; return BAD; }
\"[^"\n]*                     { why = "message is not closed"; return BAD; }
"="|"!"                       { why = "incomplete operator, use == or !="; return BAD; }
.                             { why = "unknown symbol"; return BAD; }
%%
struct { char name[60]; int line, uses; } sym[200];
int nsym, count[9];
/* returns the place of the name in the symbol table, a new name is added */
int lookup(const char *s) {
    int i;
    for (i = 0; i < nsym; i++) if (!strcmp(sym[i].name, s)) { sym[i].uses++; return i + 1; }
    if (nsym == 200) return 0;
    snprintf(sym[nsym].name, 60, "%s", s);
    sym[nsym].line = line;
    sym[nsym].uses = 1;
    return ++nsym;
}
void attribute(int t, char *a) {
    const char *op[] = {"<", "LT", "<=", "LE", ">", "GT", ">=", "GE", "==", "EQ", "!=", "NE"};
    int i;
    strcpy(a, "-");
    if (t == IDENTIFIER) sprintf(a, "symbol table entry %d", lookup(yytext));
    if (t == INTEGER) sprintf(a, "value %d", atoi(yytext));
    if (t == DECIMAL) sprintf(a, "value %.4f", atof(yytext));
    if (t == TIME) sprintf(a, "%d minutes", atoi(yytext) * 60 + atoi(yytext + 3));
    if (t == STRING) sprintf(a, "%d characters", yyleng - 2);
    if (t == RELOP) for (i = 0; i < 12; i += 2) if (!strcmp(yytext, op[i])) strcpy(a, op[i+1]);
}
int scan(int print) {
    int t, n = 0;
    char a[60];
    if (print) printf("\n%-4s%-5s%-5s%-12s%-28s%s\n", "No.", "Line", "Col", "Token", "Lexeme", "Attribute");
    while ((t = yylex())) {
        if (t == BAD) {
            errors++;
            printf("*** Line %d, column %d: lexical error, %s: %s\n", line, start, why, yytext);
            continue;
        }
        n++;
        count[t]++;
        if (!print) continue;
        attribute(t, a);
        printf("%-4d%-5d%-5d%-12s%-28s%s\n", n, line, start, tname[t], yytext, a);
    }
    return n;
}
/* writes files with many missions and measures the time of the scanner */
void speed() {
    int size[] = {100, 1000, 10000, 100000}, i, k, n;
    printf("\n%-12s%-12s%-12s%s\n", "Missions", "Tokens", "Time (ms)", "Errors");
    for (i = 0; i < 4; i++) {
        FILE *f = fopen("big.txt", "w");
        for (k = 1; k <= size[i]; k++)
            fprintf(f, "MISSION m%d IF battery >= 40 AND wind < 25 AND time <= 18:30 THEN GOTO 13.0827 80.2707 ALT 120 LOG \"Deliver medicine\" ;\n", k);
        fclose(f);
        yyin = fopen("big.txt", "r");
        yyrestart(yyin);
        line = col = 1;
        errors = 0;
        clock_t c = clock();
        n = scan(0);
        printf("%-12d%-12d%-12.0f%d\n", size[i], n, (clock() - c) * 1000.0 / CLOCKS_PER_SEC, errors);
        fclose(yyin);
    }
    remove("big.txt");
}
int main(int argc, char **argv) {
    int i, j, n;
    printf("DroneScript lexical analyzer - Vino Aldrin E, 192511481\n");
    if (argc < 2) { printf("use: dronelex file.txt  or  dronelex -speed\n"); return 1; }
    if (!strcmp(argv[1], "-speed")) { speed(); return 0; }
    if (!(yyin = fopen(argv[1], "r"))) { printf("cannot open %s\n", argv[1]); return 1; }
    n = scan(1);
    printf("\nSYMBOL TABLE\n%-7s%-16s%-12s%s\n", "Entry", "Name", "First line", "Uses");
    for (i = 0; i < nsym; i++) printf("%-7d%-16s%-12d%d\n", i + 1, sym[i].name, sym[i].line, sym[i].uses);
    printf("\nSUMMARY\n");
    for (i = 1; i < 9; i++) {
        printf("%-12s%3d  ", tname[i], count[i]);
        for (j = 0; j < count[i]; j++) printf("*");
        printf("\n");
    }
    printf("%d tokens, %d comments removed, %d lexical errors\n", n, comments, errors);
    printf(errors ? "File rejected by the lexical analyzer\n" : "File accepted by the lexical analyzer\n");
    return 0;
}
