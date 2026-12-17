# Paradox Dota AI

Пользовательские бот-скрипты для Dota 2. Форк [Open Hyper AI (OHA)](https://github.com/forest0xia/dota2bot-OpenHyperAI) — версия скриптов **0.7.41** (патч 7.41), режим FretBots **0.7.39**.

Боты играют по-настоящему: стоят линии, гангают, пушат и защищают вышки, фармят лес, берут Рошана, ставят варды, используют активные предметы и общаются в чате. Поддерживается 127 героев, включая Largo, Kez, Ringmaster, Invoker, Techies, Meepo и Lone Druid.

## Возможности

- **Полноценная игра** — лайнинг, ротации, пуш, деф, фарм, Рошан, аутпосты, руны, варды
- **FretBots** — динамическая сложность: боты получают бонусы, масштабируемые под уровень игры, плюс нейтральные предметы и AI-чат
- **Роли 1–5** — детерминированное распределение по линиям, свап ролями через чат
- **10+ режимов игры** — All Pick, Turbo, All Random, Captain's Mode, 1v1 mid, ARDM и другие
- **Локализация** — en / zh / ru / ja (`Customize.Localization = "ru"`)
- **Кастомизация** — пики, баны, имена, роли, сборки предметов и скиллов per-hero

## Установка

### Вариант 1 — Steam Workshop (оригинальный OHA)

1. Подпишитесь на [Open Hyper AI в Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3246316298) и дождитесь загрузки.
2. Запустите `Install-to-vscript/quick-install-oha.bat` (Windows) или соответствующий `.sh` (macOS/Linux) из папки Workshop — подробности в [Install-to-vscript/README.md](bots/Install-to-vscript/README.md).
3. Создайте **Custom Lobby**, сервер — **Local Host**. Установленные боты имеют суффикс **«.OHA»** в имени.

### Вариант 2 — вручную из этого репозитория

1. Клонируйте репозиторий (или скачайте ZIP):
   ```bash
   git clone https://github.com/QuasarHeartofOmega/Paradox-Dota-AI.git
   ```
2. Скопируйте папку `bots/` в `<Steam>/steamapps/common/dota 2 beta/game/dota/scripts/vscripts/` — либо создайте символическую ссылку, чтобы обновления из git подхватывались автоматически:

   **Windows** (cmd от администратора):
   ```cmd
   mklink /D "C:\Program Files (x86)\Steam\steamapps\common\dota 2 beta\game\dota\scripts\vscripts\bots" "C:\path\to\Paradox-Dota-AI\bots"
   ```
   **Linux / macOS:**
   ```bash
   ln -s /path/to/Paradox-Dota-AI/bots ~/.steam/steam/steamapps/common/dota\ 2\ beta/game/dota/scripts/vscripts/bots
   ```
   Если папка `bots` уже существует — переименуйте или удалите её перед созданием ссылки.
3. Создайте **Custom Lobby** с сервером **Local Host** и запустите игру.

## Команды в чате

| Команда | Описание |
| --- | --- |
| `!pos X` | Поменяться ролью с ботом (`!pos 2` — забрать мид) |
| `!Xpos Y` | Переназначить роль бота (`!3pos 5` — третий бот играет pos 5) |
| `!pick HERO` | Пикнуть героя боту (`/all !pick sniper` — вражеской команде) |
| `!ban HERO` | Забанить героя |
| `!sp XX` | Язык ботов: `en`, `zh`, `ru`, `ja` |

Используйте [внутренние имена героев](https://github.com/forest0xia/dota2bot-OpenHyperAI/discussions/71), если короткие имена совпадают. Пакетные команды работают: `!pick io; !ban sniper`.

## Кастомизация

| Что | Где |
| --- | --- |
| Общие настройки (пики, баны, имена, роли, язык) | [bots/Customize/general.lua](bots/Customize/general.lua) |
| Настройки конкретного героя (предметы, скиллы) | [bots/Customize/hero/](bots/Customize/hero/) |
| Сложность FretBots | [bots/FretBots/SettingsDefault.lua](bots/FretBots/SettingsDefault.lua) |

Чтобы настройки не затирались обновлениями Workshop, скопируйте папку `Customize` в `<Steam>/steamapps/common/dota 2 beta/game/dota/scripts/vscripts/game/Customize` и правьте её там.

## Структура репозитория

```
bots/                            Всё содержимое папки vscripts/bots
├── hero_selection.lua           Пики и баны героев
├── bot_generic.lua              Точка входа каждого бота
├── ability_item_usage_generic.lua  Использование способностей и предметов
├── item_purchase_generic.lua    Закупка предметов
├── mode_*_generic.lua           Режимы поведения (лайн, фарм, пуш, деф, роам, ...)
├── BotsLib/                     Сборки и логика способностей per-hero (128 файлов)
├── FuncLib/                     Ядро: утилиты, данные, системы (см. FuncLib/README.md)
│   ├── general_utils/           ~305 вспомогательных функций
│   ├── data/                    Статические таблицы (герои, предметы, матчапы, точки карты)
│   ├── systems/                 Роли, скиллы, предметы, варды, чат, локализация
│   └── hero/                    Особые герои (Rubick, Morphling, Techies, минионы)
├── FretBots/                    Динамическая сложность, нейтралки, события, озвучка
├── Buff/                        Бонусы опыта/золота (см. Buff/README.md)
├── Customize/                   Пользовательские настройки
├── Install-to-vscript/          Скрипты быстрой установки из Workshop
├── ts_libs/                     Вспомогательные библиотеки (json, http, enums)
└── disabled/                    Отключённые mode-скрипты (см. disabled/README.md)
```

## Отключённые режимы

Три mode-скрипта, которые автор держит выключенными, лежат в [bots/disabled/](bots/disabled/) без префикса `--`. Как их включить — описано в README этой папки.

## Благодарности и лицензия

- Оригинальный проект: [forest0xia/dota2bot-OpenHyperAI](https://github.com/forest0xia/dota2bot-OpenHyperAI) © 2024 Mingyou Xia, лицензия **MIT** (см. [LICENSE](LICENSE))
- [Steam Workshop OHA](https://steamcommunity.com/sharedfiles/filedetails/?id=3246316298) и [гайды/обсуждения](https://github.com/forest0xia/dota2bot-OpenHyperAI/discussions)
- Режим FretBots и AI-чатбот входят в экосистему OHA

Этот форк распространяется под той же лицензией MIT с сохранением оригинального копирайта.
