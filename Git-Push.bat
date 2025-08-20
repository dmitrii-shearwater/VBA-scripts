@echo off
setlocal enabledelayedexpansion

echo.
echo Available branches:
git branch --list

echo.
set /p BRANCH=Enter branch name to use: 

git checkout %BRANCH%
if errorlevel 1 (
  echo Failed to checkout branch "%BRANCH%".
  pause
  exit /b 1
)

set /p MSG=Enter commit message: 

git add -A
git diff --cached --quiet
if %ERRORLEVEL%==0 (
  echo No staged changes detected. Skipping commit.
) else (
  git commit -m "%MSG%"
  if errorlevel 1 (
    echo Commit failed. Resolve error and try again.
    pause
    exit /b 1
  )
)

echo.
echo Pushing branch "%BRANCH%" to origin ...
git push origin %BRANCH%
if errorlevel 1 (
  echo.
  echo Push failed, trying pull --rebase and re-push...
  git pull --rebase origin %BRANCH%
  if errorlevel 1 (
    echo Rebase failed (likely conflicts). Fix them and run again.
    pause
    exit /b 1
  )
  git push origin %BRANCH%
  if errorlevel 1 (
    echo Push still failed. Possible reasons:
    echo - Branch protection on %BRANCH%
    echo - Large file issue
    echo - Authentication/permission issue
    pause
    exit /b 1
  )
)

echo.
echo Done! Branch "%BRANCH%" is up to date on origin.
pause