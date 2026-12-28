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
## Structure of the code
A LEX program has three parts, separated by `%%`:

1. **Definitions** `%{ ... %}`: header files and counters
2. **Rules** `pattern { action }`: what to find and what to do
3. **User code**: `main()` calls `yylex()` and prints the counts, `yywrap()` returns 1 at the end of the input

| Code | What it does |
|---|---|
| <code>int i = 0, f = 0;</code> | Two counters: integer and floating-point constants |
| <code>[A-Za-z&#95;][A-Za-z0-9&#95;]&#42;  ;</code> | Identifiers and keywords are ignored, so the 1 in a name like num1 is not counted |
| <code>[0-9]+&quot;.&quot;[0-9]+</code> | Digits, a point and digits: floating-point constant, add 1 to f |
| <code>[0-9]+</code> | Only digits: integer constant, add 1 to i |
| <code>printf(&quot;%-6s ...&quot;, yytext)</code> | Prints the constant in a column that is 6 characters wide |
| <code>main()</code> | Calls yylex() and then prints both counters |

<b>Why 3.14 is one constant:</b> the integer rule matches only <code>3</code>, but the floating-point rule matches <code>3.14</code>. The longest match wins, so 3.14 is counted once as a floating-point constant.

## Output on my laptop
![output](output.png)
