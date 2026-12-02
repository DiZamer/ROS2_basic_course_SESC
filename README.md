# Курс «Основы продвинутой робототехники»

Образовательный комплект для годового курса по ROS2 для студентов магистратуры физико-технического университета.

Курс длится два семестра и состоит из 30 занятий по 120 минут. Каждое занятие устроено одинаково: 40 минут лекции (уровень 1), 40 минут практики (уровень 2) и 40 минут практики по кейсу робота (уровень 3). После каждого занятия студент получает домашнее задание, которое шаг за шагом ведет его к собственной виртуальной модели робота.

**Главная цель**: к концу курса студент перестает бояться ROS2, самостоятельно разрабатывает распределенное робототехническое приложение, доводит домашние задания до собственной виртуальной модели робота и работает с реальными роботами.

Курс дает ROS2 как общий инженерный язык робототехники для сенсорики, цифровых двойников, YOLO, SLAM, Nav2, VLA, манипуляторов, sim-to-real, M2M и информационной безопасности.

## Как устроен курс

Материал организован в три уровня. Все три уровня проходятся на одном занятии за 120 минут (40+40+40).

| Уровень | Место в занятии | Где находится | Роль |
| --- | --- | --- | --- |
| **1. Лекция** | первые 40 минут | `1_lecture/`, `1_slides/`, `1_demo/` | Объяснить концепции, показать схемы и фрагменты кода, дать маршрут дальше. |
| **2. Практика** | следующие 40 минут + домашнее задание | `2_knowledge/`, `2_practice/`, `2_code/`, `2_cheatsheets/`, `2_homework/`, `.devcontainer/` | Дать готовые инструкции и минимальный код по принципу «сделай так и заработает» в контейнерной среде, закрепить дома через ДЗ. |
| **3. Кейс робота** | последние 40 минут | `3_Robot/TIAgo_humble/` | Показать, как те же механизмы собираются в архитектуру мобильного манипулятора TIAGo. Это не только демонстрация: где применимо, уровень 3 дополнен «смелыми тестами» — экспериментами с конкретными командами на TIAgo (цель, команды, ожидаемый результат, возможный сбой и возврат в норму). |

Каждая тема занятия содержит три ссылки:

- **Уровень 2** — подробный материал, практику или код для самостоятельного повторения;
- **Уровень 3** — где эта технология используется в архитектуре робота из `3_Robot/`;
- **Домашнее задание** — как тема продолжается в `2_homework/` и какой шаг к собственной виртуальной модели робота делает студент.

Финальный этап курса (занятия 25–30) проходит на реальных роботах из `3_Robot/MentorPi_M1/` (ровер с лидаром, RGBD-камерой и omni-колёсами на Raspberry Pi с ROS2) и `3_Robot/MaxArm/` (манипулятор с вакуумным захватом, камерой распознавания, вентилятором и рельсой на ESP32).

## Среда выполнения

**ROS2 не устанавливается на хост.** Все работает в контейнерах.

Занятия проходят в компьютерном классе: у студента есть клон проекта и готовые контейнеры. Дома у студента `git clone` проекта и тот же devcontainer.

| Среда | Контейнер | Состав |
| --- | --- | --- |
| **Уровень 2** | общий Dev Container в `.devcontainer/` | ROS2 Jazzy, Ubuntu 24.04, `colcon`, примеры кода из `2_code/`, Gazebo/Ignition, FreeCAD 1.1.3 + RobotCAD main (v12.10.6) для темы CAD/URDF |
| **Уровень 3** | контейнер `3_Robot/TIAgo_humble/` | ROS2 Humble, Ubuntu 22.04, Gazebo Classic 11, Nav2, MoveIt2, workspace робота |

Домашние задания выполняются дома в devcontainer: ROS2 Jazzy для заданий уровня 2 и TIAGo в ROS2 Humble для заданий уровня 3.

### Где выполнять команды: хост и контейнер

В курсе два разных терминала. Не путайте их.

| Терминал | Как открыть | Приглашение | Что запускать |
| --- | --- | --- | --- |
| **Хост (Ubuntu/WSL/Windows)** | GNOME Terminal, WSL-терминал или PowerShell — вне VS Code | `dizamer@lenleger:~/Coding/...` | `bash scripts/devcontainer-mode.sh ...`, `git`, `nvidia-smi`, `echo $DISPLAY` |
| **Контейнер** | VS Code → Terminal → New Terminal | `ubuntu@<container-id>:/workspaces/...` | `start_gui.sh`, `rviz2`, `ros2`, `freecad`, `gui_check.sh` |

Скрипты `scripts/devcontainer-mode.sh` запускаются **в терминале хоста**, не в контейнере: они меняют `.devcontainer/devcontainer.json` и проверяют GPU/DISPLAY хоста. Запускайте их через `bash` (см. ниже). После переключения нажмите в VS Code **Dev Containers: Rebuild Container**.

`start_gui.sh` запускается **в контейнере** и работает в foreground. Не вводите следующие команды в тот же терминал — он занят. Откройте второй и третий терминалы контейнера через `Terminal → New Terminal` или `Ctrl+Shift+5`.

Для проекта, открытого из WSL (типичный вариант курса), профиль VcXsrv переключается из **WSL-терминала хоста**:

```bash
bash scripts/devcontainer-mode.sh windows
bash scripts/devcontainer-mode.sh status
```

Если вы запускаете переключение из Windows PowerShell (проект в WSL доступен по UNC-пути), используйте `.cmd`-обёртку — она обходит ExecutionPolicy:

```powershell
cd \\wsl.localhost\Ubuntu\home\ubuntu\Coding\ROS2_basic_course_SESC
.\scripts\windows-devcontainer-mode.cmd vcxsrv
```

Запуск `.ps1` напрямую может блокироваться политикой выполнения; тогда:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\windows-devcontainer-mode.ps1 vcxsrv
```

Не запускайте эти скрипты внутри контейнера.

### Если скрипт не запускается: Permission denied

Если `./scripts/devcontainer-mode.sh` выдаёт:

```text
Permission denied
```

запускайте через `bash` — execute-бит не нужен:

```bash
bash scripts/devcontainer-mode.sh status
bash scripts/devcontainer-mode.sh teacher
bash scripts/devcontainer-mode.sh students
```

Причина: ZIP-архив с GitHub и WSL-путь `/mnt/c/...` часто теряют Unix execute-бит. `chmod +x` помогает только на нормальной Linux-ФС (например, в домашней папке WSL), но не всегда на `/mnt/c`.

Для `start_gui.sh` в workspace тоже можно использовать:

```bash
bash start_gui.sh
```

Обычно `start_gui.sh` уже установлен в `/usr/local/bin` с правильными правами.

## Быстрый старт

```bash
# --- Терминал хоста Ubuntu ---
git clone <адрес репозитория>
cd ROS2_basic_course_SESC

# --- VS Code ---
# 2. Открыть проект в Dev Containers
# 3. Dev Containers: Rebuild Container

# --- Терминал контейнера (VS Code) ---
ros2 --help
ros2 run demo_nodes_cpp talker
```

## Работа с GUI

Контейнер выводит графику через **виртуальный дисплей (Xvfb + VNC/noVNC)** — окна видны в браузере, X11-сервер на хосте не нужен. Это режим по умолчанию для всех учеников, в том числе на Windows.

```bash
# Терминал 1 (в контейнере): поднять виртуальный дисплей
start_gui.sh

# Браузер на хосте:
#   http://localhost:6080
```

`start_gui.sh` запускается **внутри контейнера**, в отдельном терминале. Запускайте его только один раз: при повторном запуске появится `Error: start_gui.sh is already running.` — остановите старый (`Ctrl+C`) и запустите снова. Скрипты `scripts/devcontainer-mode.sh` и `scripts/windows-devcontainer-mode.ps1`, наоборот, выполняются **на хосте**, не в контейнере.

Пример: два экрана (`rviz2` + `turtlesim`):

**Терминал 1 — контейнер** (оставить работать):

```bash
start_gui.sh --displays 2
```

**Терминал 2 — контейнер**:

```bash
DISPLAY=:99 rviz2
```

**Терминал 3 — контейнер**:

```bash
DISPLAY=:100 ros2 run turtlesim turtlesim_node
```

**Браузер на хосте**:

- `http://localhost:6080` — rviz2
- `http://localhost:6081` — turtlesim

**Терминал хоста Ubuntu, из корня проекта:**

```bash
bash scripts/devcontainer-mode.sh students   # ученики, VNC
bash scripts/devcontainer-mode.sh teacher    # Ubuntu X11 + NVIDIA dGPU
bash scripts/devcontainer-mode.sh windows    # Windows + VcXsrv
bash scripts/devcontainer-mode.sh status
```

Если вы находитесь в папке `scripts`:

```bash
bash devcontainer-mode.sh teacher
```

Запись `devcontainer-mode.sh teacher` без `./` не работает: Linux не ищет текущую папку в `PATH`.

После переключения **на хосте** выполните в VS Code **Dev Containers: Rebuild Container**. Проверка `nvidia-smi` относится к хосту; внутри студенческого VNC-контейнера её нет.

### После переключения режима

После любого переключения:

1. На хосте выполните `bash scripts/devcontainer-mode.sh status`.
2. В VS Code: **Dev Containers: Rebuild Container**.
3. Откройте **новый** терминал контейнера: `Terminal → New Terminal`. Старые терминалы могут сохранить прежние переменные окружения.

#### Режим students — VNC

**Хост Ubuntu:**

```bash
bash scripts/devcontainer-mode.sh students
```

VS Code: **Rebuild Container**.

**Терминал 1 контейнера:**

```bash
start_gui.sh
```

**Терминал 2 контейнера:**

```bash
DISPLAY=:99 rviz2
```

Браузер на хосте: `http://localhost:6080`.

#### Режим teacher — Ubuntu X11 + NVIDIA

**Хост Ubuntu:**

```bash
bash scripts/devcontainer-mode.sh teacher
```

VS Code: **Rebuild Container**.

**Терминал контейнера:**

```bash
nvidia-smi
glxinfo -B | grep -E 'OpenGL vendor|OpenGL renderer'
rviz2
ros2 launch gazebo_demo gazebo.launch.py
freecad_check.sh
freecad
```

Ожидаемо: `OpenGL vendor string: NVIDIA Corporation`, RTX 5060, окна на хосте.

Важно: `start_gui.sh` здесь не нужен. `DISPLAY` уже указывает на X-сервер хоста. Не используйте `DISPLAY=:99` — виртуальный дисплей VNC в teacher-режиме не запущен.

#### Режим windows — Windows + VcXsrv

**Переключение профиля.** Если проект открыт из WSL (типичный вариант), из WSL-терминала хоста:

```bash
bash scripts/devcontainer-mode.sh windows
bash scripts/devcontainer-mode.sh status
```

Если используете Windows PowerShell, запускайте `.cmd`-обёртку:

```powershell
cd \\wsl.localhost\Ubuntu\home\ubuntu\Coding\ROS2_basic_course_SESC
.\scripts\windows-devcontainer-mode.cmd vcxsrv
```

Запуск `.ps1` напрямую может блокироваться ExecutionPolicy; тогда:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\windows-devcontainer-mode.ps1 vcxsrv
```

Запустите VcXsrv через XLaunch:

- `Multiple windows`
- `Display number: 0` (профиль использует `host.docker.internal:0`, порт 6000)
- `Start no client`
- `Disable access control`

VcXsrv должен оставаться запущенным. Разрешите его в Windows Firewall для частных сетей.

VS Code: **Rebuild Container**.

**Терминал контейнера:**

```bash
echo $DISPLAY                 # host.docker.internal:0
getent hosts host.docker.internal
DISPLAY=host.docker.internal:0 xdpyinfo | head -n 3
rviz2
ros2 launch gazebo_demo gazebo.launch.py
freecad_check.sh
freecad
```

Важно: `DISPLAY=host.docker.internal:0` уже задан. `start_gui.sh` не нужен.

#### Возврат в students

**Хост Ubuntu/WSL:**

```bash
bash scripts/devcontainer-mode.sh students
```

Для Windows PowerShell: `.\scripts\windows-devcontainer-mode.cmd students`.

VS Code: **Rebuild Container**. После этого снова используйте `start_gui.sh`.

Для TIAgo команды те же, но открывайте папку `3_Robot/TIAgo_humble` и запускайте `tiago_gazebo`:

```bash
ros2 launch tiago_gazebo tiago_gazebo.launch.py is_public_sim:=True rviz:=False
```

Все режимы, профили, GPU-настройка и типичные ошибки — [`start_options_and_GUI.md`](start_options_and_GUI.md). FreeCAD/RobotCAD уже установлены в main-контейнере: запуск `freecad`, проверка `freecad_check.sh`; подробности — [`RobotCAD_readme.md`](RobotCAD_readme.md). Детали по TIAGo (уровень 3) — в [`3_Robot/TIAgo_humble/README.md`](3_Robot/TIAgo_humble/README.md).

## Свои пакеты и пересборка

Создавайте свои ROS2-пакеты **внутри `2_code/`** (или `2_homework/`). При создании или пересборке контейнера они собираются автоматически (`colcon build`) и подключаются к окружению (`source install/setup.bash`), поэтому сразу видны командам `ros2`.

```bash
# Создать свой пакет
cd 2_code
ros2 pkg create --build-type ament_python my_pkg
# Пересобрать после правок
colcon build
```

Для **запуска** достаточно `ros2 launch <pkg> <file>.launch.py` — overlay подключается автоматически при создании контейнера.

`ros2 pkg prefix my_pkg` — **необязательная диагностика**: печатает путь к пакету, если он виден; сообщает `Package '...' not found`, если overlay не подключён. Для обычной работы эта команда не нужна.

**Что переживает `Rebuild Container`:**
- файлы и пакеты в смонтированной рабочей папке (`/workspaces/...`) — сохраняются;
- изменения **вне** рабочей папки (например, в `/opt/ros`, `/usr`) — **не** сохраняются; Rebuild возвращает образ к исходному состоянию.

`colcon build` в `postCreateCommand` (скрипт `.devcontainer/post_create.sh`) выполняется при создании/пересборке контейнера, а не при каждом открытии.

### Типичные ошибки

| Ошибка | Причина | Исправление |
| --- | --- | --- |
| `Package '...' not found` | Overlay не подключён (старый контейнер) | **Rebuild Container**; диагностика: `ros2 pkg prefix gazebo_demo` |
| `Package '...' not found` после переименования папки проекта | Абсолютные пути в `build/install` устарели | `cd 2_code && rm -rf build install log && colcon build` |
| Пакет не найден после правок | Пакет не пересобран | `cd 2_code && colcon build`, затем новый терминал |
| `ros2: command not found` | Контейнер не активен | Открыть проект в Dev Container |
| `Permission denied` при `./scripts/...` | Нет execute-бита (ZIP, WSL `/mnt/c`) | `bash scripts/devcontainer-mode.sh ...` |
| `devcontainer-mode.sh: команда не найдена` | Запуск без пути и `./` | Из корня: `bash scripts/devcontainer-mode.sh teacher` |
| `Error: nvidia-smi not found` | Скрипт запущен внутри контейнера | Выйти в терминал Ubuntu и запустить `bash scripts/devcontainer-mode.sh teacher` |
| `_XSERVTransmkdir: euid != 0` | Нет `/tmp/.X11-unix` | Rebuild с новым `start_gui.sh`; вручную: `mkdir -p /tmp/.X11-unix && chmod 1777 /tmp/.X11-unix` |
| `rviz2 could not connect to display :99` | `start_gui.sh` ещё не запущен | Сначала `start_gui.sh`, потом `rviz2` в другом терминале |
| `Failed to connect to localhost:5900` | x11vnc не поднялся | Смотреть `/tmp/x11vnc-99.log`; Rebuild с новым `start_gui.sh` |
| `Error: start_gui.sh is already running` | Запущено несколько экземпляров | Остановить старый `Ctrl+C`, запустить один раз |
| `Multiple windows: command not found` | Пункты мастера XLaunch введены в терминал | Настроить VcXsrv в Windows (XLaunch), а не в контейнере |
| `cannot open display host.docker.internal:0` | VcXsrv не установлен/не запущен | Установить и запустить VcXsrv либо остаться в VNC |
| `Wayland display server detected` в `/tmp/x11vnc-99.log` | Терминал VS Code экспортирует `WAYLAND_DISPLAY` | Rebuild с новым `start_gui.sh`; вручную `unset WAYLAND_DISPLAY` перед запуском |
| `code 404` в websockify | Браузер запрашивает favicon/статику | Не критично, если WebSocket подключается |
| `rviz2`/`turtlesim` не появляются | Команды введены в терминал, где работает `start_gui.sh` | Оставить `start_gui.sh` в Терминале 1, запускать приложения в Терминалах 2 и 3 |
| `cannot open display :99` в teacher/windows | Использован старый `DISPLAY` или не сделан Rebuild | Открыть новый терминал контейнера; в teacher/windows не задавать `DISPLAY=:99` |
| `docker version` показывает `"Server": null` | Docker engine не запущен/упал | См. «Если Docker Desktop не запускается или заполнен `C:`» ниже |

### Если Docker Desktop не запускается или заполнен `C:`

Симптомы:

- `docker version` показывает `"Server": null`;
- `docker: The command 'docker' could not be found in this WSL 2 distro`;
- в логах Docker Desktop: `wsl-bootstrap ... bus error` / `SIGBUS`;
- на `C:` почти не осталось свободного места.

Причина: диск Docker (`docker_data.vhdx`) на системном диске разросся и заполнил `C:`; WSL/containerd падает, движок не поднимается.

Временное восстановление (потеряются образы, контейнеры и build cache; файлы проекта не затрагиваются):

1. Закрыть Docker Desktop.
2. Выполнить `wsl --shutdown` (WSL-дистрибутивы завершатся — после этого заново откройте VS Code/opencode).
3. Удалить `C:\Users\<user>\AppData\Local\Docker\wsl\disk\docker_data.vhdx`.
4. Запустить Docker Desktop и дождаться `docker info`.
5. Пересобрать devcontainer.

Надёжное решение: перенести Docker disk image на отдельный диск (`Settings → Resources → Advanced → Disk image location`) или заранее освободить место под `C:`. Для курса с большим образом рекомендуется отдельный раздел/диск под Docker.

## Структура проекта

| Директория | Назначение |
| --- | --- |
| `1_lecture/` | Сценарии занятий: план лекционной части, тайминг, вопросы аудитории |
| `1_slides/` | Короткие экранные материалы |
| `2_knowledge/` | Самостоятельные wiki-статьи: объяснения, схемы, команды; тематические, без привязки к номеру занятия |
| `2_practice/` | Пошаговые задания практической части занятия (уровень 2); текущее имя `practice-v2_NN_<тема>_v1.md`, старые `NN_*.md` — архив |
| `2_homework/` | Домашние задания к каждому занятию — ведут к собственной виртуальной модели робота; текущее имя `homework-v2_NN_<тема>_v1.md`, старые `hw_NN_*.md` — архив |
| `1_demo/` | Демонстрации преподавателя с планом Б; имя `demo_NN_*.md` по номеру занятия |
| `2_code/` | Рабочие ROS2-пакеты и минимальные примеры |
| `.devcontainer/` | Контейнерная среда уровня 2 |
| `2_cheatsheets/` | Шпаргалки команд и понятий |
| `3_Robot/TIAgo_humble/` | Виртуальный робот — архитектурный кейс уровня 3 |
| `3_Robot/MentorPi_M1/` | Реальный ровер этапа 3: лидар, RGBD-камера, omni-колёса, Raspberry Pi с ROS2 |
| `3_Robot/MaxArm/` | Реальный манипулятор этапа 3: вакуумный захват, камера распознавания, вентилятор, рельса, ESP32 |

## Маршрут студента на 2 семестра

**Семестр 1 (занятия 1–12).** Окружение и инструменты (занятия 1–5): Ubuntu и командная строка, Docker и Dev Container, агентная инженерия с opencode, проект робота и URDF в RobotCAD, датчики. Затем архитектура ROS2 и базовые механизмы коммуникации (занятия 6–11): ROS Graph, middleware, workspace, package, node, topic, service, action. Завершается зачётом с оценкой (занятие 12).

**Семестр 2 (занятия 13–24).** Собственные интерфейсы, параметры и launch, tf2, QoS и lifecycle, симуляция (URDF/Xacro, Gazebo, `ros2_control`), навигация (Nav2), манипуляция (MoveIt2), восприятие и поведение (YOLO и LLM bridge) и мини-проект. Завершается зачётом с оценкой и демонстрацией собственной виртуальной модели робота (занятие 24).

**Этап 3 (занятия 25–30).** Работа с реальными роботами: ровером MentorPi M1 и манипулятором MaxArm.

## Целевая аудитория

Студенты магистратуры по робототехнике, мехатронике, автономным мобильным роботам и интеллектуальным робототехническим системам.

**Предполагается, что студент знает**: C++, Python (базово), Linux, устройство компьютера, основы робототехники.

**Не предполагается**, что студент знает ROS2, DDS, middleware, ROS Graph, Executor, QoS, tf2, launch, colcon или устройство ROS2 workspace.

## Главные принципы курса

- Практика важнее теории
- Каждый термин объясняется при первом использовании
- Сложная концепция сначала через аналогию, затем технически
- Каждая тема завершается практическим результатом
- Каждое занятие завершается домашним заданием в `2_homework/`
- Код и команды работают при копировании без изменений
- Все нетривиальные утверждения имеют ссылку на источник

## Документы проекта

- [`1_lecture/lectures_content.md`](1_lecture/lectures_content.md) — содержательная спецификация тем и календаря курса (источник истины)
- [`start_options_and_GUI.md`](start_options_and_GUI.md) — варианты запуска контейнера и вывода GUI (один/несколько экранов, Gazebo, GPU)
- [`TERMINOLOGY.md`](TERMINOLOGY.md) — единый словарь терминов и аналогий
