@echo off
title Kozmetik Magaza Otomasyonu
cd /d "%~dp0"
if not exist out mkdir out
javac -encoding UTF-8 -cp "lib/*" -d out src\com\kozmetik\*.java
if %errorlevel% neq 0 (
    echo Derleme hatasi olustu!
    pause
    exit /b 1
)
java -Dfile.encoding=UTF-8 -cp "out;lib/*" com.kozmetik.App
pause