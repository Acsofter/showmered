@echo off
rem Windows installer (cmd or PowerShell): runs install.sh with Git Bash.
rem Why: on Windows, `bash` usually resolves to the WSL one (C:\Windows\System32\bash.exe), which fails
rem when no distro is installed. This looks for the Git for Windows bash explicitly.
rem Usage:  install.cmd [--lang en^|es] C:\path\to\project
setlocal
if not defined KIT_LANG set "KIT_LANG=en"
set "TARGET="

rem `shift /1`: a plain `shift` would also move %0 and break %~dp0 below.
rem Like install.sh: --help is not a folder, and neither is an unknown option; two folders are an error.
:args
if "%~1"=="" goto endargs
if /i "%~1"=="--lang" goto lang
if /i "%~1"=="--idioma" goto lang
if /i "%~1"=="-h" goto help
if /i "%~1"=="--help" goto help
set "ARG=%~1"
if "%ARG:~0,1%"=="-" goto bad
if defined TARGET goto bad
set "TARGET=%~f1"
shift /1
goto args
:lang
set "KIT_LANG=%~2"
shift /1
shift /1
goto args
:help
call :usage
exit /b 0
:bad
call :usage 1>&2
exit /b 1
:usage
if /i "%KIT_LANG%"=="es" (echo Uso: install.cmd [--lang en^|es] C:\ruta\al\proyecto) else (echo Usage: install.cmd [--lang en^|es] C:\path\to\project)
exit /b 0
:endargs

if not defined TARGET goto bad

set "GITBASH="
if exist "%ProgramFiles%\Git\bin\bash.exe" set "GITBASH=%ProgramFiles%\Git\bin\bash.exe"
if not defined GITBASH if exist "%ProgramFiles(x86)%\Git\bin\bash.exe" set "GITBASH=%ProgramFiles(x86)%\Git\bin\bash.exe"
if not defined GITBASH if exist "%LocalAppData%\Programs\Git\bin\bash.exe" set "GITBASH=%LocalAppData%\Programs\Git\bin\bash.exe"
if not defined GITBASH (
  for /f "delims=" %%G in ('where git 2^>nul') do (
    if not defined GITBASH if exist "%%~dpG..\bin\bash.exe" set "GITBASH=%%~dpG..\bin\bash.exe"
  )
)
if not defined GITBASH (
  if /i "%KIT_LANG%"=="es" (echo No encuentro Git Bash. Instala Git for Windows: https://git-scm.com/download/win) else (echo Git Bash not found. Install Git for Windows: https://git-scm.com/download/win)
  exit /b 1
)

rem Forward slashes: bash reads "\" as an escape and would mangle the path.
set "TARGET=%TARGET:\=/%"
set "SCRIPT=%~dp0install.sh"
set "SCRIPT=%SCRIPT:\=/%"

"%GITBASH%" "%SCRIPT%" --lang "%KIT_LANG%" "%TARGET%"
exit /b %ERRORLEVEL%
