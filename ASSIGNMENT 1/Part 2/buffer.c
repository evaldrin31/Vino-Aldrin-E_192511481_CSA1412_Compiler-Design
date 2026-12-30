/* Buffer pair with and without sentinels, counts the tests for each character
   Vino Aldrin E, 192511481 */
#include <stdio.h>
#include <string.h>
#define N 4096
#define EOFCH '\0'
char buf[2 * N + 2];
long tests, chars, loads;
FILE *f;
/* fills one half and writes the sentinel behind the last character */
int load(int half) {
    char *p = buf + half * (N + 1);
    int n = fread(p, 1, N, f);
    p[n] = EOFCH;
    loads++;
    return n;
}
void without() {
    int half = 0, i = 0, n = load(0);
    while (1) {
        tests++;                                /* test 1: end of the half? */
        if (i == n) { half = 1 - half; n = load(half); i = 0; if (!n) return; }
        tests++;                                /* test 2: which character? */
        switch (buf[half * (N + 1) + i++]) { default: chars++; }
    }
}
void with() {
    char *forward = buf;
    load(0);
    while (1) {
        tests++;                                /* only test: which character? */
        switch (*forward++) {
        case EOFCH:
            tests++;                            /* only here: end of a half or end of the file? */
            if (forward == buf + N + 1) { load(1); forward = buf + N + 1; }
            else if (forward == buf + 2 * N + 2) { load(0); forward = buf; }
            else return;
            break;
        default: chars++;
        }
    }
}
int main() {
    int size[] = {100, 1000, 10000, 100000}, i, k;
    long a, c;
    printf("%-10s%-13s%-9s%-18s%-15s%s\n", "Missions", "Characters", "Loads", "Without sentinel", "With sentinel", "Tests per character");
    for (i = 0; i < 4; i++) {
        f = fopen("big.txt", "wb");
        for (k = 1; k <= size[i]; k++) fprintf(f, "MISSION m%d IF battery >= 40 AND wind < 25 AND time <= 18:30 THEN GOTO 13.0827 80.2707 ALT 120 LOG \"Deliver medicine\" ;\n", k);
        fclose(f);
        f = fopen("big.txt", "rb"); tests = chars = 0; without(); a = tests; c = chars; fclose(f);
        f = fopen("big.txt", "rb"); tests = chars = loads = 0; with(); fclose(f);
        if (c != chars) { printf("different number of characters\n"); return 1; }
        printf("%-10d%-13ld%-9ld%-18ld%-15ld%.4f and %.4f\n", size[i], c, loads, a, tests, (double)a / c, (double)tests / c);
    }
    remove("big.txt");
    return 0;
}
