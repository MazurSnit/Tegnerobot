@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo ============================================
echo   Pusher PLC_Tegnerobot til GitHub
echo ============================================
echo.

where git >nul 2>nul
if errorlevel 1 (
  echo Git er ikke installeret. Hent det fra https://git-scm.com/download/win
  echo og kør denne fil igen bagefter.
  pause
  exit /b 1
)

if not exist ".git" git init
git branch -M main

for /f "delims=" %%i in ('git config user.name') do set GITNAME=%%i
if "%GITNAME%"=="" git config user.name "Christian"
for /f "delims=" %%i in ('git config user.email') do set GITMAIL=%%i
if "%GITMAIL%"=="" git config user.email "christianmazur@outlook.dk"

git remote remove origin >nul 2>nul
git remote add origin https://github.com/MazurSnit/Tegnerobot.git

git add .
git commit -m "Første version af PLC tegnerobot (Automation Studio)"

echo.
echo Henter det der evt. allerede ligger på GitHub...
git fetch origin
git rev-parse --verify origin/main >nul 2>nul
if not errorlevel 1 (
  git pull origin main --allow-unrelated-histories --no-edit
)

echo.
echo Pusher...
git push -u origin main
if errorlevel 1 (
  echo.
  echo Noget gik galt - tag et billede af teksten ovenfor og send det til Claude.
) else (
  echo.
  echo FÆRDIG! Projektet ligger nu på https://github.com/MazurSnit/Tegnerobot
)
echo.
pause
