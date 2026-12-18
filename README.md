[Русский](README.md) | [English](README.en.md)

<div align="center">

# 🌀 Paradox-Dota-AI

**Боты для Dota 2, которые играют как люди, а не как скрипты.**

[![Version](https://img.shields.io/badge/version-0.1.0-2ea44f)](bots/FuncLib/systems/version.lua)

Реализм • Динамическая адаптация • Оптимизация

</div>

---

> **Версия 0.1.0 — новый этап проекта.** Версия обнулена: проект проходит переработку, аудит и ребрендинг.

> Честно о базе: код развивается на основе открытых наработок сообщества (BeginnerAI, Fretbots) — это не «написано с нуля», а глубокая переработка существующей кодовой базы. Ниже — только проверяемые утверждения:каждая функция снабжена статусом аудита.

## 🧠 Три столпа

### 1. Реализм и непредсказуемость

- **Взвешенная рандомизация драфта** — оценка пиков через данные матчапов (`FretBots/matchups_data.lua`: `GetAdvantage`, `IsSynergy`, `IsCounter`), веса позиций (`FuncLib/data/hero_pos_weights.lua`), штрафы за «слабых» героев (linear/quad/exp) и случайные пороги `RandomInt`. ✅ реализовано
- **Случайность в поведении** — 124 вызова `RandomInt`, 10 `RandomFloat`, 22 `math.random` по коду: случайные билды (`Skill.GetRandomBuild`), тайминги чата, выбор реплик. ✅ реализовано
- **Задержка реакции «под человека»** — 🚧 не реализовано как отдельная система. Есть троттлинг think-циклов (см. ниже), но модели человеческой реакции/ошибок (промахи, забытые варды) в коде нет.

### 2. Динамическая адаптация

- **Контрпики и синергии** — `hero_selection.lua` скорит героев: `+sqrt(преимущество)`, синергия `+1.5`, контрпик `−0.5`, веса позиций. ✅ реализовано
- **Адаптивная закупка** — `FuncLib/systems/item_strategy.lua`: категории `magic_heavy`, `illusion_heavy`, `invisibility` + персональные контр-предметы (PA → MKB/Bloodthorn, Riki → Dust/Gem/Sentry); `item_purchase_generic.lua` динамически докупает Dust против невидимых. ✅ реализовано (правила, не ML)
- **Таланты** — per-hero таблицы t10/t15/t20/t25 (`Skill.GetTalentBuild`, спец-случаи Meepo/Invoker). ✅ реализовано; 🚧 выбор таланта не адаптируется под врагов (фиксированные таблицы + случайный выбор билда).
- **Сложность** — ⚠️ важно: сложность лобби (Easy…Unfair) в коде **не используется** (нет обращений к `GetGameDifficulty`/`BOT_DIFFICULTY`). Реальная сложность — пресеты FretBots 0–10 (`Customize.Fretbots.Default_Difficulty`, по умолчанию 2) + голосование в чате. Динамическая сложность FretBots корректирует GPM/статы ботов при отставании по убийствам. ✅ реализовано, но иначе, чем «выбор в лобби».

### 3. Оптимизация

- **Кламп радиусов** — все `GetNearby*` переопределены в `global_overrides.lua` с `math.min(radius,1600)` + проверки видимости. ✅
- **Троттлинг** — `MinionThink` ≥0.3 с + tier-интервалы ×(1+ThinkLess); `BuybackUsageThink` ≥2 с; `ShouldSkipBotThink` для мёртвых/иллюзий; `HandleIdleBotState` (проверка 1 раз/с). ✅
- **Разнесение по кадрам** — `FrameProcessTime=0.01` + стаггер по PlayerID (`SetFrameProcessTime`). ✅ (используется ограниченно)
- **Кэш** — `FuncLib/systems/cache.lua`: TTL 0.5 с для глобальных состояний, eviction через 10 с, автоочистка 30 с. 🚧 внедрён точечно (в основном `push.lua`, `utils.lua`, `combat.lua`); большая часть per-tick логики вызывает API напрямую.
- **`FindUnitsInRadius`** — всего 4 вызова во всём репозитории (только FretBots, не в per-tick логике ботов). ✅
- **FPS / отсутствие утечек** — 🔬 статически не проверяемо. Явных неограниченных структур не найдено, но нужны замеры в игре (см. ниже).

## 📊 Статус аудита v0.1.0

| Заявлено | Статус | Доказательство |
| --- | --- | --- |
| Взвешенная рандомизация | ✅ | hero_selection.lua, Skill.GetRandomBuild |
| Контрпики/синергии | ✅ | matchups_data.lua (173 КБ данных) |
| Адаптивная закупка | ✅ | item_strategy.lua, item_purchase_generic.lua |
| Задержка реакции/ошибки | 🚧 нет | поиск reaction/mistake — только комментарии |
| Сложность лобби Easy→Unfair | ⚠️ иначе | FretBots-пресеты 0–10 + голосование |
| «Без скрытых бонусов» | ⚠️ условно | базовый скрипт — да; FretBots/Buff — бонусы (opt-in, анонсируются) |
| Оптимизация API | ✅ частично | клампы 1600, троттлинг, кэш точечно |
| FPS/утечки | 🔬 | нужны замеры в игре |

## 🎚️ Сложность и бонусы (честно)

- **Базовый скрипт** (без FretBots/Buff): никаких бонусов к золоту/опыту/урону — боты играют на общих правилах.
- **FretBots** (опционально, запуск вручную через консоль, как Buff: `sv_cheats 1` → `script_reload_code bots/FretBots`; автозапуска в репозитории нет): пресет Standard даёт ботам множители GPM/XPM по ролям (1.2/1.1/1.0/0.9/0.9), death-бонусы (золото, броня, магрезист, уровни, статы, нейтралы), стартовое золото +100, нейтралы на тир выше. Всё анонсируется в чат и настраивается (`FretBots/SettingsDefault.lua`, `Customize.Fretbots`). Динамическая сложность повышает бонусы, когда люди впереди по убийствам.
- **Buff** (опционально, вручную, `sv_cheats 1`): GPM/XPM только корам + случайные нейтралы. См. `bots/Buff/README.md`.

> ⚠️ **Приватность GPT-чата:** при включённом FretBots и `Allow_AI_GPT_Response=true` (по умолчанию) текст вашего чата, ник, **SteamID** и сложность отправляются на сторонний сервер `chatgpt-with-dota2bot.onrender.com`. Отключается: `Customize.Allow_AI_GPT_Response=false` или `Allow_Trash_Talk=false`. Для полной независимости проекта этот внешний бэкенд стоит заменить или отключить.

## 📥 Установка

1. Клонируйте репозиторий:
   ```bash
   git clone https://github.com/QuasarHeartofOmega/Paradox-Dota-AI.git
   ```
2. Скопируйте `bots/` в `<Steam>/steamapps/common/dota 2 beta/game/dota/scripts/vscripts/` или создайте симлинк:
   **Windows (cmd от администратора):**
   ```cmd
   mklink /D "C:\Program Files (x86)\Steam\steamapps\common\dota 2 beta\game\dota\scripts\vscripts\bots" "C:\path\to\Paradox-Dota-AI\bots"
   ```
   **Linux/macOS:**
   ```bash
   ln -s /path/to/Paradox-Dota-AI/bots ~/.steam/steam/steamapps/common/dota\ 2\ beta/game/dota/scripts/vscripts/bots
   ```
3. Создайте **Custom Lobby**, сервер **Local Host**. Боты получают суффикс **.Paradox** (`team_names.lua: defaultPostfix='Paradox'`).

## 💬 Команды в чате

| Команда | Описание |
| --- | --- |
| `!pos X` | Поменяться ролью с ботом (`!pos 2` — забрать мид) |
| `!Xpos Y` | Переназначить роль бота (`!3pos 5`) |
| `!pick HERO` | Пикнуть героя боту (`/all !pick sniper` — врагам) |
| `!ban HERO` | Забанить героя |
| `!sp XX` / `!speak XX` | Язык ботов: en, zh, ru, ja |

Пакетные команды: `!pick io; !ban sniper`. При совпадении коротких имён используйте `npc_dota_hero_...`.

## 🎛️ Кастомизация

| Что | Где |
| --- | --- |
| Пики, баны, имена, роли, язык, трэш-ток, GPT | `bots/Customize/general.lua` |
| Настройки героя | `bots/Customize/hero/` |
| Пресеты FretBots | `bots/FretBots/SettingsDefault.lua` |
| ThinkLess (0–10, по умолч. 1) | `Customize/general.lua` — увеличивает интервалы think минионов и разнесение кадров; на FPS влияет ограниченно (см. комментарий в файле) |

Чтобы настройки не затирались, копируйте `Customize` в `.../vscripts/game/Customize`.

## 📁 Структура

```text
bots/
├── hero_selection.lua           # Пики/баны, контрпики, чат-команды
├── bot_generic.lua              # Точка входа (загрузка билда героя, MinionThink)
├── ability_item_usage_generic.lua  # Способности/предметы/таланты (168 КБ)
├── item_purchase_generic.lua    # Закупка (адаптивная)
├── mode_*_generic.lua           # Режимы поведения
├── BotsLib/                     # 128 файлов билдов героев
├── FuncLib/                     # Ядро: 15 модулей general_utils (321 экспортируемая функция, 345 определений с локальными), data/, systems/, hero/
├── FretBots/                    # Опциональный режим: динамическая сложность, бонусы, нейтралы, озвучка, GPT-чат
├── Buff/                        # Опциональный режим: GPM/XPM корам (sv_cheats)
├── Customize/                   # Пользовательские настройки
├── ts_libs/                     # json, http, enums
└── disabled/                    # 3 отключённых mode-скрипта
```

## 🔬 Как проверить FPS/утечки самостоятельно

1. Local Host лобби, `cl_showfps 1` (или монитор FPS оверлеем).
2. Сравните: ванильные боты → Paradox без FretBots → Paradox + FretBots.
3. Длинный матч 60+ минут: следите за трендом FPS и памятью процесса dota2.
4. Меняйте `Customize.ThinkLess` (0…10) и сравнивайте.

## 📄 Лицензия и атрибуция

MIT (файл `LICENSE`). Проект основан на открытых разработках сообщества: **BeginnerAI**, **Fretbots**, вклад ryndrb@ и других (см. `bots/Buff/README.md`). Независимая разработка, не связана с Valve Corporation. Dota 2 — торговая марка Valve Corporation.