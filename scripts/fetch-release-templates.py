"""Fetch only the Godot-specific desktop and web release templates."""
import os
from pathlib import Path
import shutil
import requests
from remotezip import RemoteZip

URL = "https://downloads.godotengine.org/?version=4.5.1&flavor=stable&slug=export_templates.tpz"
out = Path(os.environ["XDG_DATA_HOME"]) / "godot/export_templates/4.5.1.stable"
out.mkdir(parents=True, exist_ok=True)
response = requests.head(URL, allow_redirects=True, timeout=60)
response.raise_for_status()
with RemoteZip(response.url) as archive:
    for name in ("windows_release_x86_64.exe", "web_nothreads_release.zip"):
        with archive.open("templates/" + name) as source, (out / name).open("wb") as target:
            shutil.copyfileobj(source, target)
        assert (out / name).stat().st_size > 1_000_000
