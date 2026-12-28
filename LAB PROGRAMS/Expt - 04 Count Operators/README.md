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
## Structure of the code
A LEX program has three parts, separated by `%%`:

1. **Definitions** `%{ ... %}`: header files and counters
2. **Rules** `pattern { action }`: what to find and what to do
3. **User code**: `main()` calls `yylex()` and prints the counts, `yywrap()` returns 1 at the end of the input

| Code | What it does |
|---|---|
| <code>int a = 0, r = 0, s = 0;</code> | Three counters: arithmetic, relational and assignment operators |
| <code>&quot;&lt;=&quot;&#124;&quot;&gt;=&quot;&#124;&quot;==&quot;&#124;&quot;!=&quot;&#124;&quot;&lt;&quot;&#124;&quot;&gt;&quot;</code> | Relational operator: print it and add 1 to r |
| <code>&quot;=&quot;&#124;&quot;+=&quot;&#124;&quot;-=&quot;&#124;&quot;&#42;=&quot;&#124;&quot;/=&quot;&#124;&quot;%=&quot;</code> | Assignment operator: print it and add 1 to s |
| <code>&quot;+&quot;&#124;&quot;-&quot;&#124;&quot;&#42;&quot;&#124;&quot;/&quot;&#124;&quot;%&quot;</code> | Arithmetic operator: print it and add 1 to a |
| <code>printf(&quot;%-3s ...&quot;, yytext)</code> | Prints the operator in a column that is 3 characters wide |
| <code>main()</code> | Calls yylex() and then prints the three counters |

<b>Why >= is one operator:</b> <code>&gt;=</code> has two characters and <code>&gt;</code> has only one. LEX takes the longest match, so <code>&gt;=</code> is one relational operator and is not counted as <code>&gt;</code> and <code>=</code>.

## Output on my laptop
![output](output.png)
