@echo off
cd /d "%~dp0"
call ".venv\Scripts\activate.bat"
set GAZEFORMER_NO_DOWNLOAD=1
python -m pytest -q tests
pause
