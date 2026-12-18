[Русский](README.md) | [English](README.en.md)

<div align="center">

# 🌀 Paradox-Dota-AI

**Боты для Dota 2, которые играют как люди, а не как скрипты.**

[![Version](https://img.shields.io/badge/version-0.1.0-2ea44f)](bots/FuncLib/systems/version.lua)

Реализм • Динамическая адаптация • Честная игра • Оптимизация

</div>

---

> **Версия 0.1.0.** Новые системы (Difficulty, Humanize, KeywordChat, Bex) написаны с нуля. Ядро — глубокая переработка открытых разработок сообщества с сохранением атрибуции (см. `NOTICE`). Искусственные бонусы ботам и внешний ChatGPT-чат **удалены**.

## 🧠 Реализм и непредсказуемость

- **Взвешенная рандомизация драфта** — скоринг пиков по матчапам (`ParadoxCore/matchups_data.lua`), веса позиций, штрафы «слабых» героев, случайные пороги `RandomInt`. ✅
- **Задержка реакции** — `ParadoxCore/Humanize.lua`: бот кастует не чаще, чем раз в human reaction delay (0.05–0.33 с, растёт на низкой сложности). ✅
- **Промахи** — смещение точки каста (`AimOffset`), на Unfair почти нулевое. ✅
- **Ошибки** — «забытые варды» (`mode_ward`) и случайные заходы под башню (`mode_retreat`). ✅
- **Случайность поведения** — случайные билды (`Skill.GetRandomBuild`), тайминги и реплики. ✅

## 📊 Динамическая адаптация

- **Контрпики и синергии** — `hero_selection.lua` + `matchups_data.lua` (`GetAdvantage/IsSynergy/IsCounter`). ✅
- **Адаптивная закупка** — `item_strategy.lua` (контр-категории magic/illusion/invisibility + персональные контры), динамический Dust против невидимых. ✅
- **Таланты** — per-hero таблицы t10/t15/t20/t25, спец-случаи Meepo/Invoker. ✅
- **Сложность из лобби Dota 2** — `GetGameDifficulty()` (Easy…Unfair) управляет «человечностью» и агрессией ботов. ✅

## ⚖️ Честная игра (реальные условия)

- **Никаких искусственных бонусов**: ни GPM/XPM-множителей, ни death-бонусов, ни стартового золота, ни искусственной выдачи нейтралов. Боты играют по общим правилам.
- **Нейтральные предметы** — обычным игровым путём.
- **Чат по ключевым словам** — `ParadoxCore/KeywordChat.lua`, 4 языка (en/ru/zh/ja), **без внешних сервисов**. Внешний ChatGPT-бэкенд удалён.

## 🎚️ Сложность

Выбирается **встроенной настройкой лобби Dota 2** (Bot Difficulty: Easy / Medium / Hard / Unfair). `ParadoxCore/Difficulty.lua` читает `GetGameDifficulty()` и масштабирует задержку реакции, chance ошибок и агрессию: Easy — больше ошибок и slower reaction, Unfair — почти идеально, но всё ещё «по-человечески».

## 🆕 Bex & Bogg

Новый герой `npc_dota_hero_bex` (дальний INT, disabler/initiator/support). Данные — официальный datafeed Dota 2 (hero_id 150). Механика **Madness**: атаки/способности накапливают Madness; на 100 враг атакует союзника. Способности: Cosmic Horrors (Q), Eldritch Grasp (W), Shriek of Shuggoth (E), The Howling Mass (R). Билд и логика — `bots/BotsLib/hero_bex.lua`. Контрпики в `matchups_data.lua` — эвристика по киту (не официальная winrate-статистика).

## 🗣️ Личность и общение (новое)

- **Уровень доброты 1–10** — каждому боту стабильно назначается уровень (`ParadoxCore/Persona.lua`). От него зависит тон реплик: 1–3 — токсичные/матерные, 4–7 — обычные, 8–10 — вежливые.
- **Маты и их детект** — `ParadoxCore/Speech.lua`: боты матерятся тем чаще, чем ниже доброта; распознают мат в сообщениях игрока и отвечают соответственно. Отключается: `Customize.Paradox.AllowProfanity=false` (и `Speech=false`).
- **Речь по делу** — боты тонко комментируют свои действия (фарм, пуш, рошан, лотус, ганг) в зависимости от контекста и доброты.
- **Командное общение** — `ParadoxCore/Comms.lua`: боты **сами просят ганг**, когда видят добиваемого врага; саппорты **отвечают ТП** на просьбу. Команда слушает просьбы игрока (`ганг`, `help`, `!gank`).
- **Подсказки** — `!coach` / `!hints` включает режим тренера (`ParadoxCore/Coach.lua`): союзные боты анализируют ситуацию и подсказывают, что ты делаешь не так и что делать на текущем этапе (ластхиты, BKB, варды, Рошан, хайграунд).
- **Лес по одному** — `ParadoxCore/Jungle.lua`: реестр «занятых» кемпов, чтобы боты не били один кемп вчетвером.
- **Лотусы** — `mode_lotus_pool_generic.lua`: боты собирают лечащие лотусы при низком HP/MP.
- **Сложность** — `ParadoxCore/Macro.lua`: на Unfair боты агрессивнее и решительнее; меньше группового роума, больше пуша (`Push_Frequency=2`).

## ⚙️ Оптимизация

- Кламп радиусов `GetNearby*` до 1600 + проверки видимости (`global_overrides.lua`). ✅
- Троттлинг: `MinionThink` ≥0.3 с, `BuybackUsageThink` ≥2 с, `ShouldSkipBotThink`, idle-чек 1 раз/с. ✅
- Разнесение по кадрам (`FrameProcessTime`), кэш глобальных состояний (TTL 0.5 с). ✅
- `FindUnitsInRadius` — всего 4 вызова (не в per-tick логике). ✅
- FPS/утечки — проверяйте в игре: `cl_showfps 1`, длинный матч 60+ мин, варьирование `ThinkLess`.

## 📥 Установка

1. Клонируйте репозиторий:
   ```bash
   git clone https://github.com/QuasarHeartofOmega/Paradox-Dota-AI.git
   ```
2. Скопируйте `bots/` в `<Steam>/steamapps/common/dota 2 beta/game/dota/scripts/vscripts/` или создайте симлинк.
3. Создайте **Custom Lobby**, сервер **Local Host**, выберите сложность ботов. Суффикс **.Paradox**.

## 💬 Команды в чате

| Команда | Описание |
| --- | --- |
| `!pos X` | Поменяться ролью с ботом |
| `!Xpos Y` | Переназначить роль бота |
| `!pick HERO` | Пикнуть героя боту |
| `!ban HERO` | Забанить героя |
| `!sp XX` / `!speak XX` | Язык ботов: en, zh, ru, ja |
| `!coach` / `!hints` | Вкл/выкл подсказки тренера |
| `!gank [lane]` | Запросить ганг (боты/саппорты ответят ТП) |

## 🎛️ Кастомизация

| Что | Где |
| --- | --- |
| Пики/баны/имена/роли/язык/трэш-ток | `bots/Customize/general.lua` |
| Настройки героя | `bots/Customize/hero/` |
| Humanize / KeywordChat | `Customize.Paradox` в `general.lua` |
| ThinkLess (0–10) | `Customize/general.lua` |

## 📁 Структура

```text
bots/
├── hero_selection.lua           # Пики/баны, контрпики, чат-команды
├── bot_generic.lua              # Точка входа
├── ability_item_usage_generic.lua  # Способности/предметы/таланты
├── item_purchase_generic.lua    # Адаптивная закупка
├── mode_*_generic.lua           # Режимы поведения (+ humanize-хуки)
├── BotsLib/                     # 129 билдов героев (включая Bex & Bogg)
├── FuncLib/                     # Ядро: general_utils, data, systems, hero
├── ParadoxCore/                 # Difficulty (лобби), Humanize, KeywordChat, Settings + данные матчапов/имён
├── Customize/                   # Пользовательские настройки
├── ts_libs/                     # json, enums, dota-данные
└── disabled/                    # 3 отключённых mode-скрипта
```

## 📄 Лицензия и атрибуция

MIT (`LICENSE`). Основано на открытых разработках сообщества: **BeginnerAI**, **Fretbots**, вклад **ryndrb@** и других; данные Bex & Bogg — **Valve** (dota2.com/bex). Полные кредиты — в `NOTICE`. Независимая разработка, не связана с Valve Corporation.