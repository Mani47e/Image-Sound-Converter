import numpy as np
from PIL import Image
import soundfile as sf
import io

def image_to_audio(image_file):
    img = Image.open(image_file).convert("L")

    height = 512
    width = 256
    img = img.resize((width, height))

    gray = np.array(img, dtype=np.float64) / 255.0
    gray = np.flipud(gray)

    # Hann window for smooth transitions between frames
    window = np.hanning(2 * height)

    hop_size = height // 2  # 50% overlap for smooth blending
    output_length = (width - 1) * hop_size + 2 * height
    audio = np.zeros(output_length)

    for i in range(width):
        phase = np.random.rand(height) * 2 * np.pi

        F_full = np.zeros(2 * height, dtype=complex)
        F_full[0] = gray[0, i]
        F_full[1:height] = gray[1:, i] * np.exp(1j * phase[1:])
        F_full[height] = gray[-1, i]
        F_full[height+1:] = np.conj(F_full[1:height][::-1])

        frame = np.fft.ifft(F_full).real

        # Apply hann window to the frame
        frame = frame * window

        # Overlap and add
        start = i * hop_size
        audio[start:start + 2 * height] += frame

    # Trim and normalize
    audio = audio[:width * hop_size]
    max_val = np.max(np.abs(audio))
    if max_val > 0:
        audio = audio / max_val

    buffer = io.BytesIO()
    sf.write(buffer, audio, 44100, format="WAV")
    buffer.seek(0)
    return buffer