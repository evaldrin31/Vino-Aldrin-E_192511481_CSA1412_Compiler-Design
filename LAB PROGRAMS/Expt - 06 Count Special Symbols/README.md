# Lab experiment 6: count special symbols
Name: Vino Aldrin E, Reg. No.: 192511481

| File | What it is |
|---|---|
| `symbols.l` | LEX program |
| `symbols.c` | C file made from it with flex |
| `input.c` | Input |

## Run
```
flex symbols.l
gcc lex.yy.c -o symbols
symbols < input.c
```
## Output (OnlineGDB)
![output](output.png)
