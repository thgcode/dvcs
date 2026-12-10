@echo off
setlocal
cd /d "%~dp0.." || exit /b 1

if not "%~1"=="" set "DVCS_ZIG=%~1"
if not defined DVCS_ZIG set "DVCS_ZIG=zig"
"%DVCS_ZIG%" version >nul 2>&1 || (
    echo Instale o Zig ou indique o caminho de zig.exe como argumento.
    exit /b 1
)

call build-win64.bat || exit /b 1
"%DVCS_ZIG%" dlltool -m i386:x86-64 -d src/c/dvc.def -l build/win64/libdvc.dll.a || exit /b 1
for /r "exemplos\c" %%F in (*.c) do (
    "%DVCS_ZIG%" cc -target x86_64-windows-gnu -Wall -Wextra -Werror -Ibuild/win64 "%%F" build/win64/libdvc.dll.a -o "build/win64/%%~nF.exe" || exit /b 1
)

set "javaTarget=--release 8 -Xlint:-options"
javac -version 2>&1 | findstr /b /c:"javac 1.8." >nul && set "javaTarget=-source 8 -target 8"
javac %javaTarget% -encoding UTF-8 -d build/win64/java bindings/java/dvcs/Dvcs.java || exit /b 1
for /r "exemplos\java" %%F in (*.java) do (
    javac %javaTarget% -encoding UTF-8 -cp build/win64/java -d build/win64/java "%%F" || exit /b 1
)
javac %javaTarget% -encoding UTF-8 -cp build/win64/java -d build/win64/java testes/java/TestaJni.java || exit /b 1
