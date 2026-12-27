#!/usr/bin/env node
/**
 * Generates the warm, human-like neural voice pack for Sunny Sprouts
 * using Kokoro-82M (af_heart voice) — 100% local open-weights neural TTS.
 *
 * Output: assets/audio/voice/<id>.wav (24 kHz 16-bit mono PCM, trimmed silence)
 *         assets/audio/voice/manifest.json (caption text for every clip)
 */

import { mkdirSync, writeFileSync, existsSync } from "node:fs";
import { resolve, dirname } from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = dirname(fileURLToPath(import.meta.url));
const PROJECT_ROOT = resolve(__dirname, "..");
const OUT_DIR = resolve(PROJECT_ROOT, "assets/audio/voice");
mkdirSync(OUT_DIR, { recursive: true });

// Dynamically import kokoro-js from either local node_modules or scratch cache
const SCRATCH_NODE_MODULES = process.env.KOKORO_MODULE_PATH || "kokoro-js";
const { KokoroTTS } = await import(SCRATCH_NODE_MODULES);

export const VOICE_LINES = {
  // Greetings & Hub
  welcome_1: "Hi there, little explorer! Welcome to Sunny Sprouts! Pick a game to play!",
  welcome_2: "Yay, you're back! Let's play and learn together!",
  hub_prompt: "Which adventure should we play next?",
  pip_giggle_1: "Hehe! That tickles! Ready to play?",
  pip_giggle_2: "You're my favorite buddy! Let's have fun!",
  pip_giggle_3: "Boop! Hi friend!",
  sticker_intro: "Look at your awesome sticker book! Tap any sticker to make it dance!",
  sticker_new: "Woohoo! You unlocked a brand new sticker!",

  // Game Introductions
  intro_animals: "Welcome to the Animal Meadow! Listen closely and tap the animal I ask for!",
  intro_colors: "Let's paint the rainbow! Tap the picture that matches the color!",
  intro_counting: "Time to count in the garden! Tap each one to count with me, then pick the number!",
  intro_letters: "Pop the floating letter bubbles! Listen for the letter and pop it!",
  intro_shapes: "Welcome to the Shape Workshop! Find the matching shape to finish the puzzle!",
  intro_sounds: "Ooh, someone is hiding! Listen to the animal sound and tap who made it!",
  intro_memory: "Let's play Peek-a-Boo Pairs! Flip two cards to find matching animal friends!",
  intro_patterns: "All aboard the Pattern Train! Look closely and pick what comes next!",

  // Praise & Celebrations
  praise_1: "Yay! You got it right!",
  praise_2: "Woohoo! Amazing job, superstar!",
  praise_3: "Hooray! You're so clever!",
  praise_4: "Awesome! High five!",
  praise_5: "Wonderful! I'm so proud of you!",
  praise_6: "Brilliant! Keep going!",
  round_complete_1: "Woohoo! You finished the game and earned a shiny golden star!",
  round_complete_2: "Hooray! You did it! You are a learning champion!",

  // Gentle Try-Again Nudges
  oops_1: "Oopsie! Good try! Let's look one more time.",
  oops_2: "Almost! You can do it, try another one!",
  oops_3: "Nice try, buddy! Let's try again!",

  // 12 Animals: find, sound clue, name, fun fact
  animal_find_lion: "Can you tap the happy lion?",
  animal_sound_lion: "Roar, roar! Who goes roar in the jungle?",
  animal_name_lion: "Lion!",
  animal_fact_lion: "Yes, the lion! Lions have a big fluffy mane and say roar!",

  animal_find_elephant: "Can you tap the gentle elephant?",
  animal_sound_elephant: "Pawoo! Who trumpets with a long trunk?",
  animal_name_elephant: "Elephant!",
  animal_fact_elephant: "Yay, the elephant! Elephants spray water with their long trunks!",

  animal_find_duck: "Can you tap the little yellow duck?",
  animal_sound_duck: "Quack, quack, quack! Who splashes in the pond?",
  animal_name_duck: "Duck!",
  animal_fact_duck: "Yes, the duck! Ducks love to swim and say quack, quack!",

  animal_find_frog: "Can you tap the bouncy green frog?",
  animal_sound_frog: "Ribbit, ribbit! Who hops on lily pads?",
  animal_name_frog: "Frog!",
  animal_fact_frog: "Hooray, the frog! Frogs can jump super high and say ribbit!",

  animal_find_cow: "Can you tap the friendly cow?",
  animal_sound_cow: "Mooo! Who lives on the farm and says moo?",
  animal_name_cow: "Cow!",
  animal_fact_cow: "Yes, the cow! Cows munch yummy green grass and say moo!",

  animal_find_cat: "Can you tap the cozy little cat?",
  animal_sound_cat: "Meow, meow! Who purrs when they are happy?",
  animal_name_cat: "Cat!",
  animal_fact_cat: "Yay, the cat! Cats love warm naps and say meow!",

  animal_find_dog: "Can you tap the playful puppy dog?",
  animal_sound_dog: "Woof, woof! Who wags their tail and says woof?",
  animal_name_dog: "Dog!",
  animal_fact_dog: "Yes, the puppy dog! Dogs love to play fetch and say woof!",

  animal_find_pig: "Can you tap the pink piggy?",
  animal_sound_pig: "Oink, oink! Who has a curly tail and says oink?",
  animal_name_pig: "Pig!",
  animal_fact_pig: "Hooray, the piggy! Pigs love splashing in mud and say oink!",

  animal_find_owl: "Can you tap the wise little owl?",
  animal_sound_owl: "Hoo, hoo! Who blinks big eyes at night and says hoo?",
  animal_name_owl: "Owl!",
  animal_fact_owl: "Yes, the owl! Owls can see in the dark and say hoo, hoo!",

  animal_find_monkey: "Can you tap the silly monkey?",
  animal_sound_monkey: "Ooh, ooh, ah, ah! Who swings in the trees and loves bananas?",
  animal_name_monkey: "Monkey!",
  animal_fact_monkey: "Yay, the monkey! Monkeys love swinging from branch to branch!",

  animal_find_whale: "Can you tap the big blue whale?",
  animal_sound_whale: "Splash! Who swims deep in the ocean and spouts water?",
  animal_name_whale: "Whale!",
  animal_fact_whale: "Awesome, the whale! Whales are the biggest friends in the ocean!",

  animal_find_penguin: "Can you tap the waddling penguin?",
  animal_sound_penguin: "Waddle, waddle! Who slides on the icy snow?",
  animal_name_penguin: "Penguin!",
  animal_fact_penguin: "Yes, the penguin! Penguins wear tuxedos and love to slide on ice!",

  // 8 Colors
  color_find_red: "Can you tap something bright red?",
  color_yes_red: "Yay! That is bright red!",
  color_find_orange: "Can you tap something juicy orange?",
  color_yes_orange: "Woohoo! That is bright orange!",
  color_find_yellow: "Can you tap something sunny yellow?",
  color_yes_yellow: "Hooray! That is sunny yellow!",
  color_find_green: "Can you tap something leafy green?",
  color_yes_green: "Awesome! That is leafy green!",
  color_find_blue: "Can you tap something sky blue?",
  color_yes_blue: "Yes! That is sky blue!",
  color_find_purple: "Can you tap something royal purple?",
  color_yes_purple: "Wonderful! That is purple!",
  color_find_pink: "Can you tap something pretty pink?",
  color_yes_pink: "Yay! That is pretty pink!",
  color_find_brown: "Can you tap something cozy brown?",
  color_yes_brown: "Great job! That is cozy brown!",

  // Counting 1-10
  num_1: "One!",
  num_2: "Two!",
  num_3: "Three!",
  num_4: "Four!",
  num_5: "Five!",
  num_6: "Six!",
  num_7: "Seven!",
  num_8: "Eight!",
  num_9: "Nine!",
  num_10: "Ten!",
  count_prompt: "Tap each one to count them with me!",
  count_how_many: "How many did we count? Tap the matching number!",

  // 26 Letters + Phonics
  letter_a: "Pop the letter A! A is for Apple!",
  letter_b: "Pop the letter B! B is for Bear!",
  letter_c: "Pop the letter C! C is for Cat!",
  letter_d: "Pop the letter D! D is for Duck!",
  letter_e: "Pop the letter E! E is for Elephant!",
  letter_f: "Pop the letter F! F is for Frog!",
  letter_g: "Pop the letter G! G is for Giraffe!",
  letter_h: "Pop the letter H! H is for Hat!",
  letter_i: "Pop the letter I! I is for Ice cream!",
  letter_j: "Pop the letter J! J is for Jellyfish!",
  letter_k: "Pop the letter K! K is for Kite!",
  letter_l: "Pop the letter L! L is for Lion!",
  letter_m: "Pop the letter M! M is for Monkey!",
  letter_n: "Pop the letter N! N is for Nest!",
  letter_o: "Pop the letter O! O is for Owl!",
  letter_p: "Pop the letter P! P is for Penguin!",
  letter_q: "Pop the letter Q! Q is for Queen!",
  letter_r: "Pop the letter R! R is for Rainbow!",
  letter_s: "Pop the letter S! S is for Sun!",
  letter_t: "Pop the letter T! T is for Turtle!",
  letter_u: "Pop the letter U! U is for Umbrella!",
  letter_v: "Pop the letter V! V is for Violin!",
  letter_w: "Pop the letter W! W is for Whale!",
  letter_x: "Pop the letter X! X is for Xylophone!",
  letter_y: "Pop the letter Y! Y is for Yo-yo!",
  letter_z: "Pop the letter Z! Z is for Zebra!",

  // 8 Shapes
  shape_find_circle: "Can you find the round circle?",
  shape_yes_circle: "Awesome! That is a round circle!",
  shape_find_square: "Can you find the four-sided square?",
  shape_yes_square: "Yay! That is a square!",
  shape_find_triangle: "Can you find the pointy triangle?",
  shape_yes_triangle: "Hooray! That is a triangle!",
  shape_find_star: "Can you find the shiny star?",
  shape_yes_star: "Twinkle, twinkle! That is a star!",
  shape_find_heart: "Can you find the sweet heart?",
  shape_yes_heart: "Lovely! That is a heart!",
  shape_find_diamond: "Can you find the sparkly diamond?",
  shape_yes_diamond: "Brilliant! That is a diamond!",
  shape_find_oval: "Can you find the egg-shaped oval?",
  shape_yes_oval: "Great job! That is an oval!",
  shape_find_moon: "Can you find the sleepy crescent moon?",
  shape_yes_moon: "Wonderful! That is a crescent moon!",

  // Memory & Patterns
  memory_match: "Hooray! You found a matching pair!",
  memory_try: "Not a match yet! Remember where they are hiding!",
  pattern_ask: "Look at the train cars! Which one comes next?",
  pattern_yay: "Choo choo! You completed the pattern! All aboard!",

  // 12 MORE Animals: panda, bunny, bear, giraffe, zebra, tiger, sheep, horse, bee, turtle, koala, fox
  animal_find_panda: "Can you tap the cuddly panda?",
  animal_sound_panda: "Munch, munch! Who is black and white and loves eating bamboo?",
  animal_name_panda: "Panda!",
  animal_fact_panda: "Yay, the panda! Pandas love to munch crunchy green bamboo all day!",

  animal_find_bunny: "Can you tap the fluffy bunny?",
  animal_sound_bunny: "Hop, hop, hop! Who has long wiggly ears and loves carrots?",
  animal_name_bunny: "Bunny!",
  animal_fact_bunny: "Yes, the bunny! Bunnies hop super fast with their fluffy cotton tails!",

  animal_find_bear: "Can you tap the big friendly bear?",
  animal_sound_bear: "Grrr, grrr! Who is furry and brown and loves sweet honey?",
  animal_name_bear: "Bear!",
  animal_fact_bear: "Awesome, the bear! Bears love yummy berries and long cozy winter naps!",

  animal_find_giraffe: "Can you tap the tall giraffe?",
  animal_sound_giraffe: "Stretch, stretch! Who has the longest neck to reach treetop leaves?",
  animal_name_giraffe: "Giraffe!",
  animal_fact_giraffe: "Hooray, the giraffe! Giraffes are the tallest animals on land!",

  animal_find_zebra: "Can you tap the stripy zebra?",
  animal_sound_zebra: "Clip, clop! Who wears black and white stripes like pajamas?",
  animal_name_zebra: "Zebra!",
  animal_fact_zebra: "Yes, the zebra! Every single zebra has its own special stripe pattern!",

  animal_find_tiger: "Can you tap the orange tiger?",
  animal_sound_tiger: "Grrowl! Who is a big orange cat with bold black stripes?",
  animal_name_tiger: "Tiger!",
  animal_fact_tiger: "Woohoo, the tiger! Tigers are super strong swimmers and love to prowl!",

  animal_find_sheep: "Can you tap the fluffy white sheep?",
  animal_sound_sheep: "Baa, baa! Who wears a soft woolly coat and says baa?",
  animal_name_sheep: "Sheep!",
  animal_fact_sheep: "Yay, the sheep! Sheep have super cozy wool and say baa, baa!",

  animal_find_horse: "Can you tap the galloping horse?",
  animal_sound_horse: "Neigh, neigh! Who runs super fast in the meadow and says neigh?",
  animal_name_horse: "Horse!",
  animal_fact_horse: "Yes, the horse! Horses love to gallop fast and munch crunchy apples!",

  animal_find_bee: "Can you tap the busy little bee?",
  animal_sound_bee: "Buzz, buzz, buzz! Who flutters to flowers and makes sweet honey?",
  animal_name_bee: "Bee!",
  animal_fact_bee: "Hooray, the bee! Bees dance to tell their friends where the best flowers are!",

  animal_find_turtle: "Can you tap the happy green turtle?",
  animal_sound_turtle: "Plod, plod! Who carries a cozy shell house right on their back?",
  animal_name_turtle: "Turtle!",
  animal_fact_turtle: "Awesome, the turtle! Turtles can tuck safely inside their strong shells!",

  animal_find_koala: "Can you tap the sleepy koala?",
  animal_sound_koala: "Yawn! Who hugs gum trees in Australia with big fuzzy ears?",
  animal_name_koala: "Koala!",
  animal_fact_koala: "Yes, the koala! Koalas love to cuddle up high in eucalyptus trees!",

  animal_find_fox: "Can you tap the clever little fox?",
  animal_sound_fox: "Yip, yip! Who has pointy orange ears and a big fluffy tail?",
  animal_name_fox: "Fox!",
  animal_fact_fox: "Yay, the fox! Foxes have super sharp ears and love to pounce and play!",

  // Numbers Game (Listen & Pick from 3-4 options, 1-20)
  intro_numbers: "Welcome to Number Pop! Listen closely for the number and tap it!",
  num_11: "Eleven!",
  num_12: "Twelve!",
  num_13: "Thirteen!",
  num_14: "Fourteen!",
  num_15: "Fifteen!",
  num_16: "Sixteen!",
  num_17: "Seventeen!",
  num_18: "Eighteen!",
  num_19: "Nineteen!",
  num_20: "Twenty!",
  number_find_1: "Can you tap the number one?",
  number_find_2: "Can you tap the number two?",
  number_find_3: "Can you tap the number three?",
  number_find_4: "Can you tap the number four?",
  number_find_5: "Can you tap the number five?",
  number_find_6: "Can you tap the number six?",
  number_find_7: "Can you tap the number seven?",
  number_find_8: "Can you tap the number eight?",
  number_find_9: "Can you tap the number nine?",
  number_find_10: "Can you tap the number ten?",
  number_find_11: "Can you tap the number eleven?",
  number_find_12: "Can you tap the number twelve?",
  number_find_13: "Can you tap the number thirteen?",
  number_find_14: "Can you tap the number fourteen?",
  number_find_15: "Can you tap the number fifteen?",
  number_find_16: "Can you tap the number sixteen?",
  number_find_17: "Can you tap the number seventeen?",
  number_find_18: "Can you tap the number eighteen?",
  number_find_19: "Can you tap the number nineteen?",
  number_find_20: "Can you tap the number twenty?",

  // Shape Tracer Drawing Game
  intro_drawing: "Welcome to Shape Tracer! Use your crayon to trace along the dotted shape!",
  draw_circle: "Let's draw a round circle! Follow the dotted line all the way around!",
  draw_square: "Let's draw a square! Trace all four straight sides!",
  draw_triangle: "Let's draw a triangle! Follow the three pointy sides!",
  draw_star: "Let's draw a shiny star! Trace around all the points!",
  draw_heart: "Let's draw a sweet heart! Follow the curvy lines!",
  draw_diamond: "Let's draw a sparkly diamond! Trace all four corners!",
  draw_oval: "Let's draw an oval! Follow the smooth egg shape!",
  draw_moon: "Let's draw a crescent moon! Trace the curvy moon!",
  draw_yay: "Woohoo! What a wonderful drawing! You are a real artist!",

  // Animal Homes (Habitats) Game
  intro_habitats: "Welcome to Animal Homes! Look at the animal and tap the home where it lives!",
  habitat_where_lion: "Where does the lion live?",
  habitat_where_elephant: "Where does the elephant live?",
  habitat_where_duck: "Where does the duck live?",
  habitat_where_frog: "Where does the frog live?",
  habitat_where_cow: "Where does the cow live?",
  habitat_where_cat: "Where does the cozy cat live?",
  habitat_where_dog: "Where does the playful puppy live?",
  habitat_where_pig: "Where does the piggy live?",
  habitat_where_owl: "Where does the wise owl live?",
  habitat_where_monkey: "Where does the silly monkey live?",
  habitat_where_whale: "Where does the big blue whale live?",
  habitat_where_penguin: "Where does the waddling penguin live?",
  habitat_where_panda: "Where does the cuddly panda live?",
  habitat_where_bunny: "Where does the fluffy bunny live?",
  habitat_where_bear: "Where does the big brown bear live?",
  habitat_where_giraffe: "Where does the tall giraffe live?",
  habitat_where_zebra: "Where does the stripy zebra live?",
  habitat_where_tiger: "Where does the orange tiger live?",
  habitat_where_sheep: "Where does the woolly sheep live?",
  habitat_where_horse: "Where does the fast horse live?",
  habitat_where_bee: "Where does the busy bee live?",
  habitat_where_turtle: "Where does the green turtle live?",
  habitat_where_koala: "Where does the sleepy koala live?",
  habitat_where_fox: "Where does the clever fox live?",

  habitat_yes_farm: "Woohoo! That friend lives on the sunny farm!",
  habitat_yes_ocean: "Splish splash! That friend swims in the deep blue ocean!",
  habitat_yes_pond: "Yay! That friend loves splashing in the lily pad pond!",
  habitat_yes_jungle: "Hooray! That friend lives in the leafy green jungle!",
  habitat_yes_savanna: "Awesome! That friend roams the sunny savanna grasslands!",
  habitat_yes_ice: "Brrr! Yay! That friend lives on the snowy ice!",
  habitat_yes_forest: "Wonderful! That friend lives in the cozy forest trees!",
};

function float32ToTrimmedWav(floatSamples, sampleRate) {
  const threshold = 0.008;
  let start = 0;
  let end = floatSamples.length - 1;
  while (start < end && Math.abs(floatSamples[start]) < threshold) start++;
  while (end > start && Math.abs(floatSamples[end]) < threshold) end--;
  // Keep 60ms gentle padding on both sides so breaths/plosives never clip
  const pad = Math.floor(sampleRate * 0.06);
  start = Math.max(0, start - pad);
  end = Math.min(floatSamples.length - 1, end + pad);

  const count = end - start + 1;
  const dataSize = count * 2;
  const buffer = Buffer.alloc(44 + dataSize);

  buffer.write("RIFF", 0);
  buffer.writeUInt32LE(36 + dataSize, 4);
  buffer.write("WAVE", 8);
  buffer.write("fmt ", 12);
  buffer.writeUInt32LE(16, 16); // PCM chunk size
  buffer.writeUInt16LE(1, 20);  // PCM format
  buffer.writeUInt16LE(1, 22);  // Mono
  buffer.writeUInt32LE(sampleRate, 24);
  buffer.writeUInt32LE(sampleRate * 2, 28); // Byte rate
  buffer.writeUInt16LE(2, 32);  // Block align
  buffer.writeUInt16LE(16, 34); // Bits per sample
  buffer.write("data", 36);
  buffer.writeUInt32LE(dataSize, 40);

  // Normalize gently to -1.5dB peak for consistent kid-friendly loudness
  let peak = 0.01;
  for (let i = start; i <= end; i++) {
    const a = Math.abs(floatSamples[i]);
    if (a > peak) peak = a;
  }
  const gain = Math.min(1.5, 0.85 / peak);

  let offset = 44;
  for (let i = start; i <= end; i++) {
    let s = floatSamples[i] * gain;
    if (s > 1) s = 1;
    if (s < -1) s = -1;
    buffer.writeInt16LE(Math.round(s * 32767), offset);
    offset += 2;
  }
  return buffer;
}

async function main() {
  const voiceArg = process.argv.find((a) => a.startsWith("--voice="));
  const speedArg = process.argv.find((a) => a.startsWith("--speed="));
  const voice = voiceArg ? voiceArg.split("=")[1] : "af_heart";
  const speed = speedArg ? parseFloat(speedArg.split("=")[1]) : 0.96;

  console.log(`Loading Kokoro-82M neural TTS model (${voice}, speed=${speed})...`);
  const tts = await KokoroTTS.from_pretrained("onnx-community/Kokoro-82M-v1.0-ONNX", {
    dtype: "q8",
    device: "cpu",
  });

  const entries = Object.entries(VOICE_LINES);
  let generated = 0;
  let skipped = 0;

  for (const [id, text] of entries) {
    const outPath = resolve(OUT_DIR, `${id}.wav`);
    if (existsSync(outPath) && !process.argv.includes("--force")) {
      skipped++;
      continue;
    }
    const audio = await tts.generate(text, { voice, speed });
    const wavBuf = float32ToTrimmedWav(audio.audio, audio.sampling_rate);
    writeFileSync(outPath, wavBuf);
    generated++;
    if (generated % 15 === 0 || generated === entries.length - skipped) {
      console.log(`Progress: ${generated + skipped}/${entries.length} (last: ${id}, ${(wavBuf.length / 1024).toFixed(1)} KB)`);
    }
  }

  // Write caption manifest JSON for in-game speech bubbles
  writeFileSync(resolve(OUT_DIR, "manifest.json"), JSON.stringify(VOICE_LINES, null, 2));
  console.log(`Done! Generated ${generated} clips, skipped ${skipped}. Manifest saved.`);
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
