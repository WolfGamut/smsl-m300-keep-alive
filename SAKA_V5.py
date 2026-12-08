"""Keep the default output active with five-second blocks of digital silence."""

import logging
import time

try:
    import sounddevice as sd
except ModuleNotFoundError as exc:
    raise SystemExit(
        f"Missing audio dependency ({exc.name}). Run Start.cmd or install requirements.txt."
    ) from exc


SAMPLE_RATE = 44100
BLOCK_FRAMES = 5 * SAMPLE_RATE
RETRY_SECONDS = 3


def main():
    logging.basicConfig(level=logging.WARNING, format="%(asctime)s - %(levelname)s - %(message)s")
    silence = bytes(BLOCK_FRAMES * 4)  # Mono float32 PCM, four zero bytes per frame.
    print("Starting SAKA...", flush=True)
    try:
        while True:
            try:
                with sd.RawOutputStream(
                    samplerate=SAMPLE_RATE, blocksize=BLOCK_FRAMES, channels=1, dtype="float32"
                ) as stream:
                    print("SAKA Started", flush=True)
                    while True:
                        stream.write(silence)
            except sd.PortAudioError as exc:
                logging.warning("Audio stream unavailable, retrying in %s seconds: %s", RETRY_SECONDS, exc)
                time.sleep(RETRY_SECONDS)
    except KeyboardInterrupt:
        print("Silence silenced...")


if __name__ == "__main__":
    main()
