# BOXCARS v1.0.0

A retro, hyper-fluid roguelike dice-gambling engine-builder built with **Godot 4.7**.

**Live Page:** https://azhanwbf.github.io/boxcars/  
**Releases:** https://github.com/azhanwbf/boxcars/releases

## Features
- **90 Zodiacs** across 6 color worlds (**Western**, **Chinese**, **Vedic**, **Celtic**, **Egyptian**, **Mayan**) + **9 Secret Exotics**
- **24 Elder Futhark Nordic Runes** across 3 Aettir (`1/4` Common, `1/2` Rare, `1/1` Mythic & Exotic)
- **21 Phoenician Tablets** & **8 Editions** (including *Astral* & *Shadow*)
- **15 Starter Dice** × **10 Craps Stakes** & **21 Major Pass Bosses**
- **BigNum** scaling past `$9.99e999` into **NaN** (hidden internal exponent up to `e32767`)
- Full mobile Touch Mode (`1.5×` scale + safe-area cutouts + haptics) & desktop layout

## Running Verification Tests
```bash
godot --headless --path . res://tests/test_runner.tscn
```

## GitHub Pages Setup
1. Create an empty repository named `boxcars` under `github.com/azhanwbf`.
2. Push this repo:
   ```bash
   git remote add origin https://github.com/azhanwbf/boxcars.git
   git push -u origin main
   ```
3. In **Settings → Pages**, set Source to **`main` / `/docs`**.

## Credits
- **Developed by:** Azhan Bhatt
- **Game Direction, Design, Programming, Art, Audio & UI:** Azhan Bhatt
- **Testing:** Zahraan
- **Published by:** Garvock Studios
