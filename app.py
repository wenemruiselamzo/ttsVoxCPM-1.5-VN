from fastapi import FastAPI
from pydantic import BaseModel
from fastapi.responses import StreamingResponse
from voxcpm import VoxCPM
import soundfile as sf
import io
import os
import uuid

app = FastAPI()

print("Loading VoxCPM model...")
model = VoxCPM.from_pretrained("JayLL13/VoxCPM-1.5-VN")
print("Model loaded!")

# tạo folder output nếu chưa tồn tại
os.makedirs("output", exist_ok=True)

class TTSRequest(BaseModel):
    text: str
    prompt_text: str | None = None

@app.post("/tts")
def text_to_speech(req: TTSRequest):

    wav = model.generate(
        text=req.text,
        prompt_wav_path="audio.wav",
        prompt_text="Yêu cầu giúp đỡ này vốn là một ván cược, nhưng anh nguyện ý tin tưởng vào cô",
        cfg_value=2.0,
        inference_timesteps=10,
        normalize=False,
        denoise=False,
        retry_badcase=True,
        retry_badcase_max_times=3,
        retry_badcase_ratio_threshold=6.0,
    )

    # tạo GUID filename
    file_id = str(uuid.uuid4())
    file_path = os.path.join("output", f"{file_id}.wav")

    # lưu file ra ổ cứng
    sf.write(file_path, wav, model.tts_model.sample_rate)

    # ghi ra buffer để trả về response
    buffer = io.BytesIO()
    sf.write(buffer, wav, model.tts_model.sample_rate, format="WAV")
    buffer.seek(0)

    return StreamingResponse(
        buffer,
        media_type="audio/wav",
        headers={
            "X-File-Name": f"{file_id}.wav"
        }
    )
