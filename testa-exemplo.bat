@echo off
setlocal

if "%~1"=="" (
    echo Uso: %~nx0 caminho-do-exemplo.py
    exit /b 1
)
if not exist "%~f1" (
    echo Exemplo nao encontrado: "%~f1"
    exit /b 1
)

set "example=%~f1"
set "example_dir=%~dp1"
set "output=%~dp0build\win64"

if not exist "%output%\_dvcs.pyd" goto no_build
if not exist "%output%\dvcs.py" goto no_build

if defined PYTHONPATH (
    set "PYTHONPATH=%output%;%PYTHONPATH%"
) else (
    set "PYTHONPATH=%output%"
)

pushd "%example_dir%" || exit /b 1
python "%example%"
set "result=%errorlevel%"
popd
exit /b %result%

:no_build
echo Execute build-win64.bat antes de rodar os exemplos.
exit /b 1
