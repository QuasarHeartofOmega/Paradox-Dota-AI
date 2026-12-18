[Русский](README.md) | [English](README.en.md)

# FuncLib — структура библиотеки ботов

```text
FuncLib/
├── func_utils.lua              Оркестратор — загружает модули general_utils, возвращает таблицу Fu
├── README.md
│
├── general_utils/              Базовые утилиты (15 модулей, 321 экспортируемая функция; 345 определений с локальными)
│   ├── unit_check.lua          15 — IsValid, IsSuspiciousIllusion, IsMeepoClone, CanBeAttacked
│   ├── hero_state.lua          31 — IsDisabled, IsTaunted, модификаторы, CanNotUseAction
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
├── data/                       Статические таблицы — без игровой логики
│   ├── buff.lua                Списки модификаторов/баффов
│   ├── chat_table.lua          Шаблоны ключевых слов и ответов для чата
│   ├── hero_names.lua          Внутренние имена героев → отображаемые (cn/en)
│   ├── hero_pos_weights.lua    Веса позиций героев
│   ├── hero_roles_map.lua      Соответствие герой → роль
│   ├── item_names.lua          Внутренние имена предметов → отображаемые (cn/en)
│   ├── matchups.lua            Данные матчапов героев
│   ├── site.lua                Точки карты, вард-споты, данные башен
│   ├── spell_list.lua          Данные способностей (веса)
│   ├── spell_prob_list.lua     Вероятности способностей
│   └── team_names.lua          Списки команд/ников ботов (defaultPostfix='Paradox')
│
├── systems/                    Ключевые системы — игровая логика
│   ├── cache.lua               Кэш глобальных состояний (TTL 0.5 с, eviction 10 с, автоочистка 30 с)
│   ├── chat.lua                Чат/коммуникация (реплики, отображение имён)
│   ├── custom_loader.lua       Загрузчик пользовательских настроек
│   ├── defend.lua              Оборона башен/базы
│   ├── global_overrides.lua    Переопределения Valve API (кламп радиусов 1600, guards видимости, NIL_ABILITY)
│   ├── item.lua                Система покупки/использования предметов
│   ├── item_strategy.lua       Стратегия билдов (контр-категории: magic/illusion/invisibility)
│   ├── localization.lua        Локализация (en/zh/ru/ja)
│   ├── push.lua                Логика пуша башен
│   ├── role.lua                Назначение ролей/позиций
│   ├── skill.lua               Билды скиллов и талантов
│   ├── utils.lua               Общие утилиты (FrameProcessTime, GetHumanPing, кэш-переменные)
│   ├── version.lua             Версия проекта (0.1.0)
│   ├── ward.lua                Установка вардов
│   └── override_generic/       Переопределения режимов
│       ├── mode_attack_generic.lua
│       └── mode_laning_generic.lua
│
└── hero/                       Герой-специфичные утилиты
    ├── captain_mode.lua        Пики/баны Captain's Mode
    ├── enemy_role_estimation.lua  Оценка ролей врага
    ├── hero_skill.lua          Использование способностей per-hero
    ├── hero_sub_units.lua      Управление саб-юнитами
    ├── minion.lua              Точка входа контроля минионов/саммонов (think-интервалы ×(1+ThinkLess))
    ├── morphling.lua           Логика Morphling
    ├── rubick.lua              Кража способностей Rubick
    ├── special_units.lua       Приоритетные цели (варды, големы и т.д.)
    ├── techies.lua             Логика мин Techies
    ├── minion_lib/             AI минионов per-hero
    └── rubick_hero/            Логика украденных способностей Rubick (21 герой)
```

## Использование

```lua
local Fu = require( GetScriptDirectory()..'/FuncLib/func_utils' )
Fu.IsValid(target)
Fu.GetHP(bot)
```

`func_utils.lua` создаёт таблицу `Fu`, загружает под-библиотеки из `data/` и `systems/`, затем каждый модуль `general_utils/`, наполняя `Fu` 321 экспортируемой функцией.

## Под-библиотеки Fu

| Поле | Источник |
| --- | --- |
| `Fu.Site` | `data/site.lua` |
| `Fu.Buff` | `data/buff.lua` |
| `Fu.Item` | `systems/item.lua` |
| `Fu.Role` | `systems/role.lua` |
| `Fu.Skill` | `systems/skill.lua` |
| `Fu.Chat` | `systems/chat.lua` |
| `Fu.Utils` | `systems/utils.lua` |
| `Fu.Customize` | `systems/custom_loader.lua` |

> Числа функций измерены подсчётом определений `function <module>.<Name>` в исходниках (аудит v0.1.0).
> v0.1.0: `global_overrides.lua` содержит fair-play хуки Paradox (задержка реакции, промахи, масштабирование сложности через `ParadoxCore/Difficulty`). Искусственные бонусы и GPT-чат удалены.
