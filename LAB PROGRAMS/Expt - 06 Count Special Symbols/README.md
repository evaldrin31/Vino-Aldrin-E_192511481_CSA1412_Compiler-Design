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
## Structure of the code
A LEX program has three parts, separated by `%%`:

1. **Definitions** `%{ ... %}`: header files and counters
2. **Rules** `pattern { action }`: what to find and what to do
3. **User code**: `main()` calls `yylex()` and prints the counts, `yywrap()` returns 1 at the end of the input

| Code | What it does |
|---|---|
| <code>int count = 0;</code> | One counter for all special symbols |
| <code>[(){}&#92;[&#92;];,#&amp;]</code> | A character class: it matches one character from this list |
| <code>&#92;[  &#92;]</code> | The backslash is needed because [ and ] have a special meaning in a character class |
| <code>printf(&quot;%s &quot;, yytext); count++;</code> | Prints the symbol and adds 1 to the counter |
| <code>.&#124;&#92;n  ;</code> | Letters, digits, spaces and operators are ignored |
| <code>main()</code> | Calls yylex() and then prints the counter |

<b>Check of the count:</b> ( ) = 2, { } = 2, [ ] two times = 4, ; three times = 3. Together 2 + 2 + 4 + 3 = <b>11</b>. The sign = is an operator, so it is not counted here.

## Output on my laptop
![output](output.png)
