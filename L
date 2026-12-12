import io
import math
import threading
import turtle
import wave
import numpy as np
import pygame


def build_melody_wav_bytes(sample_rate: int = 22050) -> bytes:
  """Tạo sẵn file WAV giai điệu nhẹ nhàng trong bộ nhớ, không cần file ngoài."""
  # Các nốt nhạc (Hz) theo giai điệu êm ái kiểu hộp nhạc (C4, E4, G4, A4, F4...)
  notes = [
      (261.63, 0.35),  # C4
      (329.63, 0.35),  # E4
      (392.00, 0.35),  # G4
      (440.00, 0.50),  # A4
      (392.00, 0.35),  # G4
      (329.63, 0.45),  # E4
      (293.66, 0.35),  # D4
      (349.23, 0.35),  # F4
      (440.00, 0.35),  # A4
      (523.25, 0.55),  # C5
      (493.88, 0.35),  # B4
      (392.00, 0.55),  # G4
  ]

  # Lặp lại giai điệu 4 lần cho mượt
  full_pattern = notes * 4
  chunks = []

  for freq, duration in full_pattern:
    n_samples = int(sample_rate * duration)
    t = np.linspace(0, duration, n_samples, endpoint=False)

    # Sóng sine chính + hài âm nhẹ để nghe ấm áp như đàn/hộp nhạc
    wave_data = 0.75 * np.sin(2 * np.pi * freq * t) + 0.25 * np.sin(
        2 * np.pi * (freq * 2) * t
    )

    # Envelope giảm dần mượt để không bị tiếng "tạch" giữa các nốt
    env = np.linspace(1.0, 0.08, n_samples) ** 1.5
    pcm = (wave_data * env * 0.28 * 32767).astype(np.int16)
    chunks.append(pcm)

  audio_int16 = np.concatenate(chunks)

  buf = io.BytesIO()
  with wave.open(buf, "wb") as wf:
    wf.setnchannels(1)
    wf.setsampwidth(2)  # 16-bit
    wf.setframerate(sample_rate)
    wf.writeframes(audio_int16.tobytes())

  buf.seek(0)
  return buf.read()


def start_background_music():
  """Phát nhạc nền lặp lại ở luồng riêng."""

  def _worker():
    try:
      pygame.mixer.init(frequency=22050, size=-16, channels=1, buffer=512)
      wav_bytes = build_melody_wav_bytes()
      sound_obj = io.BytesIO(wav_bytes)
      pygame.mixer.music.load(sound_obj, "wav")
      pygame.mixer.music.play(-1)
    except Exception as exc:
      print("Không phát được âm thanh:", exc)

  threading.Thread(target=_worker, daemon=True).start()


def heart_x(rad: float) -> float:
  return 16 * (math.sin(rad) ** 3)


def heart_y(rad: float) -> float:
  return (
      13 * math.cos(rad)
      - 5 * math.cos(2 * rad)
      - 2 * math.cos(3 * rad)
      - math.cos(4 * rad)
  )


def draw_heart_frame(pen: turtle.Turtle, scale: float, text: str):
  pen.clear()
  pen.penup()
  pen.goto(heart_x(0) * scale, heart_y(0) * scale)
  pen.pendown()

  pen.color("#ff1e56")
  pen.fillcolor("#ff1e56")
  pen.begin_fill()

  steps = 180
  for i in range(steps + 1):
    rad = 2 * math.pi * i / steps
    pen.goto(heart_x(rad) * scale, heart_y(rad) * scale)

  pen.end_fill()

  # Viền sáng nhẹ quanh trái tim
  pen.penup()
  pen.goto(heart_x(0) * scale, heart_y(0) * scale)
  pen.pendown()
  pen.color("#ff8fa3")
  pen.pensize(2)
  for i in range(steps + 1):
    rad = 2 * math.pi * i / steps
    pen.goto(heart_x(rad) * scale, heart_y(rad) * scale)
  pen.pensize(1)

  # Chữ ở giữa trái tim
  pen.penup()
  pen.goto(0, -18 * (scale / 15.0))
  pen.color("#ffffff")
  font_size = max(14, int(22 * (scale / 15.0)))
  pen.write(text, align="center", font=("Arial", font_size, "bold"))


def main():
  start_background_music()

  screen = turtle.Screen()
  screen.setup(width=760, height=760)
  screen.bgcolor("#0d0b14")
  screen.title("Heart & Music Python")
  screen.tracer(0)

  pen = turtle.Turtle()
  pen.hideturtle()
  pen.speed(0)

  base_scale = 15.5
  phase = 0.0
  message = "I Love You"

  while True:
    try:
      # Hiệu ứng nhịp đập nhẹ nhàng
      pulse = 1.0 + 0.045 * math.sin(phase)
      draw_heart_frame(pen, base_scale * pulse, message)
      screen.update()
      phase += 0.14
      screen.ontimer(lambda: None, 30)
      turtle.time.sleep(0.03)
    except turtle.Terminator:
      break

  try:
    pygame.mixer.music.stop()
    pygame.mixer.quit()
  except Exception:
    pass


if __name__ == "__main__":
  main()
