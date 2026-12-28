# Assignment 1, Part 1: DroneScript compiler
Name: Vino Aldrin E, Reg. No.: 192511481

| File | What it is |
|---|---|
| `Assignment 1 Part 1.pdf` | Answers for Tasks 1 to 4 |
| `dronescript.l` | LEX program |
| `dronescript.c` | C file made from it with flex |
| `sample.txt` | Sample mission from the question |
| `errors.txt` | Four wrong missions and one correct mission |

## Run
```
flex dronescript.l
gcc -std=gnu99 lex.yy.c -o dronescript
dronescript sample.txt
```
## Output for sample.txt
![sample 1](screenshots/sample-1.png)
![sample 2](screenshots/sample-2.png)
![sample 3](screenshots/sample-3.png)
![sample 4](screenshots/sample-4.png)
## Output for errors.txt
![errors 1](screenshots/errors-1.png)
![errors 2](screenshots/errors-2.png)
![errors 3](screenshots/errors-3.png)
![errors 4](screenshots/errors-4.png)
![errors 5](screenshots/errors-5.png)
