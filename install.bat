@echo off
title VoxCPM GPU Install - RTX 3060
echo ======================================
echo       VoxCPM GPU INSTALL (CUDA)
echo ======================================
echo.

:: Luon chay trong thu muc file bat
cd /d %~dp0

:: Tao venv neu chua co
if not exist venv (
    echo [1] Creating virtual environment...
    python -m venv venv
)

echo [2] Activating venv...
call venv\Scripts\activate

echo [3] Upgrading pip...
python -m pip install --upgrade pip

echo [4] Installing PyTorch CUDA 12.1...
pip uninstall torch torchvision torchaudio -y
pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu121

echo [5] Installing required libraries...
pip install fastapi uvicorn voxcpm soundfile huggingface_hub hf_xet

echo [6] Creating app.py...

(
echo from fastapi import FastAPI
echo from pydantic import BaseModel
echo from fastapi.responses import StreamingResponse
echo from voxcpm import VoxCPM
echo import soundfile as sf
echo import io
echo import torch
echo.
echo app = FastAPI()
echo.
echo print("Loading VoxCPM model on GPU...")
echo model = VoxCPM.from_pretrained("JayLL13/VoxCPM-1.5-VN")
echo print("Model loaded!")
echo.
echo class TTSRequest(BaseModel):
echo     text: str
echo.
echo @app.post("/tts")
echo def text_to_speech(req: TTSRequest):
echo     audio = model.tts(req.text)
echo     buffer = io.BytesIO()
echo     sf.write(buffer, audio, 24000, format="WAV")
echo     buffer.seek(0)
echo     return StreamingResponse(buffer, media_type="audio/wav")
) > app.py

echo.
echo ======================================
echo        STARTING SERVER...
echo ======================================
echo.

python -m uvicorn app:app --host 0.0.0.0 --port 8000
pause
