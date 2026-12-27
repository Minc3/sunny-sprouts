#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

REPO_NAME="${1:-sunny-sprouts}"
TAG="${2:-v1.0.0}"

if [ ! -d .git ]; then
  git init -b main
fi

git add -A
if ! git diff --cached --quiet; then
  git commit -m "Release ${TAG}: Sunny Sprouts native children's learning game"
fi

if ! git remote get-url origin >/dev/null 2>&1; then
  gh repo create "${REPO_NAME}" --public --source=. --remote=origin --push
else
  git push -u origin main
fi

gh release create "${TAG}" \
  builds/android/SunnySprouts.apk \
  builds/windows/SunnySprouts.exe \
  builds/linux/sunny_sprouts.x86_64 \
  --title "Sunny Sprouts ${TAG}" \
  --notes-file - << 'NOTES'
## Sunny Sprouts — Native Children's Learning Game

A warm, storybook-illustrated children's learning game with **10 interactive mini-games**, **24 animated animals**, **per-game Easy / Medium / Hard difficulty**, and a **human-like neural voice narrator** (Kokoro-82M `af_heart`, 238 offline spoken lines with real-time lip-sync on Pip the Little Fox).

### Downloads
- **Android (ARM64 APK):** `SunnySprouts.apk`
- **Windows (x86_64):** `SunnySprouts.exe`
- **Linux (x86_64):** `sunny_sprouts.x86_64`

### 10 Mini-Games Included
1. **Animal Meadow** — 24 animated animals with spoken prompts, sound clues, and full uninterrupted fun facts
2. **Rainbow Paint** — 8 vivid colors with multiple varied objects/animals/shapes per color
3. **Counting Garden** — Interactive tap-to-count 1–10 with rising marimba notes
4. **Number Pop** — Hear a spoken number (1–20) and pick from 3–4 big bouncy number cards
5. **ABC Bubbles** — Floating A–Z phonics soap bubbles (with or without word hints)
6. **Shape Workshop** — Smiling shapes snapping into a wooden puzzle cutout (randomized colors on Medium/Hard)
7. **Shape Tracer** — Trace dotted outlines of 8 simple shapes with colorful crayons and glowing checkpoints
8. **Sound Detective** — Animal sound clues from a wiggling mystery bush across 24 animals
9. **Peek-a-Boo Pairs** — Card-flip memory matching (3, 4, or 6 pairs)
10. **Pattern Train** — ABAB, AABB, ABC, and AAB patterns on a forward-driving wooden train

Plus a **24-Sticker Dancing Album** and hold-to-open **Parent Corner** (global + per-game Easy/Medium/Hard difficulty, captions, music, and SFX toggles).
NOTES
