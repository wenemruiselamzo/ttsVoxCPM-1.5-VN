@echo off
title VoxCPM GPU Install - RTX 3060


:: Luon chay trong thu muc file bat
cd /d %~dp0

echo [1] Activating venv...
call venv\Scripts\activate


python -m uvicorn app:app --host 0.0.0.0 --port 8000
pause
