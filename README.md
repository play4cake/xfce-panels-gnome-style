<p align="center"><img src="docs/banner.png" alt="xfce-panels-gnome-style" width="100%"></p>

<p align="center"><a href="#english">🇬🇧 English</a> · <a href="#russian">🇷🇺 Русский</a></p>

<p align="center">
  <a href="https://github.com/play4cake/xfce-panels-gnome-style/releases"><img src="https://img.shields.io/github/v/release/play4cake/xfce-panels-gnome-style?style=flat-square&amp;labelColor=1f2335&amp;color=ff9e64" alt="Release"></a>
  <a href="https://github.com/play4cake/xfce-panels-gnome-style/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/play4cake/xfce-panels-gnome-style/ci.yml?branch=main&amp;label=CI&amp;style=flat-square&amp;labelColor=1f2335" alt="CI"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/play4cake/xfce-panels-gnome-style?style=flat-square&amp;labelColor=1f2335&amp;color=737aa2" alt="License: MIT"></a>
  <img src="docs/badges/xfce.svg" alt="Xfce 4.20">
  <img src="docs/badges/mx-linux.svg" alt="MX Linux 25.3">
  <img src="docs/badges/debian.svg" alt="Debian 13">
  <img src="docs/badges/tokyo-night.svg" alt="Tokyo Night">
  <img src="docs/badges/bash.svg" alt="bash 5+">
</p>

<a id="contents"></a>

## 📖 Contents · Содержание

| 🇬🇧 English | 🇷🇺 Русский |
| --- | --- |
| [🖥️ xfce-panels-gnome-style](#english) | [🖥️ xfce-panels-gnome-style](#russian) |
| [✨ What you get](#en-what-you-get) | [✨ Что получится](#ru-what-you-get) |
| [👀 Preview](#en-preview) | [👀 Как выглядит](#ru-preview) |
| [📦 Packages](#en-packages) | [📦 Пакеты](#ru-packages) |
| [🚀 Install](#en-install) | [🚀 Установка](#ru-install) |
| [🎨 GTK theme](#en-theme) | [🎨 Тема GTK](#ru-theme) |
| [⚙️ Settings](#en-settings) | [⚙️ Настройки](#ru-settings) |
| [📁 What is in the repo](#en-layout) | [📁 Что в репозитории](#ru-layout) |
| [🔒 Safety](#en-safety) | [🔒 Безопасность](#ru-safety) |
| [❓ Problems](#en-problems) | [❓ Если что-то не так](#ru-problems) |
| [📄 License](#en-license) | [📄 Лицензия](#ru-license) |

<a id="english"></a>

# 🖥️ xfce-panels-gnome-style

The config files that turn a plain Xfce panel into a **GNOME-like** one: a thin top bar with a workspace pill, live system monitoring, a centred clock with weather, and a full-width transparent dock. Colours are **Tokyo Night** with an orange accent.

This repo is **just the settings, as they are**: no packages and no theme sources inside. One script copies the configs and can take them off again. Another script (optional) fetches the packages and the theme for you.

<p align="center"><img src="docs/preview-panel.png" alt="The top panel" width="100%"></p>

<a id="en-what-you-get"></a>
## ✨ What you get

| Part | What it is |
|---|---|
| 🟧 **Workspace pill** | the current desktop is a long orange bar, the others are dots; click opens all applications |
| 📊 **Vitals** | CPU %, RAM, GPU %, CPU/GPU temperature, free disk space; click opens the task manager. The CPU temperature comes from the `k10temp` driver (AMD), the GPU numbers from `nvidia-smi` (NVIDIA); on other hardware you see `?` there |
| 🕒 **Clock + weather** | date and time with seconds exactly in the middle of the screen; temperature and condition next to it |
| 🌐 **Network and uptime** | download / upload speed and time since boot |
| 🔲 **App grid** | a Whisker menu that opens centred on the screen, like GNOME's overview |
| ⚓ **Dock** | Plank, full width, transparent, with a "Show Applications" button |
| 🎨 **Colours** | Tokyo Night for the terminal and VS Code, the GTK theme and Papirus-Dark icons |

The numbers do not make the clock jump: digits are padded to a fixed width (figure space, Ubuntu Mono, Pango-measured weather text).

<a id="en-preview"></a>
## 👀 Preview

Monitoring items and what their tooltips say:

<p align="center"><img src="docs/preview-monitoring.png" alt="Monitoring" width="100%"></p>

Which script draws what, how often and from where:

<p align="center"><img src="docs/panel-scripts.png" alt="Table of the panel scripts: ws.sh, vitals.sh, net.sh, uptime.sh, weather.sh and the spacers, with the interval, the data source, the click and the tooltip" width="100%"></p>

Presets and colours:

<p align="center"><img src="docs/preview-presets.png" alt="Presets" width="100%"></p>

> The images are drawn from the real layout and palette of the configs, they are not screenshots.

<a id="en-packages"></a>
## 📦 Packages

The configs come from a working desktop with **MX Linux 25.3 (Debian 13, Xfce 4.20, X11)**. `apply.sh` itself is tested only in CI with stub tools, not on a live system yet. The package list is in [`packages.txt`](packages.txt); `./apply.sh check` tells you what is missing.

| Package | Why |
|---|---|
| `xfce4-panel-profiles` | loads the panel layout |
| `xfce4-genmon-plugin` | the script-driven panel items |
| `xfce4-weather-plugin`, `xfce4-whiskermenu-plugin`, `xfce4-pulseaudio-plugin`, `xfce4-notifyd`, `xfce4-xkb-plugin` | other panel items |
| `xfce4-taskmanager`, `xfce4-terminal` | opened from the vitals / coloured by the repo |
| `plank` | the dock |
| `xdotool`, `dconf-cli` | workspaces, screen size, dock settings |
| `python3`, `python3-gi`, `gir1.2-pango-1.0` | the weather text |
| `fonts-ubuntu`, `fonts-font-awesome`, `papirus-icon-theme` | fonts and icons |
| `git`, `sassc`, `gtk2-engines-murrine` | only to build the GTK theme |

Other Debian-family systems with Xfce (Debian, Xubuntu) should work the same, but nobody has checked it.

<a id="en-install"></a>
## 🚀 Install

You need an Xfce session. Only step 1 needs `sudo`, steps 2 and 3 run as your own user.

Get the repository:

```sh
git clone https://github.com/play4cake/xfce-panels-gnome-style.git
cd xfce-panels-gnome-style
```

**1.** Install the packages and the GTK theme. This step downloads them, so it needs the internet:

```sh
sudo ./install-deps.sh
```

**2.** See what is installed and what is applied:

```sh
./apply.sh check
```

**3.** Copy the configs and set the values:

```sh
./apply.sh apply
```

Options of `install-deps.sh`:

```sh
sudo ./install-deps.sh --dry-run
sudo ./install-deps.sh --no-theme
```

- `--dry-run`: only show what would be installed.
- `--no-theme`: packages only.

Options of `apply.sh`:

```sh
./apply.sh apply --dry-run
./apply.sh apply --only panel,dock
./apply.sh apply --dock author
```

- `--dry-run`: only show what would be done.
- `--only panel,dock`: only some modules.
- `--dock author`: the author's launchers instead of the minimal set.

Put everything back as it was:

```sh
./apply.sh restore
```

Modules: `gpanel` `panel` `dock` `terminal` `theme` `vscode`. Everything the script replaces is first saved to `~/.local/state/xfce-panels-gnome-style/`, `restore` takes it from there.

<p align="center"><img src="docs/how-apply-works.png" alt="How it works: install-deps.sh gets packages and the theme, apply.sh runs the six modules, the state before the first apply is saved, restore puts it back" width="100%"></p>

<p align="center"><img src="docs/terminal-apply.svg" alt="Terminal (drawing): apply.sh apply goes through the modules gpanel, panel, dock, terminal, theme and vscode; check then reports ok" width="90%"></p>

<p align="center"><img src="docs/terminal-restore.svg" alt="Terminal (drawing): install-deps.sh --dry-run, the author dock preset, apply.sh restore" width="90%"><br><sub>The terminals are examples put together from the messages of the scripts, the home folder is shortened to <code>~</code></sub></p>

<a id="en-theme"></a>
## 🎨 GTK theme

The theme is **not** in this repo (it is GPL-3.0 and somebody else's). `install-deps.sh` builds `Tokyonight-Orange-Dark` from [Fausto-Korpsvart/Tokyonight-GTK-Theme](https://github.com/Fausto-Korpsvart/Tokyonight-GTK-Theme) at the pinned commit `6c340e05`, so the result is the same every time. By hand:

```sh
git clone https://github.com/Fausto-Korpsvart/Tokyonight-GTK-Theme.git && cd Tokyonight-GTK-Theme
git checkout 6c340e058e84c1975a038a8e5d1e384477225dc0
cd themes && sudo ./install.sh -d /usr/share/themes -t orange -c dark
```

It ends with an error about `xfce4-panel -r` when there is no display; the theme is already built by then.
Without the theme, `apply.sh` skips the `theme` module and leaves your look alone. For VS Code also install the extension `enkia.tokyo-night` (`install-deps.sh --vscode` does it).

<a id="en-settings"></a>
## ⚙️ Settings

- **Screen width.** The layout is tuned for a **2560 px** wide screen (21:9). The panel centre is taken from your screen width. On other widths the clock is still on the panel but the margins need a tweak: `config/gpanel/spacer.sh` (spaces before the clock block, 3 px each), `edge.sh` and `edge-right.sh` (side margins).
- **Weather place.** The default is Berlin. Right-click the weather item → Properties → Location. The tooltip takes the place name from there.
- **Language of the tooltips.** Russian when the session locale is `ru_*`, English otherwise.
- **Dock launchers.** Copy a folder from `presets/`, edit `dock-items.txt` and the `*.dockitem` files, apply with `--dock /path/to/folder`. Names starting with `local-` in `presets/` are git-ignored.
- **Accent colour.** `#ff9e64` is used in `config/gpanel/ws.sh`, `net.sh`, `config/terminal/` and `config/vscode/`.
- **Clock position.** The clock stays in the exact centre only while everything on the panel keeps a constant width; that is why the scripts pad their numbers.

<a id="en-layout"></a>
## 📁 What is in the repo

```
apply.sh            copies the configs / checks / restores (no root, no downloads)
install-deps.sh     apt packages + GTK theme (root, downloads)
packages.txt        the package list
config/gpanel/      the genmon scripts (bash + weather.py)
config/panel/       panel layout as text (config.txt + genmon-*.rc)
config/plank/       dock theme and settings
config/terminal/    xfce4-terminal colours
config/vscode/      VS Code colour keys
config/gtk-3.0/     CSS fix for the Whisker menu on NVIDIA + xfwm4
config/applications/  the "Show Applications" entry
presets/            dock launcher sets (minimal, author)
tests/  tools/      tests with stub tools, secrets audit, image generator
```

<a id="en-safety"></a>
## 🔒 Safety

- `apply.sh` refuses to run as root, writes only inside your home folder and never touches the network.
- `install-deps.sh` is the only script that downloads: apt packages and one git fetch of the pinned theme commit from GitHub.
- No tokens, passwords, keys, addresses or personal places are in the repo. `tools/audit.sh` scans for them and runs in CI on every change.
- Weather is read from the Xfce weather plugin's own cache; the scripts make no network calls.
- **Please read a script before you run it with `sudo`.** They are short.

<a id="en-problems"></a>
## ❓ Problems

| What | Why / what to do |
|---|---|
| The panel did not change | run `./apply.sh apply` from a terminal **inside** the Xfce session (it needs the session's D-Bus), not over SSH |
| The clock is not centred | the screen is not 2560 px wide, see Settings |
| No GPU numbers | no `nvidia-smi`; the other numbers work without it |
| The menu has a dark "ghost" frame | the `theme` module adds a CSS fix to `~/.config/gtk-3.0/gtk.css`; restart the panel |
| Dock icons are missing | a launcher in the preset points to an app you do not have; use `--dock minimal` or your own preset |
| `check` says a package is missing | `sudo ./install-deps.sh` |

<a id="en-license"></a>
## 📄 License

MIT, see [LICENSE](LICENSE). The GTK theme, Papirus icons and the VS Code theme are not part of this repo and keep their own licenses.

---

<a id="russian"></a>

# 🖥️ xfce-panels-gnome-style

Конфиги, которые превращают обычную панель Xfce в панель **как в GNOME**: тонкая верхняя полоса с «пилюлей» рабочих столов, живой мониторинг системы, часы с погодой строго по центру и прозрачный док во всю ширину. Цвета **Tokyo Night** с оранжевым акцентом.

В репозитории **только настройки, как они есть**: без пакетов и без исходников темы. Один скрипт копирует конфиги и умеет убрать их обратно. Второй (по желанию) сам докачает пакеты и тему.

<p align="center"><img src="docs/preview-panel.png" alt="Верхняя панель" width="100%"></p>

<a id="ru-what-you-get"></a>
## ✨ Что получится

| Часть | Что это |
|---|---|
| 🟧 **Пилюля рабочих столов** | текущий стол показан длинной оранжевой полоской, остальные точками; клик открывает все приложения |
| 📊 **Мониторинг** | загрузка CPU, RAM, загрузка GPU, температуры CPU/GPU, свободное место на диске; клик открывает диспетчер задач. Температура CPU берётся из драйвера `k10temp` (AMD), данные GPU из `nvidia-smi` (NVIDIA); на другом железе там будет `?` |
| 🕒 **Часы и погода** | дата и время с секундами ровно по центру экрана; рядом температура и описание |
| 🌐 **Сеть и аптайм** | скорость скачивания/отдачи и время с момента включения |
| 🔲 **Сетка приложений** | меню Whisker открывается по центру экрана, как обзор в GNOME |
| ⚓ **Док** | Plank на всю ширину, прозрачный, с кнопкой «Показать приложения» |
| 🎨 **Цвета** | Tokyo Night для терминала и VS Code, тема GTK и иконки Papirus-Dark |

Часы не «прыгают» от смены цифр: числа добиваются до фиксированной ширины (figure space, Ubuntu Mono, текст погоды меряется через Pango).

<a id="ru-preview"></a>
## 👀 Как выглядит

Пункты мониторинга и что пишут их подсказки:

<p align="center"><img src="docs/preview-monitoring.png" alt="Мониторинг" width="100%"></p>

Какой скрипт что рисует, как часто и откуда берёт данные:

<p align="center"><img src="docs/panel-scripts.png" alt="Таблица скриптов панели: ws.sh, vitals.sh, net.sh, uptime.sh, weather.sh и отступы, с интервалом, источником данных, кликом и подсказкой" width="100%"></p>

Пресеты и цвета:

<p align="center"><img src="docs/preview-presets.png" alt="Пресеты" width="100%"></p>

> Картинки нарисованы по настоящей раскладке и палитре конфигов, это не скриншоты.

<a id="ru-packages"></a>
## 📦 Пакеты

Настройки взяты с рабочего компьютера на **MX Linux 25.3 (Debian 13, Xfce 4.20, X11)**. Сам `apply.sh` проверен только в CI с заглушками, на живой системе его ещё не запускали. Список пакетов лежит в [`packages.txt`](packages.txt); `./apply.sh check` покажет, чего не хватает.

| Пакет | Зачем |
|---|---|
| `xfce4-panel-profiles` | загружает раскладку панели |
| `xfce4-genmon-plugin` | пункты панели, которыми управляют скрипты |
| `xfce4-weather-plugin`, `xfce4-whiskermenu-plugin`, `xfce4-pulseaudio-plugin`, `xfce4-notifyd`, `xfce4-xkb-plugin` | остальные пункты панели |
| `xfce4-taskmanager`, `xfce4-terminal` | открывается по клику на мониторинг / красится конфигом |
| `plank` | док |
| `xdotool`, `dconf-cli` | рабочие столы, размер экрана, настройки дока |
| `python3`, `python3-gi`, `gir1.2-pango-1.0` | текст погоды |
| `fonts-ubuntu`, `fonts-font-awesome`, `papirus-icon-theme` | шрифты и иконки |
| `git`, `sassc`, `gtk2-engines-murrine` | только чтобы собрать тему GTK |

Другие системы семейства Debian с Xfce (Debian, Xubuntu) должны работать так же, но это никто не проверял.

<a id="ru-install"></a>
## 🚀 Установка

Нужна сессия Xfce. `sudo` нужен только на шаге 1, шаги 2 и 3 выполняются от своего пользователя.

Скачайте репозиторий:

```sh
git clone https://github.com/play4cake/xfce-panels-gnome-style.git
cd xfce-panels-gnome-style
```

**1.** Поставьте пакеты и тему GTK. На этом шаге всё скачивается, нужен интернет:

```sh
sudo ./install-deps.sh
```

**2.** Посмотрите, что установлено и что применено:

```sh
./apply.sh check
```

**3.** Скопируйте конфиги и выставьте значения:

```sh
./apply.sh apply
```

Ключи `install-deps.sh`:

```sh
sudo ./install-deps.sh --dry-run
sudo ./install-deps.sh --no-theme
```

- `--dry-run`: только показать, что будет поставлено.
- `--no-theme`: только пакеты.

Ключи `apply.sh`:

```sh
./apply.sh apply --dry-run
./apply.sh apply --only panel,dock
./apply.sh apply --dock author
```

- `--dry-run`: только показать, что будет сделано.
- `--only panel,dock`: только часть модулей.
- `--dock author`: ярлыки автора вместо минимального набора.

Вернуть всё как было:

```sh
./apply.sh restore
```

Модули: `gpanel` `panel` `dock` `terminal` `theme` `vscode`. Всё, что скрипт заменяет, он сначала сохраняет в `~/.local/state/xfce-panels-gnome-style/`, `restore` берёт оттуда.

<p align="center"><img src="docs/how-apply-works.png" alt="Как это работает: install-deps.sh ставит пакеты и тему, apply.sh проходит шесть модулей, состояние до первого применения сохраняется, restore возвращает его" width="100%"></p>

<p align="center"><img src="docs/terminal-apply.svg" alt="Терминал (рисунок): apply.sh apply проходит модули gpanel, panel, dock, terminal, theme и vscode, затем check отвечает ok" width="90%"></p>

<p align="center"><img src="docs/terminal-restore.svg" alt="Терминал (рисунок): install-deps.sh --dry-run, набор дока author, apply.sh restore" width="90%"><br><sub>Терминалы нарисованы как примеры, собранные из сообщений скриптов, домашняя папка сокращена до <code>~</code></sub></p>

<a id="ru-theme"></a>
## 🎨 Тема GTK

Темы **нет** в этом репозитории (она под GPL-3.0 и чужая). `install-deps.sh` собирает `Tokyonight-Orange-Dark` из [Fausto-Korpsvart/Tokyonight-GTK-Theme](https://github.com/Fausto-Korpsvart/Tokyonight-GTK-Theme) с закреплённого коммита `6c340e05`, поэтому результат каждый раз одинаковый. Вручную:

```sh
git clone https://github.com/Fausto-Korpsvart/Tokyonight-GTK-Theme.git && cd Tokyonight-GTK-Theme
git checkout 6c340e058e84c1975a038a8e5d1e384477225dc0
cd themes && sudo ./install.sh -d /usr/share/themes -t orange -c dark
```

Без дисплея в конце будет ошибка про `xfce4-panel -r`: к этому моменту тема уже собрана.
Если темы нет, `apply.sh` пропускает модуль `theme` и ваш вид не трогает. Для VS Code поставьте ещё расширение `enkia.tokyo-night` (это делает `install-deps.sh --vscode`).

<a id="ru-settings"></a>
## ⚙️ Настройки

- **Ширина экрана.** Раскладка подогнана под экран **2560 px** (21:9). Центр панели берётся из ширины вашего экрана. На другой ширине часы остаются на панели, но отступы нужно подправить: `config/gpanel/spacer.sh` (пробелы перед блоком часов, по 3 px), `edge.sh` и `edge-right.sh` (боковые отступы).
- **Место для погоды.** По умолчанию Берлин. Правый клик по погоде → Свойства → Местоположение. Название в подсказке берётся оттуда.
- **Язык подсказок.** Русский, если локаль сессии `ru_*`, иначе английский.
- **Ярлыки дока.** Скопируйте папку из `presets/`, правьте `dock-items.txt` и файлы `*.dockitem`, применяйте через `--dock /путь/к/папке`. Папки в `presets/`, имя которых начинается с `local-`, не попадают в git.
- **Цвет акцента.** `#ff9e64` используется в `config/gpanel/ws.sh`, `net.sh`, `config/terminal/` и `config/vscode/`.
- **Положение часов.** Часы стоят точно по центру, только пока всё на панели держит постоянную ширину; поэтому скрипты добивают свои числа.

<a id="ru-layout"></a>
## 📁 Что в репозитории

```
apply.sh            копирует конфиги / проверяет / откатывает (без root, без скачивания)
install-deps.sh     пакеты apt + тема GTK (root, скачивает)
packages.txt        список пакетов
config/gpanel/      скрипты genmon (bash + weather.py)
config/panel/       раскладка панели текстом (config.txt + genmon-*.rc)
config/plank/       тема и настройки дока
config/terminal/    цвета xfce4-terminal
config/vscode/      цветовые ключи VS Code
config/gtk-3.0/     CSS-фикс меню Whisker для NVIDIA + xfwm4
config/applications/  пункт «Показать приложения»
presets/            наборы ярлыков дока (minimal, author)
tests/  tools/      тесты с заглушками, аудит секретов, генератор картинок
```

<a id="ru-safety"></a>
## 🔒 Безопасность

- `apply.sh` отказывается работать от root, пишет только в вашу домашнюю папку и не ходит в сеть.
- Скачивает только `install-deps.sh`: пакеты apt и один `git fetch` закреплённого коммита темы с GitHub.
- В репозитории нет токенов, паролей, ключей, адресов и личных мест. `tools/audit.sh` ищет их и запускается в CI при каждом изменении.
- Погода читается из собственного кеша плагина Xfce; сами скрипты в сеть не обращаются.
- **Прочитайте скрипт, прежде чем запускать его через `sudo`.** Они короткие.

<a id="ru-problems"></a>
## ❓ Если что-то не так

| Что | Почему / что делать |
|---|---|
| Панель не изменилась | запускайте `./apply.sh apply` в терминале **внутри** сессии Xfce (нужна D-Bus сессии), не по SSH |
| Часы не по центру | экран не 2560 px шириной, см. «Настройки» |
| Нет чисел GPU | нет `nvidia-smi`; остальные числа работают без него |
| У меню тёмная «призрачная» рамка | модуль `theme` добавляет CSS-фикс в `~/.config/gtk-3.0/gtk.css`; перезапустите панель |
| В доке нет иконок | ярлык из пресета указывает на приложение, которого у вас нет; возьмите `--dock minimal` или свой пресет |
| `check` пишет, что нет пакета | `sudo ./install-deps.sh` |

<a id="ru-license"></a>
## 📄 Лицензия

MIT, см. [LICENSE](LICENSE). Тема GTK, иконки Papirus и тема VS Code не входят в репозиторий и сохраняют свои лицензии.
