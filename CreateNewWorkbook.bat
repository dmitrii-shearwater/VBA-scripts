@echo off
setlocal enabledelayedexpansion

set "ROOT_DIR=%~dp0"
set "BIN_DIR=%ROOT_DIR%bin"
set "SRC_DIR=%ROOT_DIR%src"
set "SETUP_DIR=%ROOT_DIR%setup"
set "TEMPLATE=%SETUP_DIR%\template.xlsm"
set "SYNC_SCRIPT=%ROOT_DIR%SyncSrcTemplates.bat"

if not exist "%BIN_DIR%" mkdir "%BIN_DIR%"
if not exist "%SRC_DIR%" mkdir "%SRC_DIR%"

if not exist "%TEMPLATE%" (
  echo [ERROR] template.xlsm not found in root directory.
  pause
  exit /b 1
)

echo.
set /p NEWNAME=Enter new Excel macro-enabled filename (without .xlsm): 
if "%NEWNAME%"=="" (
  echo No name entered. Exiting.
  goto :eof
)

set "BASENAME=%NEWNAME%"
if /i not "%BASENAME:~-5%"==".xlsm" set "BASENAME=%BASENAME%.xlsm"
set "NEWFILE=%BIN_DIR%\%BASENAME%"

if exist "%NEWFILE%" (
  echo.
  echo File "%BASENAME%" already exists in bin.
  choice /m "Overwrite it"
  if errorlevel 2 (
    echo Skipped copying template.
    goto :run_decombine
  )
)

echo.
echo Copying template.xlsm to bin as "%BASENAME%"...
copy /Y "%TEMPLATE%" "%NEWFILE%" >nul

if not exist "%SRC_DIR%\%BASENAME%" (
    mkdir "%SRC_DIR%\%BASENAME%"
)

:run_decombine
echo.
echo Running: cscript //nologo vbac.wsf decombine
pushd "%ROOT_DIR%"
cscript //nologo vbac.wsf decombine
popd

echo.
if exist "%SYNC_SCRIPT%" (
  echo Calling SyncSrcTemplates.bat ...
  CALL "%SYNC_SCRIPT%"
) else (
  echo [WARN] SyncSrcTemplates.bat not found at "%SYNC_SCRIPT%".
  echo Skipping sync/combine step.
)

echo.
echo Done (creation workflow).
pause