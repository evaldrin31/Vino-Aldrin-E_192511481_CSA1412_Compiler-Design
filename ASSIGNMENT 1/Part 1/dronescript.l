%{
/* DroneScript compiler - CSA1412 Compiler Design, Assignment 1 Part 1
   Name: Vino Aldrin E   Reg. No.: 192511481
   run: flex dronescript.l
        gcc -std=gnu99 lex.yy.c -o dronescript
        dronescript sample.txt */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdarg.h>
enum {END, KEYWORD, IDENTIFIER, INTEGER, DECIMAL, TIME, STRING, RELOP, SEMI};
const char *tname[] = {"END", "KEYWORD", "IDENTIFIER", "INTEGER", "DECIMAL", "TIME", "STRING", "RELOP", "SEMICOLON"};
int line = 1, errors = 0;
%}
%option noyywrap
%%
"MISSION"|"IF"|"AND"|"OR"|"THEN"|"GOTO"|"ALT"|"LOG"|"LAND"|"RETURN"  { return KEYWORD; }
[A-Za-z_][A-Za-z0-9_]*               { return IDENTIFIER; }
([01][0-9]|2[0-3]):[0-5][0-9]        { return TIME; }
[0-9]+:[0-9]+                        { printf("Line %d: lexical error, wrong time %s\n", line, yytext); errors++; }
-?[0-9]+\.[0-9]+                     { return DECIMAL; }
-?[0-9]+                             { return INTEGER; }
\"[^"\n]*\"                          { return STRING; }
\"[^"\n]*                            { printf("Line %d: lexical error, message is not closed\n", line); errors++; }
"<="|">="|"=="|"!="|"<"|">"          { return RELOP; }
";"                                  { return SEMI; }
("#"|"//").*                         ;
[ \t\r]+                             ;
\n                                   { line++; }
.                                    { printf("Line %d: lexical error, unknown symbol %s\n", line, yytext); errors++; }
%%
typedef struct { int type, line; char text[80]; } Token;
typedef struct Node { char op[8], var[80], val[80]; int type, line; struct Node *l, *r; } Node;
typedef struct { char name[8], a[80], b[80]; int line; } Action;
Token tk[500];
Action act[50];
int n, p, nact, temp, label, count;
char mission[80];
struct { char name[80], kind[20], type[20]; int line; } sym[50];
int nsym;
void error(int ln, const char *kind, const char *fmt, ...) {
    va_list a;
    va_start(a, fmt);
    printf("Line %d: %s error, ", ln, kind);
    vprintf(fmt, a);
    printf("\n");
    va_end(a);
    errors++;
}
void addsym(const char *name, const char *kind, const char *type, int ln) {
    for (int i = 0; i < nsym; i++) if (!strcmp(sym[i].name, name)) return;
    if (nsym == 50) return;
    strcpy(sym[nsym].name, name);
    strcpy(sym[nsym].kind, kind);
    strcpy(sym[nsym].type, type);
    sym[nsym++].line = ln;
}
/* phase 2: syntax analysis, one function for each grammar rule */
int is(const char *s) { return tk[p].type == KEYWORD && !strcmp(tk[p].text, s); }
int need(int type, const char *word) {
    if (tk[p].type == type && (type != KEYWORD || !strcmp(tk[p].text, word))) { p++; return 1; }
    error(tk[p].line, "syntax", "expected %s before %s", word, tk[p].type == END ? "end of file" : tk[p].text);
    return 0;
}
Node *newnode(const char *op, Node *l, Node *r) {
    Node *t = calloc(1, sizeof(Node));
    strcpy(t->op, op);
    t->l = l;
    t->r = r;
    return t;
}
Node *rel() {
    if (!need(IDENTIFIER, "a sensor name")) return NULL;
    Node *t = newnode("", NULL, NULL);
    strcpy(t->var, tk[p-1].text);
    t->line = tk[p-1].line;
    if (!need(RELOP, "a relational operator")) return NULL;
    strcpy(t->op, tk[p-1].text);
    if (tk[p].type != INTEGER && tk[p].type != DECIMAL && tk[p].type != TIME) { need(INTEGER, "a value"); return NULL; }
    t->type = tk[p].type;
    strcpy(t->val, tk[p++].text);
    return t;
}
Node *andcond() {
    Node *t = rel();
    while (t && is("AND")) { p++; Node *r = rel(); t = r ? newnode("AND", t, r) : NULL; }
    return t;
}
Node *cond() {
    Node *t = andcond();
    while (t && is("OR")) { p++; Node *r = andcond(); t = r ? newnode("OR", t, r) : NULL; }
    return t;
}
int action() {
    Action *a = &act[nact];
    if (nact == 50 || !(is("GOTO") || is("ALT") || is("LOG") || is("LAND") || is("RETURN"))) return need(KEYWORD, "an action");
    memset(a, 0, sizeof(Action));
    strcpy(a->name, tk[p].text);
    a->line = tk[p++].line;
    if (!strcmp(a->name, "GOTO")) {
        if (!need(DECIMAL, "latitude")) return 0;
        strcpy(a->a, tk[p-1].text);
        if (!need(DECIMAL, "longitude")) return 0;
        strcpy(a->b, tk[p-1].text);
    } else if (!strcmp(a->name, "ALT")) {
        if (!need(INTEGER, "height")) return 0;
        strcpy(a->a, tk[p-1].text);
    } else if (!strcmp(a->name, "LOG")) {
        if (!need(STRING, "a message")) return 0;
        strcpy(a->a, tk[p-1].text);
    }
    nact++;
    return 1;
}
Node *parse() {
    nact = 0;
    if (!need(KEYWORD, "MISSION") || !need(IDENTIFIER, "mission name")) return NULL;
    strcpy(mission, tk[p-1].text);
    addsym(mission, "mission", "-", tk[p-1].line);
    if (!need(KEYWORD, "IF")) return NULL;
    Node *t = cond();
    if (!t || !need(KEYWORD, "THEN")) return NULL;
    do if (!action()) return NULL; while (tk[p].type != SEMI && tk[p].type != END);
    return need(SEMI, ";") ? t : NULL;
}
void show(Node *t, int d) {
    if (!t->l) { printf("%*s%s\n%*s%s\n%*s%s\n", d, "", t->op, d + 3, "", t->var, d + 3, "", t->val); return; }
    printf("%*s%s\n", d, "", t->op);
    show(t->l, d + 3);
    show(t->r, d + 3);
}
/* phase 3: semantic analysis */
int minutes(const char *s) { return atoi(s) * 60 + atoi(s + 3); }
void range(int ln, const char *what, const char *v, double lo, double hi) {
    if (atof(v) < lo || atof(v) > hi) error(ln, "semantic", "%s %s is not between %g and %g", what, v, lo, hi);
    else printf("%s %s is between %g and %g: ok\n", what, v, lo, hi);
}
void check(Node *t) {
    if (t->l) { check(t->l); check(t->r); return; }
    if (!strcmp(t->var, "time")) {
        addsym(t->var, "sensor", "time", t->line);
        if (t->type != TIME) error(t->line, "semantic", "time is compared with %s", t->val);
        else printf("time %s: both sides are time, converted to %d minutes: ok\n", t->val, minutes(t->val));
    } else if (!strcmp(t->var, "battery") || !strcmp(t->var, "wind")) {
        addsym(t->var, "sensor", "number", t->line);
        if (t->type == TIME) error(t->line, "semantic", "%s is compared with a time", t->var);
        else range(t->line, t->var, t->val, 0, 100);
    } else error(t->line, "semantic", "%s is not a known sensor", t->var);
}
void checkactions() {
    for (int i = 0; i < nact; i++) {
        if (!strcmp(act[i].name, "GOTO")) {
            range(act[i].line, "latitude", act[i].a, -90, 90);
            range(act[i].line, "longitude", act[i].b, -180, 180);
        } else if (!strcmp(act[i].name, "ALT")) range(act[i].line, "altitude", act[i].a, 1, 120);
    }
}
/* phase 4: intermediate code */
void emit(const char *fmt, ...) {
    va_list a;
    va_start(a, fmt);
    printf("%2d  ", ++count);
    vprintf(fmt, a);
    printf("\n");
    va_end(a);
}
int code(Node *t) {
    if (t->l) {
        int a = code(t->l), b = code(t->r);
        emit("t%d = t%d %s t%d", ++temp, a, t->op, b);
    } else if (t->type == TIME) {
        emit("t%d = minutes(%s)", ++temp, t->val);
        emit("t%d = %s %s t%d", temp + 1, t->var, t->op, temp);
        temp++;
    } else emit("t%d = %s %s %s", ++temp, t->var, t->op, t->val);
    return temp;
}
void codeactions(int param) {
    for (int i = 0; i < nact; i++) {
        if (param) {
            int k = 0;
            if (act[i].a[0]) { emit("param %s", act[i].a); k++; }
            if (act[i].b[0]) { emit("param %s", act[i].b); k++; }
            emit("call %s, %d", act[i].name, k);
        } else emit("%s %s%s%s", act[i].name, act[i].a, act[i].b[0] ? ", " : "", act[i].b);
    }
}
/* phases 5 and 6: jumps instead of temporaries, then target code
   jump to label lab if the condition has the value want */
const char *opposite(const char *op) {
    const char *a[] = {"<", ">=", ">", "<=", "==", "!="};
    for (int i = 0; i < 6; i++) if (!strcmp(op, a[i])) return a[i ^ 1];
    return op;
}
const char *branch(const char *op) {
    const char *a[] = {"<", "BLT", ">=", "BGE", ">", "BGT", "<=", "BLE", "==", "BEQ", "!=", "BNE"};
    for (int i = 0; i < 12; i += 2) if (!strcmp(op, a[i])) return a[i+1];
    return "B";
}
void jump(Node *t, int want, int lab, int target) {
    if (t->l) {
        if (!strcmp(t->op, want ? "OR" : "AND")) {
            jump(t->l, want, lab, target);
            jump(t->r, want, lab, target);
        } else {
            int skip = ++label;
            jump(t->l, !want, skip, target);
            jump(t->r, want, lab, target);
            printf("L%d:\n", skip);
        }
        return;
    }
    char v[80];
    if (t->type == TIME) sprintf(v, "%d", minutes(t->val)); else strcpy(v, t->val);
    const char *op = want ? t->op : opposite(t->op);
    if (target) {
        emit("LDS R1, %s", t->var);
        emit("CMP R1, #%s", v);
        emit("%s L%d", branch(op), lab);
    } else emit("if %s %s %s goto L%d", t->var, op, v, lab);
}
void targetactions() {
    for (int i = 0; i < nact; i++) {
        if (act[i].a[0]) emit("MOV R1, #%s", act[i].a);
        if (act[i].b[0]) emit("MOV R2, #%s", act[i].b);
        emit("SVC %s", act[i].name);
    }
}
int main(int argc, char **argv) {
    int ok = 0, bad = 0;
    printf("DroneScript compiler - Vino Aldrin E, 192511481\n");
    if (argc > 1 && !(yyin = fopen(argv[1], "r"))) { printf("cannot open %s\n", argv[1]); return 1; }
    for (;;) {
        int t, first = errors;
        n = p = nsym = temp = label = count = 0;
        while (n < 499 && (t = yylex())) {
            tk[n].type = t;
            tk[n].line = line;
            snprintf(tk[n].text, 80, "%s", yytext);
            n++;
            if (t == SEMI) break;
        }
        if (!n) break;
        tk[n].type = END;
        tk[n].line = line;
        printf("\n1. LEXICAL ANALYSIS: %d tokens\n", n);
        for (int i = 0; i < n; i++) printf("%2d  %-11s %s\n", i + 1, tname[tk[i].type], tk[i].text);
        if (errors > first) { printf("Mission rejected\n"); bad++; continue; }
        Node *c = parse();
        if (!c) { printf("Mission rejected\n"); bad++; continue; }
        printf("\n2. SYNTAX ANALYSIS: syntax tree\nMISSION\n   %s\n   IF\n", mission);
        show(c, 6);
        printf("   THEN\n");
        for (int i = 0; i < nact; i++) printf("      %s %s %s\n", act[i].name, act[i].a, act[i].b);
        printf("\n3. SEMANTIC ANALYSIS\n");
        check(c);
        checkactions();
        printf("\nSYMBOL TABLE\n%-12s%-10s%-9s%s\n", "name", "kind", "type", "line");
        for (int i = 0; i < nsym; i++) printf("%-12s%-10s%-9s%d\n", sym[i].name, sym[i].kind, sym[i].type, sym[i].line);
        if (errors > first) { printf("Mission rejected\n"); bad++; continue; }
        printf("\n4. INTERMEDIATE CODE\n");
        emit("ifFalse t%d goto L1", code(c));
        codeactions(1);
        printf("L1:\n");
        emit("end");
        printf("\n5. OPTIMIZED CODE\n");
        count = 0;
        label = 1;
        jump(c, 0, 1, 0);
        codeactions(0);
        printf("L1:\n");
        emit("end");
        printf("\n6. TARGET CODE\n");
        count = 0;
        label = 1;
        jump(c, 0, 1, 1);
        targetactions();
        printf("L1:\n");
        emit("HLT");
        printf("Mission accepted\n");
        ok++;
    }
    printf("\n%d accepted, %d rejected, %d errors\n", ok, bad, errors);
    return 0;
}
