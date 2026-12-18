[Русский](README.md) | [English](README.en.md)

<div align="center">

# 🌀 Paradox-Dota-AI

**Dota 2 bots that play like humans, not like scripts.**

[![Version](https://img.shields.io/badge/version-0.1.0-2ea44f)](bots/FuncLib/systems/version.lua)

Realism • Dynamic adaptation • Optimization

</div>

---

> **Version 0.1.0 — a new chapter.** The version was reset: the project is undergoing rework, audit and rebranding.

> Honest about the codebase: it evolves from open community work (BeginnerAI, Fretbots) — this is a deep rework of an existing codebase, not "written from scratch". Below, every claim carries an audit status.

## 🧠 Three pillars

### 1. Realism & unpredictability

- **Weighted draft randomization** — pick scoring via matchup data (`FretBots/matchups_data.lua`: `GetAdvantage`, `IsSynergy`, `IsCounter`), position weights (`FuncLib/data/hero_pos_weights.lua`), weak-hero penalties (linear/quad/exp) and `RandomInt` thresholds. ✅ implemented
- **Behavioral randomness** — 124 `RandomInt`, 10 `RandomFloat`, 22 `math.random` call sites: random builds (`Skill.GetRandomBuild`), chat timing, line selection. ✅ implemented
- **Human-like reaction delay** — 🚧 not implemented as a dedicated system. Think-loop throttling exists (below), but there is no human reaction/error model (missed spells, forgotten wards).

### 2. Dynamic adaptation

- **Counterpicks & synergies** — `hero_selection.lua` scores heroes: `+sqrt(advantage)`, synergy `+1.5`, counter `−0.5`, position weights. ✅ implemented
- **Adaptive itemization** — `item_strategy.lua`: `magic_heavy`, `illusion_heavy`, `invisibility` categories + per-hero counters (PA → MKB/Bloodthorn, Riki → Dust/Gem/Sentry); `item_purchase_generic.lua` dynamically buys Dust vs invisibility. ✅ implemented (rule-based, not ML)
- **Talents** — per-hero t10/t15/t20/t25 tables (`Skill.GetTalentBuild`, Meepo/Invoker special cases). ✅ implemented; 🚧 talent choice is not enemy-adaptive (fixed tables + random build pick).
- **Difficulty** — ⚠️ lobby difficulty (Easy…Unfair) is **not used** by the code (no `GetGameDifficulty`/`BOT_DIFFICULTY` references). Actual difficulty = FretBots presets 0–10 (`Customize.Fretbots.Default_Difficulty`, default 2) + chat voting. FretBots dynamic difficulty raises bot GPM/stats when humans lead in kills. ✅ implemented, but differently from "lobby selection".

### 3. Optimization

- **Radius clamping** — all `GetNearby*` overridden in `global_overrides.lua` with `math.min(radius,1600)` + visibility guards. ✅
- **Throttling** — `MinionThink` ≥0.3s + tier intervals ×(1+ThinkLess); `BuybackUsageThink` ≥2s; `ShouldSkipBotThink` for dead/illusions; `HandleIdleBotState` (1s checks). ✅
- **Frame staggering** — `FrameProcessTime=0.01` + per-PlayerID stagger (`SetFrameProcessTime`). ✅ (limited adoption)
- **Caching** — `cache.lua`: 0.5s TTL global states, 10s eviction, 30s auto-cleanup. 🚧 adopted spot-wise (mainly `push.lua`, `utils.lua`, `combat.lua`); most per-tick logic calls the API directly.
- **`FindUnitsInRadius`** — only 4 call sites repo-wide (FretBots only, not per-tick bot logic). ✅
- **FPS / no leaks** — 🔬 not statically verifiable. No obvious unbounded structures found, but in-game measurements are required (below).

## 📊 Audit status v0.1.0

| Claim | Status | Evidence |
| --- | --- | --- |
| Weighted randomization | ✅ | hero_selection.lua, Skill.GetRandomBuild |
| Counterpicks/synergies | ✅ | matchups_data.lua (173 KB of data) |
| Adaptive itemization | ✅ | item_strategy.lua, item_purchase_generic.lua |
| Reaction delay/mistakes | 🚧 absent | reaction/mistake search — comments only |
| Lobby difficulty Easy→Unfair | ⚠️ different | FretBots presets 0–10 + voting |
| "No hidden bonuses" | ⚠️ conditional | base script — yes; FretBots/Buff — bonuses (opt-in, announced) |
| API optimization | ✅ partial | 1600 clamps, throttling, spot caching |
| FPS/leaks | 🔬 | in-game measurements needed |

## 🎚️ Difficulty & bonuses (honestly)

- **Base script** (no FretBots/Buff): no gold/XP/damage bonuses — bots play by the standard rules.
- **FretBots** (optional, manual console launch like Buff: `sv_cheats 1` → `script_reload_code bots/FretBots`; no auto-launch in the repo): the Standard preset grants role-based GPM/XPM multipliers (1.2/1.1/1.0/0.9/0.9), death bonuses (gold, armor, magic resist, levels, stats, neutrals), +100 starting gold, neutrals one tier ahead. Everything is announced in chat and configurable (`FretBots/SettingsDefault.lua`, `Customize.Fretbots`). Dynamic difficulty increases bonuses when humans lead in kills.
- **Buff** (optional, manual, `sv_cheats 1`): GPM/XPM for cores only + random neutrals. See `bots/Buff/README.md`.

> ⚠️ **GPT chat privacy:** with FretBots enabled and `Allow_AI_GPT_Response=true` (default), your chat text, nickname, **SteamID** and difficulty are sent to the third-party server `chatgpt-with-dota2bot.onrender.com`. Disable via `Customize.Allow_AI_GPT_Response=false` or `Allow_Trash_Talk=false`. For full project independence this external backend should be replaced or disabled.

## 📥 Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/QuasarHeartofOmega/Paradox-Dota-AI.git
   ```
2. Copy `bots/` into `<Steam>/steamapps/common/dota 2 beta/game/dota/scripts/vscripts/` or create a symlink:
   **Windows (admin cmd):**
   ```cmd
   mklink /D "C:\Program Files (x86)\Steam\steamapps\common\dota 2 beta\game\dota\scripts\vscripts\bots" "C:\path\to\Paradox-Dota-AI\bots"
   ```
   **Linux/macOS:**
   ```bash
   ln -s /path/to/Paradox-Dota-AI/bots ~/.steam/steam/steamapps/common/dota\ 2\ beta/game/dota/scripts/vscripts/bots
   ```
3. Create a **Custom Lobby**, server **Local Host**. Bots get the **.Paradox** suffix (`team_names.lua: defaultPostfix='Paradox'`).

## 💬 Chat commands

| Command | Description |
| --- | --- |
| `!pos X` | Swap role with a bot (`!pos 2` — take mid) |
| `!Xpos Y` | Reassign a bot's role (`!3pos 5`) |
| `!pick HERO` | Pick a hero for a bot (`/all !pick sniper` — for enemies) |
| `!ban HERO` | Ban a hero |
| `!sp XX` / `!speak XX` | Bot language: en, zh, ru, ja |

Batch commands work: `!pick io; !ban sniper`. On short-name collisions use `npc_dota_hero_...`.

## 🎛️ Customization

| What | Where |
| --- | --- |
| Picks, bans, names, roles, language, trash talk, GPT | `bots/Customize/general.lua` |
| Per-hero settings | `bots/Customize/hero/` |
| FretBots presets | `bots/FretBots/SettingsDefault.lua` |
| ThinkLess (0–10, default 1) | `Customize/general.lua` — increases minion think intervals and frame staggering; limited FPS impact (see the in-file comment) |

To keep settings across updates, copy `Customize` into `.../vscripts/game/Customize`.

## 📁 Structure

```text
bots/
├── hero_selection.lua           # Picks/bans, counterpicks, chat commands
├── bot_generic.lua              # Entry point (hero build loading, MinionThink)
├── ability_item_usage_generic.lua  # Abilities/items/talents (168 KB)
├── item_purchase_generic.lua    # Purchasing (adaptive)
├── mode_*_generic.lua           # Behavior modes
├── BotsLib/                     # 128 hero build files
├── FuncLib/                     # Core: 15 general_utils modules (321 exported functions, 345 definitions incl. locals), data/, systems/, hero/
├── FretBots/                    # Optional mode: dynamic difficulty, bonuses, neutrals, voiceover, GPT chat
├── Buff/                        # Optional mode: core GPM/XPM (sv_cheats)
├── Customize/                   # User settings
├── ts_libs/                     # json, http, enums
└── disabled/                    # 3 disabled mode scripts
```

## 🔬 How to verify FPS/leaks yourself

1. Local Host lobby, `cl_showfps 1` (or an FPS overlay).
2. Compare: vanilla bots → Paradox without FretBots → Paradox + FretBots.
3. Long 60+ min match: watch the FPS trend and dota2 process memory.
4. Vary `Customize.ThinkLess` (0…10) and compare.

## 📄 License & attribution

MIT (`LICENSE`). Built on open community work: **BeginnerAI**, **Fretbots**, contributions by ryndrb@ and others (see `bots/Buff/README.md`). Independent project, not affiliated with Valve Corporation. Dota 2 is a trademark of Valve Corporation.