@echo off
setlocal enabledelayedexpansion

REM === 2) Detect current branch name ===
for /f "delims=" %%b in ('git rev-parse --abbrev-ref HEAD') do set BRANCH=%%b

if "%BRANCH%"=="" (
  echo Not a Git repository here. Check folder path in this BAT.
  pause
  exit /b 1
)

echo Current branch: %BRANCH%

REM === 3) Ask for commit message ===
set /p MSG=Enter commit message: 

REM === 4) Stage and commit (skip empty commit) ===
git add -A
git diff --cached --quiet
if %ERRORLEVEL%==0 (
  echo No staged changes detected. Skipping commit.
) else (
  git commit -m "%MSG%"
  if errorlevel 1 (
    echo Commit failed. Resolve the error and try again.
    pause
    exit /b 1
  )
)

REM === 5) First push attempt (with upstream if needed) ===
echo Pushing to origin/%BRANCH% ...
git push origin %BRANCH%
if errorlevel 1 (
  echo.
  echo First push failed. Trying to detect common causes...

  REM ---- Case A: No upstream set -> set it ----
  for /f "delims=" %%u in ('git rev-parse --abbrev-ref --symbolic-full-name @{u} 2^>NUL') do set UPSTREAM=%%u
  if "!UPSTREAM!"=="" (
    echo No upstream set. Setting upstream and pushing...
    git push -u origin %BRANCH%
    if not errorlevel 1 goto :success
  )

  REM ---- Case B: Remote has new commits -> pull --rebase, then push ----
  echo Trying: git pull --rebase origin %BRANCH% ...
  git pull --rebase origin %BRANCH%
  if errorlevel 1 (
    echo.
    echo Rebase failed (likely conflicts). Open your editor, fix conflicts,
    echo then run:  git add <fixed files>  &  git rebase --continue
    echo After finishing the rebase, run this BAT again to push.
    pause
    exit /b 1
  )

  echo Rebase succeeded. Pushing again...
  git push origin %BRANCH%
  if errorlevel 1 (
    echo.
    echo Still failed to push.
    echo Common reasons:
    echo  - Branch protection on "main": push to a new branch and open a PR:
    echo       git checkout -b my-work
    echo       git push -u origin my-work
    echo  - Pushing a file > 100MB (GitHub blocks): use Git LFS or remove/trim history.
    echo  - Auth/permission issue: check you are logged in and have push rights.
    pause
    exit /b 1
  )
)

:success
echo.
echo Done! Your branch "%BRANCH%" is up to date on origin.
pause