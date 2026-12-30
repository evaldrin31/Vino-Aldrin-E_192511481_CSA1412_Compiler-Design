# runs all programs and saves a picture of every page (Vino Aldrin E, 192511481)
$env:PATH = 'C:\Program Files (x86)\GnuWin32\bin;C:\Program Files\CodeBlocks\MinGW\bin;' + $env:PATH
$env:PYTHONIOENCODING = 'utf-8'; [Console]::OutputEncoding = [Text.Encoding]::UTF8
Set-Location $PSScriptRoot
New-Item -ItemType Directory -Force screenshots | Out-Null
'started' | Set-Content log.txt
"$(Get-Date -Format 'dd-MM-yyyy HH:mm'), $((flex --version) -join ' '), $((gcc --version)[0])" | Set-Content output.txt -Encoding utf8
function page($t) { Clear-Host; Write-Host "CSA1412 Assignment 1 Part 2 - $t" -Fore Cyan; Write-Host "Vino Aldrin E, 192511481`n" -Fore Cyan }
function run($c) {
    Write-Host "> $c" -Fore Yellow; "> $c" | Add-Content output.txt -Encoding utf8
    "@echo off`r`n$c" | Set-Content step.cmd -Encoding ascii
    cmd /c step.cmd 2>&1 | ForEach-Object { "$_" } | Tee-Object -Variable o | Out-Host
    $o | Add-Content output.txt -Encoding utf8
}
function snap($n) { powershell -NoProfile -ExecutionPolicy Bypass -File snap.ps1 $n 2>&1 | Add-Content log.txt }
page 'Building the scanner with LEX'
run 'flex dronetok.l'
run 'gcc -O2 lex.yy.c -o dronetok'
run 'dir /b *.l *.c *.exe'
run 'flex -owrong.c wrongorder.l'
run 'gcc wrong.c -o wrongorder'
snap build
page 'Task 6: all tokens of the sample mission'
run 'type sample.txt'
run 'dronetok sample.txt'
snap sample
page 'Task 5: the three faulty lines'
run 'type faulty.txt'
run 'dronetok faulty.txt'
snap faulty
page 'Task 5: comments, white space and line numbers'
run 'type comments.txt'
run 'dronetok comments.txt'
snap comments
page 'Task 6: definitions of time and altitude, every text tested'
run 'dronetok -time'
run 'dronetok -alt'
snap time
page 'Task 6: keywords and identifiers, both orders of the rules'
run 'type words.txt'
run 'dronetok words.txt'
run 'echo wrong order of the rules:'
run 'wrongorder.exe < words.txt'
snap words
page 'Task 5: buffer pair without and with sentinels'
run 'gcc -O2 buffer.c -o buffer'
run 'buffer'
snap buffer
Remove-Item lex.yy.c, wrong.c, *.exe, step.cmd -ErrorAction SilentlyContinue
Compress-Archive -Force -Path output.txt, screenshots -DestinationPath result.zip
'finished' | Add-Content log.txt
Start-Sleep 2
