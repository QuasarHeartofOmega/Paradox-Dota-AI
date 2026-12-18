[Русский](README.md) | [English](README.en.md)

<div align="center">

# 🌀 Paradox-Dota-AI

**Dota 2 bots that play like humans, not like scripts.**

[![Version](https://img.shields.io/badge/version-0.1.0-2ea44f)](bots/FuncLib/systems/version.lua)

Realism • Dynamic adaptation • Fair play • Optimization

</div>

---

> **Version 0.1.0.** The new systems (Difficulty, Humanize, KeywordChat, Bex) are written from scratch. The core is a deep rework of open community work with attribution preserved (see `NOTICE`). Artificial bot bonuses and the external ChatGPT chat have been **removed**.

## 🧠 Realism & unpredictability

- **Weighted draft randomization** — pick scoring via matchups (`ParadoxCore/matchups_data.lua`), position weights, weak-hero penalties, `RandomInt` thresholds. ✅
- **Reaction delay** — `ParadoxCore/Humanize.lua`: a bot casts no faster than a human reaction time (0.05–0.33 s, larger on lower difficulty). ✅
- **Misses** — cast-location jitter (`AimOffset`), near-zero on Unfair. ✅
- **Mistakes** — forgotten wards (`mode_ward`) and occasional tower dives (`mode_retreat`). ✅
- **Behavioral randomness** — random builds (`Skill.GetRandomBuild`), timing and lines. ✅

## 📊 Dynamic adaptation

- **Counterpicks & synergies** — `hero_selection.lua` + `matchups_data.lua` (`GetAdvantage/IsSynergy/IsCounter`). ✅
- **Adaptive itemization** — `item_strategy.lua` (magic/illusion/invisibility counter categories + per-hero counters), dynamic Dust vs invisibility. ✅
- **Talents** — per-hero t10/t15/t20/t25 tables, Meepo/Invoker special cases. ✅
- **Difficulty from the Dota 2 lobby** — `GetGameDifficulty()` (Easy…Unfair) drives bot human-factor and aggression. ✅

## ⚖️ Fair play (real conditions)

- **No artificial bonuses**: no GPM/XPM multipliers, no death bonuses, no starting-gold bonus, no artificial neutral grants. Bots play by the standard rules.
- **Neutral items** — acquired through normal gameplay.
- **Keyword chat** — `ParadoxCore/KeywordChat.lua`, 4 languages (en/ru/zh/ja), **no external services**. The ChatGPT backend was removed.

## 🎚️ Difficulty

Set via the **built-in Dota 2 lobby setting** (Bot Difficulty: Easy / Medium / Hard / Unfair). `ParadoxCore/Difficulty.lua` reads `GetGameDifficulty()` and scales reaction delay, mistake chance and aggression: Easy = more mistakes / slower reaction, Unfair = near-perfect but still human-like.

## 🆕 Bex & Bogg

New hero `npc_dota_hero_bex` (ranged INT, disabler/initiator/support). Data from the official Dota 2 datafeed (hero_id 150). **Madness** mechanic: attacks/abilities build Madness; at 100 the enemy attacks an ally. Abilities: Cosmic Horrors (Q), Eldritch Grasp (W), Shriek of Shuggoth (E), The Howling Mass (R). Build & logic in `bots/BotsLib/hero_bex.lua`. Matchups in `matchups_data.lua` are kit-derived heuristics (not official winrate stats).

## 🗣️ Personality & communication (new)

- **Kindness level 1–10** — each bot gets a stable level (`ParadoxCore/Persona.lua`) driving its tone: 1–3 toxic/profane, 4–7 normal, 8–10 polite.
- **Profanity + detection** — `ParadoxCore/Speech.lua`: lower kindness = more swearing; bots detect player profanity and respond accordingly. Disable via `Customize.Paradox.AllowProfanity=false` (and `Speech=false`).
- **Speech matches actions** — bots subtly comment their own actions (farm, push, roshan, lotus, gank) by context and kindness.
- **Team comms** — `ParadoxCore/Comms.lua`: bots **request ganks themselves** when they see a killable enemy; supports **TP to respond**. The team listens to player requests (`gank`, `help`, `!gank`).
- **Hints** — `!coach` / `!hints` toggles coaching (`ParadoxCore/Coach.lua`): allied bots analyze the situation and tell you what you're doing wrong and what to do at the current stage (last hits, BKB, wards, Roshan, high ground).
- **Jungle one-by-one** — `ParadoxCore/Jungle.lua`: a camp-claim registry so bots don't stack 4 on one camp.
- **Lotuses** — `mode_lotus_pool_generic.lua`: bots collect healing lotuses at low HP/MP.
- **Difficulty** — `ParadoxCore/Macro.lua`: Unfair bots are more aggressive/decisive; less group-roam, more push (`Push_Frequency=2`).

## ⚙️ Optimization

- `GetNearby*` radius clamped to 1600 + visibility guards (`global_overrides.lua`). ✅
- Throttling: `MinionThink` ≥0.3 s, `BuybackUsageThink` ≥2 s, `ShouldSkipBotThink`, 1 s idle checks. ✅
- Frame staggering (`FrameProcessTime`), global-state cache (0.5 s TTL). ✅
- `FindUnitsInRadius` — only 4 call sites (not per-tick). ✅
- FPS/leaks — verify in game: `cl_showfps 1`, a 60+ min match, vary `ThinkLess`.

## 📥 Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/QuasarHeartofOmega/Paradox-Dota-AI.git
   ```
2. Copy `bots/` into `<Steam>/steamapps/common/dota 2 beta/game/dota/scripts/vscripts/` or create a symlink.
3. Create a **Custom Lobby**, server **Local Host**, pick bot difficulty. Bots get the **.Paradox** suffix.

## 💬 Chat commands

| Command | Description |
| --- | --- |
| `!pos X` | Swap role with a bot |
| `!Xpos Y` | Reassign a bot's role |
| `!pick HERO` | Pick a hero for a bot |
| `!ban HERO` | Ban a hero |
| `!sp XX` / `!speak XX` | Bot language: en, zh, ru, ja |
| `!coach` / `!hints` | Toggle coach hints |
| `!gank [lane]` | Request a gank (bots/supports respond with TP) |

## 🎛️ Customization

| What | Where |
| --- | --- |
| Picks/bans/names/roles/language/trash talk | `bots/Customize/general.lua` |
| Per-hero settings | `bots/Customize/hero/` |
| Humanize / KeywordChat | `Customize.Paradox` in `general.lua` |
| ThinkLess (0–10) | `Customize/general.lua` |

## 📁 Structure

```text
bots/
├── hero_selection.lua           # Picks/bans, counterpicks, chat commands
├── bot_generic.lua              # Entry point
├── ability_item_usage_generic.lua  # Abilities/items/talents
├── item_purchase_generic.lua    # Adaptive purchasing
├── mode_*_generic.lua           # Behavior modes (+ humanize hooks)
├── BotsLib/                     # 129 hero builds (incl. Bex & Bogg)
├── FuncLib/                     # Core: general_utils, data, systems, hero
├── ParadoxCore/                 # Difficulty (lobby), Humanize, KeywordChat, Settings + matchup/name data
├── Customize/                   # User settings
├── ts_libs/                     # json, enums, dota data
└── disabled/                    # 3 disabled mode scripts
```

## 📄 License & attribution

MIT (`LICENSE`). Built on open community work: **BeginnerAI**, **Fretbots**, contributions by **ryndrb@** and others; Bex & Bogg data — **Valve** (dota2.com/bex). Full credits in `NOTICE`. Independent project, not affiliated with Valve Corporation.