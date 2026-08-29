@echo off
setlocal

set "GUANWO_COMMAND=%~1"
if "%GUANWO_COMMAND%"=="" set "GUANWO_COMMAND=help"

if /I "%GUANWO_COMMAND%"=="help" goto help

where flutter >nul 2>&1
if errorlevel 1 (
  echo Flutter was not found in PATH. Install Flutter and reopen the terminal.
  exit /b 1
)

pushd "%~dp0\.."
if errorlevel 1 (
  echo Could not locate the repository root.
  exit /b 1
)

if /I "%GUANWO_COMMAND%"=="get" goto get
if /I "%GUANWO_COMMAND%"=="analyze" goto analyze
if /I "%GUANWO_COMMAND%"=="test" goto test
if /I "%GUANWO_COMMAND%"=="build" goto build
if /I "%GUANWO_COMMAND%"=="run" goto run
if /I "%GUANWO_COMMAND%"=="clean" goto clean

echo Unknown command: %GUANWO_COMMAND%
call :show_help
set "GUANWO_EXIT_CODE=2"
goto end

:get
call flutter pub get
set "GUANWO_EXIT_CODE=%ERRORLEVEL%"
goto end

:analyze
call flutter analyze --no-fatal-infos
set "GUANWO_EXIT_CODE=%ERRORLEVEL%"
goto end

:test
call flutter test
set "GUANWO_EXIT_CODE=%ERRORLEVEL%"
goto end

:build
call flutter pub get
if errorlevel 1 goto command_failed
call flutter build web --release
set "GUANWO_EXIT_CODE=%ERRORLEVEL%"
goto end

:run
call flutter pub get
if errorlevel 1 goto command_failed
call flutter run -d chrome
set "GUANWO_EXIT_CODE=%ERRORLEVEL%"
goto end

:clean
call flutter clean
set "GUANWO_EXIT_CODE=%ERRORLEVEL%"
goto end

:command_failed
set "GUANWO_EXIT_CODE=%ERRORLEVEL%"
goto end

:help
call :show_help
exit /b 0

:show_help
echo Guanwo development commands:
echo   scripts\guanwo.cmd help      Show this help
echo   scripts\guanwo.cmd get       Install Flutter dependencies
echo   scripts\guanwo.cmd analyze   Run static analysis
echo   scripts\guanwo.cmd test      Run tests
echo   scripts\guanwo.cmd build     Build the release Web app
echo   scripts\guanwo.cmd run       Run the app in Chrome
echo   scripts\guanwo.cmd clean     Remove build outputs
exit /b 0

:end
popd
exit /b %GUANWO_EXIT_CODE%
