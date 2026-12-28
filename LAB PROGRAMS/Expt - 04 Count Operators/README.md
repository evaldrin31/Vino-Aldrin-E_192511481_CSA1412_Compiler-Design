# Lab experiment 4: count operators
Name: Vino Aldrin E, Reg. No.: 192511481

| File | What it is |
|---|---|
| `operators.l` | LEX program |
| `operators.c` | C file made from it with flex |
| `input.txt` | Input |

## Run
```
flex operators.l
gcc lex.yy.c -o operators
operators < input.txt
```
## Output (OnlineGDB)
![output](output.png)
