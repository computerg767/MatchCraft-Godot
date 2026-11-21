# MatchCraft-Godot ⚔️🧩 *(DEPRECATED)*

> **Status: Archived / Deprecated** — Built on **Godot 4.6** (`GL Compatibility`), this project is no longer maintained. Fighting Godot's `Control` container layout system, competing custom sizing/font scripts, hardcoded match logic, scene-swap state loss, and unfinished export/mode paths collided head-on with how Godot is designed to work—so the repository was retired to preserve every lesson learned.

---

## 📜 The Chronicle of MatchCraft-Godot

It began with a bold, creative vision: **MatchCraft**—a custom card-matching and crafting game where players could build their own cards (with custom text and imported images), choose pair counts, tweak settings like text-to-speech and card shape, and play a tactile memory-matching game.

Instead, **MatchCraft-Godot** became a battle against architectural gravity. Every ambitious piece—snap-scrolling card crafters, binary-search font syncers, square-aspect grid overrides, native file dialogs, and 4K scaling—pulled harder against Godot's native design grain until archiving the repo and taking the notes was the cleanest call.

---

## ⚙️ What Was Built Under the Hood

* **Engine & Renderer:** Godot `4.6` on the `GL Compatibility` renderer with ETC2/ASTC texture compression enabled
* **Display & Input:** A `3840×2160` base viewport in fullscreen mode (`viewport` stretch mode, `expand` aspect) with mouse-to-touch emulation enabled
* **Autoload & Settings (`GameSettings.gd`):** Global singleton tracking `tts_enabled` and `card_shape_mode` (`0` = Rectangle, `1` = Square)
* **Matching Board (`main.gd` & `card.gd`):**
  * `main.gd` shuffles a 16-card (`A`–`H`) set into a `GridContainer`, manages turn locking (`is_processing`), `await`s flip animations and mismatch timers, and recalculates card sizing on viewport resize (including a 4×4 square-card layout branch)
  * `card.gd` extends `Button` with a child `Label`, `RECTANGLE` and `SQUARE` shape modes, dynamic font scaling, `Tween` flip animations (`reveal` / `hide_card`), match disabling, and English TTS readout via `DisplayServer.tts_speak`
* **Crafting & Scroll Prototyping (`crafting_pair_three.gd` & `crafting_pair_three_scrollcontainer.gd`):** Dynamically generated vertical `ScrollContainer` pages with snap scrolling (`_on_scroll_ended`), `LineEdit` text inputs, image import buttons, and `NativeDialogs` / `FileDialog` hooks
* **Custom UI & Font Experimentation (`font_size_expand_to_buttons.gd` & `FontSyncHBoxContainer.gd`):** A `Button` subclass using binary search over `Font.get_string_size()` to fit text, paired with a container that syncs the smallest optimal font size across managed buttons
* **Export Presets (`export_presets.cfg`):** Configured for **Android** (`Match Craft 1.0.apk`, currently targeting `x86_64`) and **iOS** (including photo library usage copy for card customization)

---

## 💥 Why It Was Deprecated (Architectural Clashes & Bottlenecks)

* **Fighting Godot's Container & Resize Lifecycle:** Overriding `custom_minimum_size`, `size.y`, and layout geometry inside resize callbacks, `process_frame` awaits, and `Control` containers clashes with Godot's container layout pass—amplified on a `3840×2160` virtual canvas and extreme theme overrides (such as `font_size = 5112` on `FileDialog`)
* **Too Many Competing Sizing & Font Paths:** Mixing manual `Control` dimension math, `card.gd` font scaling, `font_size_expand_to_buttons.gd` binary search + `FontSyncHBoxContainer.gd` syncing, and hardcoded font sizes created overlapping layout responsibilities
* **Disconnected Crafting & Match Pipelines:** Crafting screens and `change_scene_to_file()` navigation weren't wired into a persistent deck/state model, while `main.gd` remained tied to a hardcoded 16-letter (`A`–`H`) array and a fixed 4×4 square-grid assumption
* **Unfinished Modes & Dead-End Handlers:** Several branches across pair-amount selection (`4`–`8`) and menu/existing-game handlers exited via `get_tree().quit()` rather than routing into full gameplay
* **Platform & Export Rough Edges:** Desktop vs. native/sandboxed mobile file picking (`NativeDialogs`, `DisplayServer.file_dialog_show`, `FileDialog`) and incomplete Android export settings (`x86_64` enabled, placeholder package name) added extra friction

---

## 🧠 Lessons Salvaged from the Wreckage

1. **Let Containers & Themes Do Their Job:** Rely on Godot's `Control` containers, anchors, size flags, and `Theme` variations before writing custom resize loops or binary-search font fitters
2. **Decouple Data, Deck State, and Rules from UI Nodes:** Store card data, custom textures/text, pair counts, and match state in dedicated data structures/resources/autoloads so UI scenes stay lightweight and swappable
3. **Build One End-to-End Slice First:** Connect a single complete loop—choose pairs/craft cards → store deck → play & win/reset—before adding extra modes, shape toggles, or custom font syncers
4. **Verify Platform Pickers & Exports Early:** Test target-device file/photo picking and real mobile ABIs (`arm64-v8a` for Android) early in development

---

## 🗂️ Repository Status

* **Status:** **Deprecated / Archived** — No longer actively maintained
* **Purpose:** Preserved as a learning snapshot, UI/crafting experiment, and reminder of hard-won engine lessons

---

## 🕯️ Epilogue

Every deprecated repo is proof that you pushed an idea far enough to discover its real constraints. **MatchCraft-Godot** may be retired here, but the creativity behind it—and everything learned along the way—is ready for the next build.
```[cite: 2, 5, 6, 7, 9, 11, 13, 15, 17, 19, 21, 23, 25]

Whenever you're ready for your next project, I'm here to help you design it cleanly from day one!
