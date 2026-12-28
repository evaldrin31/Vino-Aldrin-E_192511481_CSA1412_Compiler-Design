# Lab experiment 2: count keywords and identifiers
Name: Vino Aldrin E, Reg. No.: 192511481

`keywords.l` is the LEX program, `keywords.c` is the C file made from it with flex.
```
flex keywords.l
gcc lex.yy.c -o keywords
keywords input.c
```
The output is in `output.txt`: 5 keywords and 9 identifiers.
