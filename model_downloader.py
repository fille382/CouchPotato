"""
CouchPotato Model Downloader
Downloads the Whisper large-v3 model on first run.
Prints progress to stdout for the AHK launcher to read.

Output format: PROGRESS:<percent>:<downloaded_mb>:<total_mb>
Final output:  DONE
On error:      ERROR:<message>
"""

import sys
import os


def main():
    model_id = "Systran/faster-whisper-large-v3"

    # Check if model already exists
    cache_dir = os.path.join(os.path.expanduser("~"), ".cache", "huggingface",
                             "hub", "models--Systran--faster-whisper-large-v3")
    if os.path.isdir(cache_dir):
        snapshots = os.path.join(cache_dir, "snapshots")
        if os.path.isdir(snapshots) and os.listdir(snapshots):
            print("DONE", flush=True)
            return

    try:
        from huggingface_hub import snapshot_download
        from huggingface_hub.utils import tqdm as hf_tqdm
        import tqdm as tqdm_module

        # Patch tqdm to capture progress
        original_tqdm = tqdm_module.tqdm

        class ProgressTqdm(original_tqdm):
            def update(self, n=1):
                super().update(n)
                if self.total and self.total > 0:
                    pct = int(self.n / self.total * 100)
                    downloaded_mb = self.n / (1024 * 1024)
                    total_mb = self.total / (1024 * 1024)
                    print(f"PROGRESS:{pct}:{downloaded_mb:.0f}:{total_mb:.0f}", flush=True)

        tqdm_module.tqdm = ProgressTqdm

        print("PROGRESS:0:0:0", flush=True)
        snapshot_download(model_id, allow_patterns=["*.bin", "*.json", "*.txt", "*.model"])
        print("DONE", flush=True)

    except ImportError:
        print("ERROR:huggingface_hub not installed", flush=True)
        sys.exit(1)
    except Exception as e:
        print(f"ERROR:{e}", flush=True)
        sys.exit(1)


if __name__ == "__main__":
    main()
