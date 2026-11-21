# MatchCraft-Godot ⚔️🧩 *(DEPRECATED)*

> **Status: Archived / Deprecated** — Built on **Godot 4.6** (`GL Compatibility`), this project is no longer maintained. Core mechanics, container layout fighting, scene-swap state loss, and mobile export/dialog assumptions collided head-on with how Godot is designed to work—so the project was archived to preserve the lessons learned.

---

## 📜 The Legend of MatchCraft-Godot

It started with an ambitious, heartfelt idea: **MatchCraft**—a custom card-matching and crafting game where players could craft their own cards (custom text and imported images), choose pair counts, and play with spoken card feedback.

Instead, **MatchCraft-Godot** became a textbook saga of **wrestling Godot's architecture**. Every step forward—from snap-scrolling card crafters to native file pickers and 4K UI scaling—ran straight into engine conventions that demanded a different design from the ground up.

---

## ⚙️ Architecture & What Was Built

* **Engine & Renderer:** Godot `4.6` using the `GL Compatibility` renderer with ETC2/ASTC texture compression enabled
* **Display Setup:** A `3840×2160` base viewport in fullscreen mode with `viewport` stretch mode and `expand` aspect, plus mouse-to-touch emulation enabled
* **Scenes & Scripts:**
  * **Screen Flow & Navigation:** Multi-scene transitions via `get_tree().change_scene_to_file(...)` across entry, craft-selection, pair-amount selection (`3` through `8` options), and main play screens
  * **Card Crafter (`crafting_pair_three.gd`):** Dynamically builds a vertical `ScrollContainer` of full-height pages with snap scrolling (`_on_scroll_ended`), text inputs (`LineEdit`), image import buttons, and `NativeDialogs` / `FileDialog` hooks
  * **Card Node (`card.gd`):** A `Button`-based card with a `Label`, `RECTANGLE` vs. `SQUARE` shape modes, dynamic font scaling on resize, `Tween` horizontal flip animations (`reveal` / `hide_card`), match disabling, and English TTS readout via `DisplayServer.tts_speak` (respecting a `GameSettings` autoload toggle)
* **Export Targets:** Configured presets for **Android** (`Match Craft 1.0.apk`, currently targeting `x86_64`) and **iOS** (including photo library usage copy for customizing cards)[cite: 2, 5, 7, 9, 11, 13, 15]

---

## 💥 Why It Was Deprecated (Architectural Clashes & Gotchas)

* **Fighting Container Layout & Resize Loops:** Manually overriding `custom_minimum_size`, `size.y`, and `pivot_offset` while awaiting process frames and reacting to viewport resizes clashes with Godot's `Control` container pass lifecycle—especially when paired with a 4K virtual resolution and oversized theme overrides (`font_size = 5112` on `FileDialog`)
* **Scene Transitions Without Persistent Game State:** Using `change_scene_to_file()` tears down the current scene tree, meaning custom-crafted card text and imported textures in the crafting flow aren't carried into a persistent match state
* **Platform & Dialog Friction:** Mixing `NativeDialogs` singleton checks, `DisplayServer.file_dialog_show`, and `FileDialog` (`ACCESS_FILESYSTEM`) creates friction across desktop vs. sandboxed mobile file/photo pickers, alongside unfinished mobile export details (such as Android having only `x86_64` checked and a template package ID)
* **Unfinished Mode Branches & Dead Ends:** Several mode buttons (such as pair counts `4` through `8` in `crafting_pair_amount_selection.gd` and an existing-game handler) were wired to `get_tree().quit()` as placeholders rather than full gameplay branches
* **Coupled Card Logic:** Putting flip tweens, font math, stylebox overrides, and TTS directly inside the `Button` node made state management harder to scale cleanly[cite: 2, 5, 7, 9, 11, 13, 15]

---

## 🧠 Lessons Salvaged from the Wreckage

1. **Let Containers Own Layout:** Work *with* Godot's `Control` containers, anchors, and size flags instead of manually forcing sizes during resize callbacks
2. **Decouple State & Crafted Data from Scenes:** Store crafted decks, card pairs, and match rules in dedicated data structures/resources/autoloads that survive scene changes
3. **Wire Core Loops Before Edge Modes:** Get one complete end-to-end loop (`Craft → Save Deck → Play Match → Win/Reset`) working cleanly before expanding pair counts or platform polish
4. **Validate Mobile Pickers & Exports Early:** Test real device file/photo picking and target ABIs (`arm64-v8a` for Android) early rather than leaving export presets half-configured[cite: 2, 5, 7, 9, 11, 13, 15]

---

## 🗂️ Repository Status

* **State:** **Deprecated / Archived** — No longer actively maintained[cite: 6]
* **Intent:** Kept as a historical snapshot, UI/crafting prototype, and reminder of architectural lessons learned[cite: 6]

---

## 🕯️ Epilogue

Every deprecated prototype leaves behind real engineering clarity. **MatchCraft-Godot** may be retired in this repo, but the idea—and everything learned trying to bend it into Godot—lives on for whatever gets built next[cite: 2, 5, 7, 9, 11, 13, 15].
