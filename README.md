# MatchCraft-Godot ⚔️🧩 *(DEPRECATED)*

> **Status: Archived / Deprecated** — Built on **Godot 4.6** (`GL Compatibility`), this project is no longer maintained. Core mechanics and design choices collided head-on with how Godot expects UI, scaling, state, and exports to work—so the project was retired so the lessons learned can fuel a cleaner build.

---

## 📜 The Legend of MatchCraft-Godot

It began with a deceptively simple vision: **MatchCraft**—a card-and-crafting matching experience where players could craft/customize cards and play across screens. With a bold star-and-pencil emblem and big ambitions, **MatchCraft-Godot** marched into the engine ready to conquer.

Instead, the repo became a chronicle of **fighting the engine's design grain**. Every system pushed back harder than expected, turning straightforward features into tangled workarounds until calling time of death became the smartest move in the room.

---

## ⚙️ What Was Under the Hood

From the project configuration and scenes, **MatchCraft-Godot** took shape around:

* **Engine & Renderer:** Godot `4.6` running on the `GL Compatibility` renderer (`gl_compatibility`) with ETC2/ASTC texture compression enabled[cite: 5].
* **Display & Scaling:** A `3840×2160` (4K) base viewport in fullscreen mode (`mode=3`), using `viewport` stretch mode and `expand` aspect—an aggressive canvas choice that heavily shapes `Control` node layouts, font sizing, and hit targets[cite: 5].
* **Architecture & Addons:**
  * Autoload singleton: `GameSettings` (`res://Scripts/GameSettings.gd`)[cite: 5]
  * Global node group: `cards`[cite: 5]
  * Enabled editor plugin: `native_dialogs` (`res://addons/native_dialogs/plugin.cfg`)[cite: 5]
  * Input: Mouse-to-touch emulation enabled (`pointing/emulate_touch_from_mouse=true`)[cite: 5]
* **Target Platforms:** Export presets configured for **Android** (`Match Craft 1.0.apk`) and **iOS** (including photo library access wording for customizing cards)[cite: 2].

---

## 💥 Why It Fell (Architectural Clashes)

* **Fighting Godot's Scene & Control Paradigm:** Matching games and dynamic card/crafting UIs thrive on clean data-driven models decoupled from UI nodes. Mixing gameplay state, layout scaling, and scene/node lifecycles creates friction fast in Godot.
* **4K `viewport` Scaling Pressure:** Locking a `3840×2160` base resolution with `viewport` stretch mode forces the entire virtual canvas to render at high resolution and scale dynamically, magnifying any layout, container, or dynamic font-sizing quirks[cite: 5].
* **Workaround Gravity:** Fixing one layout or state issue with scene-level band-aids made the next screen harder to wire up cleanly.
* **Unfinished Export & Platform Polish:** Presets show early-stage rough edges—such as Android only enabling `x86_64` (emulator/desktop ABI rather than `arm64-v8a` for most real phones) and placeholder package naming (`com.example.$genname`)[cite: 2].

---

## 🧠 Battle Scars & Lessons Salvaged

1. **Separate Data & Rules from Nodes:** Keep card definitions, crafting recipes, and match logic in pure data structures/resources—let scenes be dumb views that react to state.
2. **Design Layout & Resolution Early:** Test `Control` containers, aspect ratios, and dynamic text sizing early instead of discovering scaling surprises late.
3. **Keep Export Targets Honest:** Verify real-device ABIs (`arm64-v8a`), bundle/package IDs, and permissions before treating an export preset as ready[cite: 2].
4. **Know When to Sunset:** Archiving a repo cleanly beats forcing a square peg into a round hole for months.

---

## 🗂️ Repository Status

* **Maintenance:** **Deprecated / Archived** — No active feature development.
* **Purpose:** Preserved as a learning artifact, UI/scene experiment, and cautionary tale of what *not* to force in Godot.

---

## 🕯️ Epilogue

To the late nights spent wrestling nodes, signals, and scenes: **respect**. A deprecated repo isn't wasted effort—it's tuition paid in full for the next build.

*MatchCraft-Godot — retired with honor.*
