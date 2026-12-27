# Sunny Sprouts — Native Children's Learning Game

A warm, storybook-illustrated children's learning game built natively with **Godot 4.7** for **Android, Windows, and Linux** (plus Web), featuring a **genuinely human-like neural voice narrator** powered by **Kokoro-82M (`af_heart`)** — 270 offline spoken lines with real-time lip-sync on **Pip the Little Fox**.

## 11 Interactive Learning Mini-Games

Every mini-game has its own **Easy / Medium / Hard** level toggle right on screen (and in **Parent Corner**):

1. **Animal Meadow** — 24 adorable animated animals (Lion, Elephant, Duck, Frog, Cow, Cat, Dog, Pig, Owl, Monkey, Whale, Penguin, Panda, Bunny, Bear, Giraffe, Zebra, Tiger, Sheep, Horse, Bee, Turtle, Koala, Fox) with spoken fun facts that always play in full before the next round starts.
2. **Animal Homes** — Shows an animal and 3 (or 4 on Hard) illustrated environments (Farm, Ocean, Pond, Jungle, Savanna, Snowy Ice, Forest) — tap the home where the animal lives!
3. **Rainbow Paint** — 8 vivid colors paired with multiple varied objects/animals/shapes per color (colored frames on Easy, neutral frames on Medium/Hard).
4. **Counting Garden** — Interactive tap-to-count from 1 to 10 with rising marimba notes and Pip counting aloud on every tap.
5. **Number Pop** — Pip speaks a number aloud (1–10 Easy with counting dots, 1–15 Medium, 1–20 Hard) and kids pick the matching bouncy number card from 3–4 choices.
6. **ABC Bubbles** — Pop floating iridescent A–Z phonics soap bubbles (with word hints on Easy/Medium, pure letters on Hard).
7. **Shape Workshop** — Snap smiling geometric shapes into a wooden puzzle cutout (randomized piece colors on Medium/Hard so kids match by shape!).
8. **Shape Tracer** — Strict, guided crayon shape tracing (Circle, Square, Triangle, Oval, Diamond, Heart, Star, Moon) with sequential clockwise/counter-clockwise checkpoints, on-path corridor tolerance, neatness meter, and anti-spam protection.
9. **Sound Detective** — Listen to playful animal sound clues from a wiggling mystery bush across 24 animals and guess who's hiding.
10. **Peek-a-Boo Pairs** — Card-flip memory pairs (3, 4, or 6 pairs) where Pip names every animal revealed.
11. **Pattern Train** — Complete ABAB, AABB, ABC, and AAB patterns in the mystery caboose and watch the wooden locomotive pull forward down the track!

## Kid-First Features

- **Human-Like Neural Voice (`af_heart`)**: 238 studio-quality offline neural voice clips — zero robotic OS speech synthesis.
- **Real-Time Lip-Sync Mascot**: Pip the Little Fox blinks, wags his tail, jumps with joy, and lip-syncs to the live `Voice` audio bus.
- **Dancing Sticker Book**: Earn Golden Stars to unlock 24 collectible stickers — tap any unlocked animal or shape to make it dance with musical notes and confetti!
- **Parent Corner (Hold-to-Open)**: Customize Easy / Medium / Hard globally or per mini-game, toggle captions/music/SFX, and view per-skill progress.

## Running & Exporting

- **Play directly with Godot 4.7+**: `godot --path .`
- **Export builds**: `bash tools/export_all.sh`
- **Regenerate voice lines**: `node tools/generate_voices.mjs --voice=af_heart --speed=0.96`
