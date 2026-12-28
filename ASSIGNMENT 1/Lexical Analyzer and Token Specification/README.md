# Assignment 1 (CO1): Lexical Analyzer and Token Specification
Name: Vino Aldrin E, Reg. No.: 192511481

Lexical analyzer for the drone mission language DroneScript, written with LEX.

| File | What it is |
|---|---|
| `Lexical Analyzer and Token Specification.pdf` | Assignment |
| `dronelex.l` | LEX program |
| `dronelex.c` | C file made from it with flex |
| `sample.txt`, `depots.txt` | Correct missions |
| `errors.txt` | Missions with eight lexical errors |
| `*-output.txt` | Output of the program |

## Run
```
flex dronelex.l
gcc -std=gnu99 lex.yy.c -o dronelex
dronelex sample.txt
dronelex errors.txt
dronelex -speed
```
## Structure of the program
| Part | Content |
|---|---|
| Definitions | Token numbers, line and column counter, regular definitions such as `digit`, `hour`, `time` |
| Rules | One pattern and action for each token, then the patterns for wrong words |
| User code | `scan()` calls `yylex()`, `lookup()` is the symbol table, `attribute()` calculates the values |

## Result
| File | Tokens | Lexical errors |
|---|---|---|
| `sample.txt` | 23 | 0 |
| `depots.txt` | 55 | 0 |
| `errors.txt` | 52 | 8 |
