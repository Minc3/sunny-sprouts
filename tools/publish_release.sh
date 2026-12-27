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

A warm, storybook-illustrated children's learning game with **8 interactive mini-games** and a **human-like neural voice narrator** (Kokoro-82M `af_heart`, 149 offline spoken lines with real-time lip-sync on Pip the Little Fox).

### Downloads
- **Android (ARM64 APK):** `SunnySprouts.apk`
- **Windows (x86_64):** `SunnySprouts.exe`
- **Linux (x86_64):** `sunny_sprouts.x86_64`

### Mini-Games Included
1. **Animal Meadow** — 12 animated animals with spoken prompts and fun facts
2. **Rainbow Paint** — 8 vivid colors with illustrated everyday objects
3. **Counting Garden** — Interactive tap-to-count 1–10 with marimba notes
4. **ABC Bubbles** — Floating A–Z phonics soap bubbles
5. **Shape Workshop** — Smiling shapes snapping into a wooden puzzle cutout
6. **Sound Detective** — Animal sound clues from a wiggling mystery bush
7. **Peek-a-Boo Pairs** — Card-flip animal memory matching
8. **Pattern Train** — ABAB & AABB sequence completion with an animated train

Plus a **16-Sticker Collectible Album** and hold-to-open **Parent Corner** (Ages 2–4 / 5–7 modes, captions, music, and SFX toggles).
NOTES
