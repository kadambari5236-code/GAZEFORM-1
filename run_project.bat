@echo off
REM ==========================================================================
REM  GazeFormer-MOE - one-click setup and launch for Windows 10/11
REM  Requires: Python 3.10 (python.org, "Add to PATH" ticked). Node.js 18+ is
REM  only needed if frontend\dist is missing (it is pre-built in the ZIP).
REM ==========================================================================
setlocal
cd /d "%~dp0"
title GazeFormer-MOE

set "PY=python"
py -3.10 --version >nul 2>nul && set "PY=py -3.10"
%PY% --version >nul 2>nul || (echo [ERROR] Python 3.10 not found. Install it from https://www.python.org/downloads/ & pause & exit /b 1)

if not exist ".venv\Scripts\python.exe" (
  echo [1/5] Creating virtual environment .venv ...
  %PY% -m venv .venv || (echo [ERROR] venv creation failed & pause & exit /b 1)
)
call ".venv\Scripts\activate.bat"

if not exist ".venv\.deps_ok" (
  echo [2/5] Installing Python packages - first run only, takes a few minutes ...
  python -m pip install --upgrade pip
  pip install -r requirements.txt || (echo [ERROR] pip install failed - check your internet connection & pause & exit /b 1)
  echo ok> ".venv\.deps_ok"
) else (
  echo [2/5] Python packages already installed
)

echo [3/5] Checking MediaPipe face landmark model ...
python scripts\download_models.py

echo [4/5] Preparing database ...
python scripts\init_db.py

if not exist "frontend\dist\index.html" (
  echo [5/5] Building the website - needs Node.js ...
  where npm >nul 2>nul || (echo [ERROR] frontend\dist missing and Node.js not installed. Install Node 18+ from https://nodejs.org & pause & exit /b 1)
  pushd frontend
  call npm install && call npm run build
  popd
) else (
  echo [5/5] Website already built
)

if not exist "checkpoints\gazeformer_lite.npz" (
  echo [WARN] Trained checkpoint missing. Train it with:  python -m training.train_lite
)

echo.
echo  ==========================================================
echo   GazeFormer-MOE is starting at  http://localhost:8000
echo   API documentation:             http://localhost:8000/docs
echo   Press Ctrl+C in this window to stop the server.
echo  ==========================================================
start "" "http://localhost:8000"
python -m uvicorn backend.main:app --host 127.0.0.1 --port 8000
pause
