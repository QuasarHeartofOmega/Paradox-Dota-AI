[Русский](README.md) | [English](README.en.md)

# FuncLib — Bot Library Structure

```text
FuncLib/
├── func_utils.lua              Orchestrator — loads all general_utils modules, returns Fu table
├── README.md
│
├── general_utils/              Core utility functions (15 modules, 321 exported functions; 345 definitions incl. locals)
│   ├── unit_check.lua          15 — IsValid, IsSuspiciousIllusion, IsMeepoClone, CanBeAttacked
│   ├── hero_state.lua          31 — IsDisabled, IsTaunted, modifiers, CanNotUseAction
│   ├── math_helper.lua         13 — GetHP, GetMP, ToNearest500, CombineTwoTable
│   ├── combat.lua              30 — WillKillTarget, WeAreStronger, GetArmorReducers
│   ├── targeting.lua           16 — GetProperTarget, GetAttackableWeakestUnit
│   ├── positioning.lua         31 — GetCastLocation, VectorTowards, IsHeroBetweenMe*
│   ├── team_info.lua           47 — GetNearbyHeroes, GetEnemyList, GetAlliesNearLoc
│   ├── bot_mode.lua            15 — IsRetreating, IsPushing, IsInTeamFight
│   ├── item_ability.lua        34 — HasItem, CanCastAbility, SetQueueToInvisible
│   ├── map_info.lua            32 — GetTeamFountain, GetEnemyFountain, IsRoshanAlive, CheckTimeOfDay
│   ├── lane_strategy.lua        6 — GetMostPushLaneDesire, GetDefendLaneDesire
│   ├── projectile.lua          12 — IsProjectileIncoming, DidEnemyCastAbility
│   ├── hero_info.lua           24 — GetPosition, IsCore, GetClosestAlly, GetHumanPing
│   ├── special_units.lua        7 — GetSpecialUnits, GetTechiesMines
│   └── init_debug.lua           8 — SetUserHeroInit, CheckBotIdleState, ModeAnnounce
│
├── data/                       Static data tables — no game logic
│   ├── buff.lua                Modifier/buff name lists
│   ├── chat_table.lua          Chat reply keyword/response templates
│   ├── hero_names.lua          Hero internal name → display name mapping (cn/en)
│   ├── hero_pos_weights.lua    Hero position weight data
│   ├── hero_roles_map.lua      Hero-to-role mapping
│   ├── item_names.lua          Item internal name → display name mapping (cn/en)
│   ├── matchups.lua            Hero matchup data
│   ├── site.lua                Map locations, ward spots, tower data
│   ├── spell_list.lua          Spell/ability data tables (weights)
│   ├── spell_prob_list.lua     Spell probability data
│   └── team_names.lua          Bot team/name lists (defaultPostfix='Paradox')
│
├── systems/                    Core bot systems — game logic modules
│   ├── cache.lua               Global state caching (0.5s TTL, 10s eviction, 30s auto-cleanup)
│   ├── chat.lua                Chat/communication system (replies, name display)
│   ├── custom_loader.lua       User customization loader
│   ├── defend.lua              Tower/base defense logic
│   ├── global_overrides.lua    Valve API overrides (1600 radius clamps, visibility guards, NIL_ABILITY)
│   ├── item.lua                Item purchase/usage system
│   ├── item_strategy.lua       Advanced item build strategy (counter categories: magic/illusion/invisibility)
│   ├── localization.lua        Multi-language support (en/zh/ru/ja)
│   ├── push.lua                Tower push logic
│   ├── role.lua                Role/position assignment
│   ├── skill.lua               Skill/ability & talent build system
│   ├── utils.lua               Shared utilities (FrameProcessTime, GetHumanPing, cached vars)
│   ├── version.lua             Version info (0.1.0)
│   ├── ward.lua                Ward placement logic
│   └── override_generic/       Mode override scripts
│       ├── mode_attack_generic.lua
│       └── mode_laning_generic.lua
│
└── hero/                       Hero-specific utilities
    ├── captain_mode.lua        Captain's mode pick/ban logic
    ├── enemy_role_estimation.lua  Enemy role detection
    ├── hero_skill.lua          Per-hero skill usage
    ├── hero_sub_units.lua      Hero sub-unit management
    ├── minion.lua              Minion/summon control entry point (think intervals ×(1+ThinkLess))
    ├── morphling.lua           Morphling-specific logic
    ├── rubick.lua              Rubick spell steal logic
    ├── special_units.lua       Special unit targeting (wards, golems, etc.)
    ├── techies.lua             Techies mine logic
    ├── minion_lib/             Per-hero minion AI
    └── rubick_hero/            Per-hero Rubick stolen spell logic (21 heroes)
```

## Usage

```lua
local Fu = require( GetScriptDirectory()..'/FuncLib/func_utils' )
Fu.IsValid(target)
Fu.GetHP(bot)
```

`func_utils.lua` creates the `Fu` table, loads sub-libraries from `data/` and `systems/`, then loads each module from `general_utils/`, populating `Fu` with 321 exported functions.

## Sub-libraries on Fu

| Field | Source |
| --- | --- |
| `Fu.Site` | `data/site.lua` |
| `Fu.Buff` | `data/buff.lua` |
| `Fu.Item` | `systems/item.lua` |
| `Fu.Role` | `systems/role.lua` |
| `Fu.Skill` | `systems/skill.lua` |
| `Fu.Chat` | `systems/chat.lua` |
| `Fu.Utils` | `systems/utils.lua` |
| `Fu.Customize` | `systems/custom_loader.lua` |

> Function counts measured by counting `function <module>.<Name>` definitions in the sources (v0.1.0 audit).
> v0.1.0: `global_overrides.lua` includes Paradox fair-play hooks (reaction delay, aim jitter, difficulty scaling via `ParadoxCore/Difficulty`). Artificial bonuses and GPT chat were removed.
