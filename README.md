# Sunny Sprouts — Native Children's Learning Game

A warm, storybook-illustrated children's learning game built natively with **Godot 4.7** for **Linux, Windows, and Android**, featuring a **genuinely human-like neural voice narrator** powered by **Kokoro-82M** (pre-rendered offline audio clips with real-time lip-sync on **Pip the Little Fox**).

## 8 Interactive Learning Mini-Games

1. **Animal Meadow** — Find & tap 12 adorable animated animals (Lion, Elephant, Duck, Frog, Cow, Cat, Dog, Pig, Owl, Monkey, Whale, Penguin) with spoken fun facts.
2. **Rainbow Paint** — Match 8 vivid colors to friendly illustrated objects.
3. **Counting Garden** — Interactive tap-to-count from 1 to 10 with musical marimba notes and Pip counting aloud on every tap, followed by number recognition.
4. **ABC Bubbles** — Pop floating iridescent soap bubbles to match spoken A–Z phonics clues.
5. **Shape Workshop** — Snap smiling geometric shapes into a wooden puzzle board.
6. **Sound Detective** — Listen to playful animal sound clues coming from a wiggling mystery bush and guess who's hiding.
7. **Peek-a-Boo Pairs** — Chunky animated card-flip memory game where Pip names every animal revealed.
8. **Pattern Train** — Complete ABAB and AABB patterns in the mystery caboose to send the wooden train chugging away!

## Kid-First Features

- **Human-Like Neural Voice (`af_heart`)**: 149 warm, studio-quality neural speech clips built right into the game (zero robotic OS speech synthesis, works 100% offline!).
- **Real-Time Lip-Sync Mascot**: Pip the Little Fox blinks, wags his tail, jumps with joy, and lip-syncs to the live Voice audio bus.
- **Collectible Sticker Book**: Earn Golden Stars across games to unlock 16 interactive stickers that bounce, sparkle, and talk when tapped.
- **Parent Corner (Hold-to-Open)**: Switch between **Little Explorer (Ages 2–4)** and **Super Learner (Ages 5–7)**, toggle captions/music/SFX, and view per-skill progress.

## Running & Exporting

- **Play directly with Godot 4.7+**:
  ```bash
  godot --path .
  ```
- **Run exported native Linux binary**:
  ```bash
  ./builds/linux/sunny_sprouts.x86_64
  ```
- **Run exported native Windows binary**:
  Launch `builds/windows/SunnySprouts.exe` on Windows x64.
- **Export Android APK** (requires Android SDK + debug keystore configured in Godot Editor Settings):
  ```bash
  godot --headless --export-debug "Android" builds/android/SunnySprouts.apk
  ```
- **Regenerate or add human neural voice lines**:
  ```bash
  npm install kokoro-js
  node tools/generate_voices.mjs
  ```
