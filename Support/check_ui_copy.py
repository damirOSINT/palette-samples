"""Prevent internal preview notes from appearing in screenshots."""
from pathlib import Path
import re

root = Path(__file__).resolve().parents[1]
blocked = re.compile(
    r'\b(?:демо|прототип|превью|предпросмотр)\b|'
    r'появятся после подключения|системный значок приложения|запись видео здесь недоступна',
    re.I,
)
files = [*root.glob("Views/*.swift"), *root.glob("Model/*.swift"),
         root/"Host/project.yml"]
hits = []
for path in files:
    for number, line in enumerate(path.read_text().splitlines(), 1):
        if not line.lstrip().startswith("//") and blocked.search(line):
            hits.append(f"{path.relative_to(root)}:{number}")
if hits:
    raise SystemExit("Internal notes in UI: " + ", ".join(hits))
print(f"UI copy checked in {len(files)} files")
