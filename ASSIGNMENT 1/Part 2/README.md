# Assignment 1 (CO1), Part 2: Role of the Lexical Analyzer and Specification of Tokens
Name: Vino Aldrin E, Reg. No.: 192511481
CSA1412 Compiler Design, Slot B, session of 30-12-2026

Tasks 5 and 6 for the drone mission language DroneScript.

| File | What it is |
|---|---|
| `Assignment 1 Part 2.pdf` | Assignment |
| `dronetok.l` | LEX program with all regular definitions and error recovery |
| `wrongorder.l` | LEX program with the identifier rule before the keyword rule, to show why the order matters |
| `buffer.c` | Buffer pair without and with sentinels |
| `sample.txt` | Sample mission |
| `faulty.txt` | The three faulty lines of Task 5 |
| `comments.txt`, `words.txt` | Tests for comments and keywords |
| `output.txt` | Complete output from my laptop |
| `RUN PART 2.bat` | Runs everything again (uses `run.ps1` and `snap.ps1`) |

## Run
```
flex dronetok.l
gcc -O2 lex.yy.c -o dronetok
dronetok sample.txt
dronetok faulty.txt
dronetok -time
dronetok -alt
```
## Result
| Test | Result |
|---|---|
| Sample mission | 23 tokens, 0 errors |
| Faulty lines | 3 errors with line number, scanning goes on |
| Time 00:00 to 23:59 | 1440 of 177155 texts accepted |
| Altitude 0 to 120 | 121 of 11110 texts accepted |
| Buffer | 1 test per character with a sentinel, 2 without |

## Output on my laptop
![build](screenshots/build.png)
![sample](screenshots/sample.png)
![faulty](screenshots/faulty.png)
![comments](screenshots/comments.png)
![time and altitude](screenshots/time.png)
![keywords](screenshots/words.png)
![buffer](screenshots/buffer.png)
