%{
/* DroneScript tokens from the regular definitions of Task 6
   CSA1412 Compiler Design, Assignment 1 (CO1), Part 2
   Vino Aldrin E, 192511481
   dronetok FILE   tokens, symbol table and errors
   dronetok -time  every text of 1 to 5 characters over 0-9 and :
   dronetok -alt   every text of 1 to 4 digits */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
enum {END, KEYWORD, IDENTIFIER, INTEGER, DECIMAL, TIME, STRING, RELOP, SEMICOLON, ALTITUDE, BADTIME, BADSTRING, BADNUMBER, BADCHAR};
const char *name[] = {"END", "KEYWORD", "IDENTIFIER", "INTEGER", "DECIMAL", "TIME", "STRING", "RELOP", "SEMICOLON", "ALTITUDE"};
int line = 1, comments;
%}
%option noyywrap
%x HEIGHT
letter    [A-Za-z_]
digit     [0-9]
digits    {digit}+
hour      [01]{digit}|2[0-3]
minute    [0-5]{digit}
keyword   MISSION|IF|AND|OR|THEN|GOTO|ALT|LOG|LAND|RETURN
id        {letter}({letter}|{digit})*
integer   -?{digits}
decimal   -?{digits}\.{digits}
time      {hour}:{minute}
string    \"[^"\n]*\"
relop     "<="|">="|"=="|"!="|"<"|">"
comment   ("#"|"//")[^\n]*
altitude  0|[1-9]{digit}?|1[01]{digit}|120
%%
{keyword}            { return KEYWORD; }
{id}                 { return IDENTIFIER; }
{time}               { return TIME; }
{decimal}            { return DECIMAL; }
{integer}            { return INTEGER; }
{string}             { return STRING; }
{relop}              { return RELOP; }
";"                  { return SEMICOLON; }
{comment}            { comments++; }
[ \t\r]+             ;
\n                   { line++; }
{digits}:[0-9:]*     { return BADTIME; }
{integer}[A-Za-z_.][A-Za-z0-9_.]*  { return BADNUMBER; }
\"[^"\n]*            { return BADSTRING; }
.                    { return BADCHAR; }
<HEIGHT>{altitude}   { return ALTITUDE; }
<HEIGHT>.|\n         { return BADCHAR; }
%%
struct { char name[40]; int line, uses; } sym[100];
int nsym;
/* place of the name in the symbol table, a new name is added */
int install(const char *s) {
    int i;
    for (i = 0; i < nsym; i++) if (!strcmp(sym[i].name, s)) { sym[i].uses++; return i + 1; }
    if (nsym == 100) return 0;
    strncpy(sym[nsym].name, s, 39);
    sym[nsym].line = line;
    sym[nsym].uses = 1;
    return ++nsym;
}
void attribute(int t, char *a) {
    const char *op[] = {"<", "LT", "<=", "LE", ">", "GT", ">=", "GE", "==", "EQ", "!=", "NE"};
    int i;
    strcpy(a, "-");
    if (t == IDENTIFIER) sprintf(a, "entry %d", install(yytext));
    if (t == INTEGER) sprintf(a, "%d", atoi(yytext));
    if (t == DECIMAL) sprintf(a, "%.4f", atof(yytext));
    if (t == TIME) sprintf(a, "%d minutes", atoi(yytext) * 60 + atoi(yytext + 3));
    if (t == STRING) sprintf(a, "%d characters", yyleng - 2);
    if (t == RELOP) for (i = 0; i < 12; i += 2) if (!strcmp(yytext, op[i])) strcpy(a, op[i+1]);
}
void show(int n, int t, const char *a) { printf("%4d %5d  %-12s%-22s%s\n", n, line, name[t], yytext, a); }
void scan() {
    int t, n = 0, errors = 0, i;
    char a[60];
    printf("%4s %5s  %-12s%-22s%s\n", "No.", "Line", "Token", "Lexeme", "Attribute");
    while ((t = yylex())) {
        if (t < BADTIME) { attribute(t, a); show(++n, t, a); continue; }
        errors++;
        if (t == BADTIME) {
            printf("  *** line %d: %s is not a time from 00:00 to 23:59\n", line, yytext);
            show(++n, TIME, "no value (recovery)");
        } else if (t == BADSTRING) {
            int k = yyleng;
            printf("  *** line %d: message is not closed: %s\n", line, yytext);
            while (k > 1 && (yytext[k-1] == ' ' || yytext[k-1] == ';' || yytext[k-1] == '\r')) k--;
            yyless(k);                      /* the ; goes back to the input */
            show(++n, STRING, "closed here (recovery)");
        } else if (t == BADNUMBER) printf("  *** line %d: %s is not a number, skipped\n", line, yytext);
        else printf("  *** line %d: unknown character %s, skipped\n", line, yytext);
    }
    printf("\nSymbol table\n");
    for (i = 0; i < nsym; i++) printf("%4d  %-12s first line %d, used %d times\n", i + 1, sym[i].name, sym[i].line, sym[i].uses);
    printf("\n%d tokens, %d comments removed, %d errors, last line %d\n", n, comments, errors, line);
}
/* 1 if the whole text is one token of kind t */
int whole(const char *s, int t, int state) {
    int r;
    YY_BUFFER_STATE b = yy_scan_string(s);
    BEGIN(state);
    r = yylex() == t && yyleng == (int)strlen(s);
    yy_delete_buffer(b);
    return r;
}
/* tests all texts of 1 to max characters of the alphabet */
void all(const char *alpha, int max, int t, int state) {
    int len, i, k = strlen(alpha), tested = 0, ok = 0;
    char s[8], first[8] = "", last[8] = "";
    for (len = 1; len <= max; len++) {
        int total = 1, x;
        for (i = 0; i < len; i++) total *= k;
        for (x = 0; x < total; x++) {
            int y = x;
            s[len] = 0;
            for (i = len - 1; i >= 0; i--) { s[i] = alpha[y % k]; y /= k; }
            tested++;
            if (!whole(s, t, state)) continue;
            if (!ok++) strcpy(first, s);
            strcpy(last, s);
        }
    }
    printf("%-9s %6d texts tested, %4d accepted, first %s, last %s\n", name[t], tested, ok, first, last);
}
int main(int argc, char **argv) {
    const char *t[] = {"00:00", "09:59", "18:30", "19:60", "23:59", "24:00", "7:30", "25:61"}, *h[] = {"0", "9", "99", "119", "120", "121", "130", "007"};
    int i;
    if (argc < 2) { printf("use: dronetok FILE | -time | -alt\n"); return 1; }
    if (!strcmp(argv[1], "-time")) {
        all("0123456789:", 5, TIME, INITIAL);
        for (i = 0; i < 8; i++) printf("  %-6s %s\n", t[i], whole(t[i], TIME, INITIAL) ? "accepted" : "rejected");
    } else if (!strcmp(argv[1], "-alt")) {
        all("0123456789", 4, ALTITUDE, HEIGHT);
        for (i = 0; i < 8; i++) printf("  %-6s %s\n", h[i], whole(h[i], ALTITUDE, HEIGHT) ? "accepted" : "rejected");
        printf("Only the altitude rule, without INTEGER, on the text 130:");
        yy_scan_string("130");
        BEGIN(HEIGHT);
        while ((i = yylex())) printf("  %s \"%s\"", i == ALTITUDE ? "ALTITUDE" : "unknown", yytext);
        printf("\n");
    } else {
        if (!(yyin = fopen(argv[1], "r"))) { printf("cannot open %s\n", argv[1]); return 1; }
        scan();
    }
    return 0;
}
