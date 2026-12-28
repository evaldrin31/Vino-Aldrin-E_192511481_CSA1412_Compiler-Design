# Lab experiment 3: valid or invalid identifier using LEX
Name: Vino Aldrin E, Reg. No.: 192511481

| File | What it is |
|---|---|
| `identifier.l` | LEX program |
| `identifier.c` | C file made from it with flex |
| `input.txt` | The 7 inputs |

## Run
```
flex identifier.l
gcc lex.yy.c -o identifier
identifier < input.txt
```
## Output (OnlineGDB)
![output 1](output-1.png)
![output 2](output-2.png)
