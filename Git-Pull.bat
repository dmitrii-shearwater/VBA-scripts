@echo off
setlocal enabledelayedexpansion

set "REPO_DIR=%~1"
if "%REPO_DIR%"=="" set "REPO_DIR=%cd%"

echo Repo directory: "%REPO_DIR%"
cd /d "%REPO_DIR%" || (echo ERROR: Folder not found. & pause & exit /b 1)

git --version >NUL 2>&1 || (echo ERROR: Git is not installed or not on PATH. & pause & exit /b 1)
git rev-parse --is-inside-work-tree >NUL 2>&1 || (echo ERROR: This folder is not a Git repository. & pause & exit /b 1)

for /f %%C in ('git status --porcelain ^| find /c /v ""') do set CHANGES=%%C
set "DID_STASH="
if NOT "%CHANGES%"=="0" (
  echo.
  echo You have %CHANGES% uncommitted change(s).
  2>nul choice /M "Stash them temporarily before switching branches?"
  if errorlevel 2 (
    echo Proceeding WITHOUT stashing...
  ) else if errorlevel 1 (
    echo Stashing...
    git stash push -u -m "auto-stash before branch switch" || (
      echo ERROR: Stash failed. Resolve and retry.
      pause
      exit /b 1
    )
    set "DID_STASH=1"
  ) else (
    echo (CHOICE not available; defaulting to NO stash)
  )
)

echo.
echo Fetching latest...
git fetch --all --prune
if errorlevel 1 (
  echo ERROR: Fetch failed (network/auth?).
  goto :unstash_and_fail
)

echo.
echo Remote branches (origin/*):
set /a i=0
for /f "delims=" %%b in ('
  git for-each-ref --format="%%(refname:short)" refs/remotes/origin ^
  ^| findstr /v /c:"origin/HEAD"
') do (
  set /a i+=1
  set "RB_!i!=%%b"
  echo   [!i!] %%b
)

if "%i%"=="0" (
  echo ERROR: No remote branches found under origin/.
  goto :unstash_and_fail
)

echo.
set /p NUM=Enter the number of the branch to pull (1-%i%): 
if not defined NUM (
  echo ERROR: No selection made.
  goto :unstash_and_fail
)

for /f "delims=0123456789" %%X in ("%NUM%") do set NONNUM=%%X
if defined NONNUM (
  echo ERROR: Please enter a number between 1 and %i%.
  goto :unstash_and_fail
)

set "SEL=!RB_%NUM%!"
if not defined SEL (
  echo ERROR: Invalid selection.
  goto :unstash_and_fail
)

set "LOCAL=%SEL:origin/=%"
echo.
echo Selected: %SEL%
echo Local branch name will be: %LOCAL%

git show-ref --verify --quiet "refs/heads/%LOCAL%"
if errorlevel 1 (
  echo Creating local branch "%LOCAL%" tracking "%SEL%"...
  git checkout -b "%LOCAL%" --track "%SEL%" || goto :unstash_and_fail
) else (
  echo Checking out existing local branch "%LOCAL%"...
  git checkout "%LOCAL%" || goto :unstash_and_fail
)

echo.
echo Pulling latest into "%LOCAL%" (rebase)...
git pull --rebase origin "%LOCAL%"
if errorlevel 1 (
  echo.
  echo ERROR: Pull/rebase failed (likely conflicts).
  echo Fix conflicts, then run:
  echo   git add <fixed files>
  echo   git rebase --continue
  goto :unstash_and_fail
)

echo.
echo Branch "%LOCAL%" is up-to-date with origin.

:done
if defined DID_STASH (
  echo.
  echo Restoring stashed changes: git stash pop
  git stash pop
  if errorlevel 1 (
    echo NOTE: Stash pop reported conflicts. Resolve them, then commit.
  )
)
echo.
echo Finished.
pause
exit /b 0

:unstash_and_fail
if defined DID_STASH (
  echo.
  echo Attempting to restore your changes: git stash pop
  git stash pop
)
echo.
echo Operation failed.
pause
exit /b 1