# Lab experiment 5: count integer and floating-point constants
Name: Vino Aldrin E, Reg. No.: 192511481

| File | What it is |
|---|---|
| `constants.l` | LEX program |
| `constants.c` | C file made from it with flex |
| `input.txt` | Input |

## Run
```
flex constants.l
gcc lex.yy.c -o constants
constants < input.txt
```
## Output (OnlineGDB)
![output](output.png)
