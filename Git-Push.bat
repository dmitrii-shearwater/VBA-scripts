@echo off
setlocal enabledelayedexpansion

git rev-parse --is-inside-work-tree >nul 2>&1 || (echo Not a Git repo here. & pause & exit /b 1)

for /f "delims=" %%b in ('git rev-parse --abbrev-ref HEAD') do set CURR=%%b
echo Current branch: %CURR%

echo.
echo Choose action:
echo   [E] Use an existing branch
echo   [N] Create a new branch
set /p CHOICE="Choose E or N: "
set CHOICE=%CHOICE:~0,1%
if /I "%CHOICE%"=="N" goto :make_new
if /I "%CHOICE%"=="E" goto :pick_existing

echo Invalid choice.
pause
exit /b 1

:pick_existing
echo.
echo === Local branches ===
git branch --list
echo.
set /p BRANCH="Enter existing branch name: "
git show-ref --verify --quiet refs/heads/%BRANCH%
if errorlevel 1 (
  echo Branch "%BRANCH%" doesn't exist locally.
  echo Tip: choose [N] next time to create it, or enter a correct name.
  pause
  exit /b 1
)
git checkout %BRANCH% || (echo Failed to checkout "%BRANCH%". & pause & exit /b 1)
goto :commit_push

:make_new
echo.
set /p BRANCH="Enter NEW branch name (no spaces): "
if "%BRANCH%"=="" (echo Need a name. & pause & exit /b 1)

echo.
echo Base for new branch "%BRANCH%"?
echo   [1] Current branch: %CURR%
echo   [2] origin/main (if available)
set /p BASECHOICE="Choose 1 or 2: "
set BASE=%CURR%

if "%BASECHOICE%"=="2" (
  git ls-remote --exit-code --heads origin main >nul 2>&1
  if errorlevel 1 (
    echo origin/main not found. Using current branch "%CURR%" as base.
  ) else (
    echo Using origin/main as base...
    git fetch origin >nul 2>&1
    set BASE=origin/main
  )
)

git checkout -b %BRANCH% %BASE%
if errorlevel 1 (
  echo Failed to create/checkout "%BRANCH%" from "%BASE%".
  pause
  exit /b 1
)
echo Created and switched to "%BRANCH%".
goto :commit_push

:commit_push
echo.
set /p MSG="Enter commit message: "

git add -A
git diff --cached --quiet
if %ERRORLEVEL%==0 (
  echo No staged changes detected. Skipping commit.
) else (
  git commit -m "%MSG%" || (echo Commit failed. & pause & exit /b 1)
)

set UPSTREAM=
for /f "delims=" %%u in ('git rev-parse --abbrev-ref --symbolic-full-name @{u} 2^>NUL') do set UPSTREAM=%%u

echo.
if "%UPSTREAM%"=="" (
  echo No upstream set. Pushing with -u to origin/%BRANCH% ...
  git push -u origin %BRANCH%
) else (
  echo Pushing to origin/%BRANCH% ...
  git push origin %BRANCH%
)

if errorlevel 1 (
  echo.
  echo Push failed. Trying: git pull --rebase origin %BRANCH% ...
  git pull --rebase origin %BRANCH% || (
    echo Rebase failed (likely conflicts). Fix conflicts:
    echo   - edit files, then:  git add <fixed files>  &  git rebase --continue
    echo When done, run this BAT again.
    pause
    exit /b 1
  )
  echo Rebase OK. Re-trying push...
  git push origin %BRANCH% || (
    echo.
    echo Still failed. Common causes:
    echo  - Branch protection on "%BRANCH%" (open a PR from a feature branch)
    echo  - Large file >100MB (requires Git LFS or history cleanup)
    echo  - Auth/permission issue (check your login/rights)
    pause
    exit /b 1
  )
)

echo.
echo Done! "%BRANCH%" is up to date on origin.
pause