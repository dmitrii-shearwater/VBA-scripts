@echo off
setlocal enabledelayedexpansion

set "LOG=%TEMP%\git_pull_debug.log"
echo === %DATE% %TIME% === > "%LOG%"

call :log "Starting in: %cd%"
if not "%~1"=="" (
  cd /d "%~1" || (call :log "ERROR: cd failed to %~1" & goto :showlog)
  call :log "Switched to: %cd%"
)

git --version >>"%LOG%" 2>&1 || (call :log "ERROR: git not on PATH" & goto :showlog)
git rev-parse --is-inside-work-tree >>"%LOG%" 2>&1 || (call :log "ERROR: not a git repo" & goto :showlog)

git fetch --all --prune >>"%LOG%" 2>&1 || (call :log "ERROR: fetch failed" & goto :showlog)

echo Remote branches (origin/*):
git for-each-ref --format="%%(refname:short)" refs/remotes/origin | findstr /v /c:"origin/HEAD"
git for-each-ref --format="%%(refname:short)" refs/remotes/origin | findstr /v /c:"origin/HEAD" >>"%LOG%" 2>&1

set /p REMOTE_BRANCH=Type remote branch (e.g. origin/main): 
echo REMOTE_BRANCH=%REMOTE_BRANCH%>>"%LOG%"

set "LOCAL_BRANCH=%REMOTE_BRANCH%"
echo %LOCAL_BRANCH% | findstr /b /c:"origin/" >nul && set "LOCAL_BRANCH=%LOCAL_BRANCH:origin/=%"
echo LOCAL_BRANCH=%LOCAL_BRANCH%>>"%LOG%"

git show-ref --verify --quiet "refs/heads/%LOCAL_BRANCH%"
if errorlevel 1 (
  git checkout -b "%LOCAL_BRANCH%" --track "%REMOTE_BRANCH%" >>"%LOG%" 2>&1 || (call :log "ERROR: checkout -b failed" & goto :showlog)
) else (
  git checkout "%LOCAL_BRANCH%" >>"%LOG%" 2>&1 || (call :log "ERROR: checkout failed" & goto :showlog)
)

git pull --rebase origin "%LOCAL_BRANCH%" >>"%LOG%" 2>&1 || (call :log "ERROR: pull --rebase failed" & goto :showlog)

cscript //nologo vbac.wsf combine

call :log "SUCCESS"
goto :showlog

:log
echo %~1
echo %~1>>"%LOG%"
goto :eof

:showlog
echo.
echo ===== LOG FILE =====
type "%LOG%"
echo ====================
pause