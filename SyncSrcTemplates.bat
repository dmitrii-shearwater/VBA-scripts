@echo off
setlocal enabledelayedexpansion

set "ROOT_DIR=%~dp0"
set "SRC_DIR=%ROOT_DIR%src"
set "SETUP_DIR=%ROOT_DIR%setup"
set "TEMPLATE_BAS=%SETUP_DIR%\modGitOnSave.bas"
set "TEMPLATE_DCM=%SETUP_DIR%\ThisWorkbook.dcm"

if not exist "%SRC_DIR%" (
  echo [ERROR] src folder not found.
  pause
  exit /b 1
)

if not exist "%TEMPLATE_BAS%" (
  echo [WARN] Missing "%TEMPLATE_BAS%". Will skip adding modGitOnSave.bas.
)
if not exist "%TEMPLATE_DCM%" (
  echo [WARN] Missing "%TEMPLATE_DCM%". Will skip adding ThisWorkbook.dcm.
)

echo.
echo Checking each subfolder in src...
for /d %%D in ("%SRC_DIR%\*") do (
  if exist "%%D\" (
    if exist "%TEMPLATE_BAS%" (
      if not exist "%%D\modGitOnSave.bas" (
        copy /Y "%TEMPLATE_BAS%" "%%D\modGitOnSave.bas" >nul
        echo Added: %%~nxD\modGitOnSave.bas
      )
    )
    if exist "%TEMPLATE_DCM%" (
      if not exist "%%D\ThisWorkbook.dcm" (
        copy /Y "%TEMPLATE_DCM%" "%%D\ThisWorkbook.dcm" >nul
        echo Added: %%~nxD\ThisWorkbook.dcm
      )
    )
  )
)

echo.
echo Running: cscript //nologo vbac.wsf combine
pushd "%ROOT_DIR%"
cscript //nologo vbac.wsf combine
popd

echo.
echo Done (sync + combine).
if "%CMDCMDLINE%"=="%CMDCMDLINE:~0,1%" pause
