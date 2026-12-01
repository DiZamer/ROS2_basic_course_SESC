# TIAGo ROS2 Simulation Environment (DevContainer)

<p align="center">
  <img src="https://www.pal-robotics.com/wp-content/uploads/2018/06/tiago_platform.jpg" alt="TIAGo Robot" width="400"/>
</p>

Этот репозиторий содержит среду для симуляции популярного робота **TIAGo** от компании PAL Robotics. Проект упакован в `devcontainer` и готов к запуску на Ubuntu, Windows и macOS.

Среда предназначена для образовательных целей и быстрого начала работы с ROS2 Humble и симуляцией TIAGo.

---

## 📖 Оглавление

- [📖 Оглавление](#-оглавление)
- [Краткое описание проекта TIAGo](#краткое-описание-проекта-tiago)
- [Что из себя представляет модель робота и почему он используется как образовательный](#что-из-себя-представляет-модель-робота-и-почему-он-используется-как-образовательный)
  - [🔹 **Навигация (Navigation)**](#-навигация-navigation)
  - [🔹 **Манипуляция (Manipulation)**](#-манипуляция-manipulation)
  - [🔹 **Восприятие (Perception)**](#-восприятие-perception)
  - [🔹 **Интеграция систем**](#-интеграция-систем)
  - [🔹 **Междисциплинарность**](#-междисциплинарность)
- [Все источники и полезные ссылки](#все-источники-и-полезные-ссылки)
  - [📚 Основная документация и учебные материалы](#-основная-документация-и-учебные-материалы)
  - [🛠️ Инструменты и альтернативные симуляторы](#️-инструменты-и-альтернативные-симуляторы)
  - [🚀 Расширенные модификации TIAGo](#-расширенные-модификации-tiago)
  - [🎥 Видео и демонстрации](#-видео-и-демонстрации)
  - [🔗 Дополнительно](#-дополнительно)
- [Установка и настройка](#установка-и-настройка)
  - [📦 Использование DevContainer](#-использование-devcontainer)
  - [🐳 Использование Docker напрямую](#-использование-docker-напрямую)
- [Как настроить GUI-вывод приложения в вашей ОС](#как-настроить-gui-вывод-приложения-в-вашей-ос)
  - [🐧 Настройка на Linux (Ubuntu)](#-настройка-на-linux-ubuntu)
  - [🪟 Настройка на Windows](#-настройка-на-windows)
  - [🍏 Настройка на macOS](#-настройка-на-macos)
- [Быстрый старт](#быстрый-старт)
  - [Запуск симуляции в Gazebo](#запуск-симуляции-в-gazebo)
  - [Запуск навигации](#запуск-навигации)
  - [Запуск манипуляции через MoveIt](#запуск-манипуляции-через-moveit)
  - [Запуск всех туториалов](#запуск-всех-туториалов)
- [🧪 Примеры лабораторных работ для студентов](#-примеры-лабораторных-работ-для-студентов)
- [📝 Лицензия](#-лицензия)
- [🤝 Вклад в проект](#-вклад-в-проект)
- [📧 Контакты](#-контакты)

---

## Краткое описание проекта TIAGo

**TIAGo (Take It And Go)** — это полнофункциональный мобильный манипулятор, разработанный компанией PAL Robotics для исследований и образования. Робот сочетает в себе:

- Мобильную платформу с дифференциальным или омниколесным приводом
- 7-степенной манипулятор с захватом
- Стереокамеры и RGB-D сенсоры (например, Intel RealSense)
- 2D/3D лидары для навигации и построения карт
- Встроенный компьютер с ROS2

TIAGo широко используется в университетах и исследовательских центрах благодаря своей открытой архитектуре на базе ROS, модульности и надежности.

---

## Что из себя представляет модель робота и почему он используется как образовательный

TIAGo является идеальной платформой для изучения широкого спектра задач робототехники:

### 🔹 **Навигация (Navigation)**
Изучение алгоритмов автономного перемещения, построения карт (SLAM), планирования маршрутов и избегания препятствий. Студенты могут экспериментировать с различными стратегиями навигации в симулированной среде.

### 🔹 **Манипуляция (Manipulation)**
Планирование траекторий для руки с помощью MoveIt 2, захват объектов, управление в замкнутом контуре и силовое управление. Это позволяет изучать как классические, так и современные подходы к роботизированной манипуляции.

### 🔹 **Восприятие (Perception)**
Обработка данных с камер и лидаров для распознавания объектов, семантической сегментации, отслеживания и взаимодействия с окружающей средой. Студенты могут применять методы компьютерного зрения и машинного обучения.

### 🔹 **Интеграция систем**
Объединение всех вышеперечисленных систем в едином фреймворке, что дает понимание полного цикла разработки роботизированных систем — от восприятия до действия.

### 🔹 **Междисциплинарность**
TIAGo позволяет изучать робототехнику с разных сторон: механика, электроника, программирование, управление, AI и HRI (Human-Robot Interaction).

---

## Все источники и полезные ссылки

Ниже представлена полная таблица всех актуальных источников, разделенная по типам и с указанием применения для студентов.

### 📚 Основная документация и учебные материалы

| №   | Источник                                                                                                                        | Тип          | Краткое описание                                                     | Применение студентами                           |
| --- | ------------------------------------------------------------------------------------------------------------------------------- | ------------ | -------------------------------------------------------------------- | ----------------------------------------------- |
| 1   | [Официальная страница робота](https://robots.ros.org/tiago/)                                                                    | Веб-сайт     | Общее описание TIAGo, спецификации, области применения               | Знакомство с роботом и его возможностями        |
| 2   | [TIAGo ROS repo (индекс ROS)](https://index.ros.org/r/tiago_simulation/)                                                        | Документация | Главный репозиторий с инструкциями по установке                      | Настройка рабочего окружения и запуск симуляции |
| 3   | [pal-robotics/tiago_simulation (GitHub)](https://github.com/pal-robotics/tiago_simulation)                                      | Исходный код | Код симуляции для Gazebo, launch-файлы                               | Изучение архитектуры симулятора                 |
| 4   | [Официальные туториалы PAL Robotics](https://pal-robotics.github.io/tiago-tutorial/autonomous_navigation/navigation/index.html) | Документация | **Основной учебный материал** по навигации, манипуляции и восприятию | Выполнение лабораторных работ по ROS2           |
| 5   | [Современная документация PAL Simulator](https://docs.pal-robotics.com/sdk/24.09/general/getting-started-simulator.html)        | Документация | Актуальное SDK для симулятора                                        | Использование новейших функций                  |
| 6   | [pal-robotics/tiago_tutorials (GitHub)](https://github.com/pal-robotics/tiago_tutorials)                                        | Исходный код | Учебные материалы и примеры кода                                     | Заимствование готовых решений                   |
| 7   | [Docker Hub palroboticssl](https://hub.docker.com/r/palroboticssl/tiago_tutorials)                                              | Инструмент   | Официальный Docker-образ                                             | Быстрый старт без установки ROS2                |
| 8   | [Wiki ROS - TIAGo Tutorials](https://wiki.ros.org/Robots/TIAGo/Tutorials)                                                       | Документация | Классическая вики с туториалами (может быть устаревшей)              | Понимание фундаментальных концепций             |
| 11  | [Официальная документация PAL Robotics (TIAGo)](https://docs.pal-robotics.com/25.01/tiago.html#tiago-first-steps)               | Документация | **Самый актуальный официальный источник**                            | Единственный источник для официальных процедур  |

### 🛠️ Инструменты и альтернативные симуляторы

| № | Источник | Тип | Краткое описание | Применение студентами |
|---|----------|-----|------------------|------------------------|
| 9 | [Gazebo](https://gazebosim.org/home) | Инструмент | Основной симулятор | Изучение возможностей симулятора |
| 10 | [MoveIt 2](https://moveit.ai/) | Инструмент | Фреймворк для планирования движений | Изучение алгоритмов планирования траекторий |
| 13 | [webots_ros2_tiago (ROS Index)](https://index.rosdabbler.com/p/webots_ros2_tiago/) | Инструмент | Симуляция в Webots | Альтернатива Gazebo для Windows/Mac |

### 🚀 Расширенные модификации TIAGo

| № | Источник | Тип | Краткое описание | Применение студентами |
|---|----------|-----|------------------|------------------------|
| 12 | [TIAGo Base AI](http://mirror-ap.wiki.ros.org/Robots(2f)tiago(2d)base(2d)ai.html) | Документация | Модификация с NVIDIA Jetson | Изучение AI-ускорения на роботах |
| 14 | [TIAGo OMNI Base](http://mirror-ap.wiki.ros.org/Robots(2f)TIAGo(2d)OMNI(2d)base.html) | Документация | Омниколесное шасси | Изучение кинематики мобильных роботов |
| 16 | [TIAGo Pro](https://docs.pal-robotics.com/sdk-dev/tiagopro) | Документация | Версия с полным контролем крутящего момента | Изучение силового управления |

### 🎥 Видео и демонстрации

| № | Источник | Тип | Краткое описание | Применение студентами |
|---|----------|-----|------------------|------------------------|
| 17 | **YouTube-канал PAL Robotics** | Видео | Демонстрации TIAGo (компенсация гравитации, обучение с демонстрации и др.) | Визуальное понимание работы робота |

### 🔗 Дополнительно

| № | Источник | Тип | Краткое описание | Применение студентами |
|---|----------|-----|------------------|------------------------|
| 15 | [PAL Developer Center](https://docs.pal-robotics.com/25.01/index.html) | Документация | Центральный портал разработчиков | Общий вход в экосистему PAL |

---

## Установка и настройка

### 📦 Использование DevContainer

Проект использует DevContainer на базе `osrf/ros:humble-desktop`. При первом запуске контейнер собирает все пакеты TIAGo из исходников — это **единоразовый процесс**, занимающий 20-40 минут.

**Для начала работы:**

1. Убедитесь, что у вас установлены:
   - [Docker](https://docs.docker.com/get-docker/)
   - [Visual Studio Code](https://code.visualstudio.com/)
   - Расширение [Dev Containers](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)

2. Клонируйте репозиторий (на **хосте**):
   ```bash
   cd <папка-проекта>
   git clone <url-вашего-репозитория>

   ```

3. Откройте папку в VS Code (на **хосте**):
   ```bash
   code .
   ```
   При появлении запроса выберите **"Reopen in Container"**.

4. **Первый запуск (20-40 минут)** — всё происходит автоматически внутри контейнера.
   Логика вынесена в два скрипта в `.devcontainer/`:
   - `post_create.sh` (однократно, `postCreateCommand`) — создаёт `ros2_ws/src/` и подключает overlay в `~/.bashrc`;
   - `post_start.sh` (`postStartCommand`, при каждом старте) —
     - `vcs import` клонирует 18 репозиториев TIAGo из GitHub;
     - `fetch_external.sh` клонирует пакеты, недоступные через apt (`moveit_ros_control_interface`);
     - `rosdep install` устанавливает недостающие deb-пакеты;
     - `colcon build` собирает все пакеты TIAGo из исходников (~15-35 мин).
   - `Dockerfile` собирает образ с ROS2 и зависимостями (~1-2 мин).

   `post_start.sh` идемпотентен: если `src/` и `install/` уже готовы, повторный старт контейнера занимает секунды. Чтобы заставить пересобрать — удалите `ros2_ws/install/`.

5. **Все последующие запуски — мгновенно.**

> **Примечание про `ros2_ws/src/`.** Исходники пакетов TIAGo (PAL Robotics, ~230 МБ) **не хранятся в репозитории** — их клонирует DevContainer через `vcs import` из `tiago.repos` при первом запуске. Поэтому после `git clone` папка `src/` пустая — робот появится после сборки контейнера. Обновление через `vcs import` требует чистого `src/`: удалите существующие пакеты перед повторным импортом.

6. После сборки откройте два терминала внутри VS Code:

   **Терминал 1 (в контейнере)** — запустить виртуальный дисплей:
   ```bash
   start_gui.sh
   ```
   Откройте в браузере на **хосте**: [http://localhost:6080](http://localhost:6080)

   **Терминал 2 (в контейнере)** — запустить симуляцию:
   ```bash
   ros2 launch tiago_gazebo tiago_gazebo.launch.py is_public_sim:=True
   ```
   Gazebo и RViz появятся в браузере на странице noVNC.

### 🐳 Использование Docker напрямую
Если вы не используете VS Code, можно собрать и запустить образ вручную.

Сборка образа (на **хосте**):
```bash
cd .devcontainer
docker build --network=host -t tiago_humble -f Dockerfile ..
```

Запуск контейнера (на **хосте**):
```bash
docker run -it --rm \
  --name tiago_dev \
  --privileged \
  --shm-size=1g \
  -e DISPLAY=:99 \
  -e QT_X11_NO_MITSHM=1 \
  -e LIBGL_ALWAYS_SOFTWARE=1 \
  -e ROS_LOCALHOST_ONLY=1 \
  -p 6080:6080 \
  -p 5900:5900 \
  -v $(pwd)/..:/workspaces/TIAgo_humble \
  tiago_humble \
  bash
```

После входа в контейнер выполните по порядку (в **контейнере**):
```bash
source /opt/ros/humble/setup.bash
cd /workspaces/TIAgo_humble/ros2_ws
vcs import src < tiago.repos
bash fetch_external.sh src
rosdep install --from-paths src --ignore-src -r -y
colcon build --symlink-install
source install/setup.bash
```

**Терминал A (в контейнере)** — поднять виртуальный дисплей:
```bash
start_gui.sh
```
Затем откройте в браузере на **хосте**: [http://localhost:6080](http://localhost:6080).

**Терминал B (в контейнере)** — запустить симуляцию:
```bash
ros2 launch tiago_gazebo tiago_gazebo.launch.py is_public_sim:=True
```
Gazebo и RViz появятся в браузере на странице noVNC. Теперь GUI и симуляция — как в DevContainer (см. шаг 6 выше).

## Работа с GUI (Gazebo, RViz)

Контейнер использует **виртуальный дисплей (Xvfb)** с доступом через VNC/браузер. Это режим по умолчанию для всех учеников, включая Windows.

Профили лежат в `.devcontainer/profiles/` и переключаются скриптом из корня проекта:

```bash
bash scripts/devcontainer-mode.sh students   # ученики, VNC
bash scripts/devcontainer-mode.sh teacher    # Ubuntu X11 + NVIDIA dGPU
bash scripts/devcontainer-mode.sh windows    # Windows + VcXsrv
bash scripts/devcontainer-mode.sh status
```

После переключения выполните **Dev Containers: Rebuild Container**.

> **Файлы конфигурации:**
> - `devcontainer.json` — активный конфиг, по умолчанию `students-vnc.json`
> - `.devcontainer/profiles/students-vnc.json` — VNC/браузер для всех ОС
> - `.devcontainer/profiles/teacher-ubuntu-x11-gpu.json` — Ubuntu X11 + NVIDIA
> - `.devcontainer/profiles/windows-x11.json` — Windows + VcXsrv
> - `post_create.sh` — одноразовая подготовка окружения (`postCreateCommand`)
> - `post_start.sh` — клонирование, зависимости, `colcon build` (`postStartCommand`)
> - `start_gui.sh`, `novnc_index.html` — виртуальный дисплей Xvfb/VNC и стартовая страница noVNC
> - `gui_check.sh` — диагностика GUI

---

### Виртуальный дисплей (через браузер) — по умолчанию

Подходит для **всех ОС**. Не требует X11 на хосте.

**Одна вкладка** — все окна (Gazebo, RViz) на одном экране:

```bash
# Терминал 1 (в контейнере): запустить виртуальный дисплей
start_gui.sh

# Браузер на хосте: http://localhost:6080

# Терминал 2 (в контейнере): запустить приложения
ros2 launch tiago_gazebo tiago_gazebo.launch.py is_public_sim:=True
```

**Две вкладки** — один экран = один виртуальный дисплей = одна вкладка браузера. `start_gui.sh --displays 2` поднимает дисплеи `:99` и `:100`. Каждое приложение нужно направить на нужный экран переменной `DISPLAY` (по умолчанию — `:99`).

| Дисплей | DISPLAY | VNC | Web | Для |
|---------|---------|-----|-----|-----|
| 0 | `:99` | 5900 | **6080** | Gazebo |
| 1 | `:100` | 5901 | **6081** | RViz2 |

```bash
# Терминал 1 — поднять два экрана
start_gui.sh --displays 2

# Терминал 2 — Gazebo + робот на дисплее 0 (встроенный RViz отключён)
DISPLAY=:99 ros2 launch tiago_gazebo tiago_gazebo.launch.py \
  is_public_sim:=True rviz:=False

# Терминал 3 — RViz2 на дисплее 1 с конфигом симуляции TIAGo
DISPLAY=:100 rviz2 -d \
  /workspaces/TIAgo_humble/ros2_ws/install/tiago_gazebo/share/tiago_gazebo/config/tiago_sim.rviz

# Браузер: вкладка 1 → http://localhost:6080 (Gazebo)
#          вкладка 2 → http://localhost:6081 (RViz2)
```

> **Почему нужен `rviz:=False`.** По умолчанию `tiago_gazebo.launch.py` поднимает Gazebo **и** RViz2 вместе, оба на `DISPLAY=:99`. Если запустить его без флага, встроенный RViz появится на первом экране, а второй экран останется пустым. `rviz:=False` оставляет Gazebo на `:99`, а RViz2 вы запускаете отдельно на `:100` с нужным конфигом.

> **Если две вкладки не нужны** — одна команда: `start_gui.sh`, затем `DISPLAY=:99 ros2 launch tiago_gazebo tiago_gazebo.launch.py is_public_sim:=True`. Gazebo и RViz2 окажутся рядом на `:99` (`http://localhost:6080`).

> **Почему не одной командой.** В отличие от уровня 2 (`2_code/gazebo_demo`), у PAL-пакета `tiago_gazebo.launch.py` нет аргумента `rviz_display`, а править PAL-пакеты нельзя. Поэтому здесь две команды: Gazebo наследует `DISPLAY=:99`, RViz2 запускается отдельно на `:100`.

> **Навигация.** При `navigation:=True` RViz поднимается внутри navigation-launch (`navigation_public_sim.launch.py` включает `nav2_bringup/.../rviz_launch.py`; `navigation_private_sim.launch.py` создаёт собственный узел `rviz2`). Флаг `rviz` — общий (`CommonArgs.rviz`), поэтому `rviz:=False` отключает **и** встроенный, **и** навигационный RViz. Аргумента `rviz_display` у PAL-пакета нет.

**Навигация + два экрана** (Gazebo на `:99`, RViz2 на `:100`):

```bash
# Терминал 1 — поднять два экрана
start_gui.sh --displays 2

# Терминал 2 — Gazebo + Nav2 на дисплее 0 (любой RViz отключён)
DISPLAY=:99 ros2 launch tiago_gazebo tiago_gazebo.launch.py \
  is_public_sim:=True navigation:=True rviz:=False

# Терминал 3 — RViz2 на дисплее 1
DISPLAY=:100 rviz2 -d \
  /workspaces/TIAgo_humble/ros2_ws/install/tiago_gazebo/share/tiago_gazebo/config/tiago.rviz
```

**Манипуляция + два экрана** (MoveIt2-плагин на `:100`):

```bash
# Терминал 2 — Gazebo + MoveIt2 на дисплее 0
DISPLAY=:99 ros2 launch tiago_gazebo tiago_gazebo.launch.py \
  is_public_sim:=True moveit:=True rviz:=False

# Терминал 3 — RViz с плагином MoveIt2 на дисплее 1
DISPLAY=:100 ros2 launch tiago_moveit_config moveit_rviz.launch.py
```

Gazebo здесь — **Gazebo Classic 11** (ROS2 Humble). В контейнере уровня 2 используется **gz-sim** через `ros_gz` (ROS2 Jazzy) с пакетом `2_code/gazebo_demo`, поэтому команда запуска там другая.

**Вариант: RViz2 в двух экранах** (один источник, два независимых окна):

```bash
start_gui.sh --displays 2
DISPLAY=:99  rviz2
DISPLAY=:100 rviz2
# http://localhost:6080 и http://localhost:6081
```

**Проверка, что оба экрана подняты** (в контейнере):
```bash
DISPLAY=:99  xdpyinfo >/dev/null && echo ":99 OK"
DISPLAY=:100 xdpyinfo >/dev/null && echo ":100 OK"
netstat -tn | grep 5900        # должна быть сессия VNC
docker ps                       # на хосте: проброшены 6080-6083, 5900-5903
```

Доступны дисплеи `0–3`: Web `6080–6083`, VNC `5900–5903`. Повторный запуск `start_gui.sh` безопасен — прежние процессы дисплея останавливаются автоматически.

> **Важно:** порты `6081+` публикуются только после `Rebuild Container` — до пересборки вторая вкладка будет недоступна.

> **Примечание:** каждый Xvfb потребляет ~60 MB видеопамяти.

Порты заданы по номеру дисплея (`6080 + i`). Если `6080` на хосте занят, измените проброс портов в `.devcontainer/devcontainer.json` (блок Варианта 1: `runArgs` с `-p` и `forwardPorts`) и пересоберите контейнер.

**Как это работает:**
1. **Xvfb** — виртуальный X-сервер (дисплей `:99` / `:100` / ..., 1920x1080)
2. **x11vnc** — VNC-сервер на порту 5900 / 5901 / ...
3. **websockify** — WebSocket-proxy для noVNC на порту 6080 / 6081 / ...
4. **Fluxbox** — оконный менеджтор (позволяет перемещать окна, сворачивать)

Через noVNC в браузере вы видите виртуальный экран контейнера. Все GUI-приложения (Gazebo, RViz) рендерятся на этом экране.

`http://localhost:6080` открывает штатную страницу noVNC: соединение устанавливается автоматически, изображение подгоняется под окно браузера. Режим масштаба (None / Local Scaling / Remote Resizing) переключается в панели noVNC.

---

### Альтернатива: VNC Viewer (меньше RAM, выше FPS)

Вместо браузера можно подключиться напрямую к x11vnc через VNC-клиент.

**Плюсы:**
- Нет прослойки браузер + noVNC + websockify — экономия 200-500 MB RAM
- Нативный VNC-протокол — выше частота кадров, меньше задержка
- Те же порты, что у noVNC: 5900 (дисплей 0), 5901 (дисплей 1) и т.д.

**Бесплатные кроссплатформенные VNC-клиенты:**

| Клиент | Сайт | ОС |
|--------|------|----|
| TigerVNC | https://tigervnc.org | Linux, Windows, macOS |
| RealVNC Viewer | https://www.realvnc.com/en/connect/download/viewer/ | Linux, Windows, macOS |

**Подключение:** `localhost:5900` (или `localhost:5901` для второго дисплея).

`start_gui.sh` продолжает работать как обычно — x11vnc запущен с `-shared`, поэтому можно подключаться и через браузер, и через VNC Viewer одновременно.

---

### Прямой вывод на хост (без VNC)

Окна Gazebo и RViz появляются прямо на хосте. Для Ubuntu с дискретной NVIDIA используется профиль `teacher-ubuntu-x11-gpu.json`, для Windows — `windows-x11.json`.

#### Ubuntu + NVIDIA dGPU

```bash
bash scripts/devcontainer-mode.sh teacher
# В VS Code: Dev Containers: Rebuild Container
```

Скрипт проверяет `DISPLAY`, `nvidia-smi` и NVIDIA runtime, выполняет `xhost +local:` и копирует профиль. После пересборки:

```bash
glxinfo -B | grep -E 'OpenGL vendor|OpenGL renderer'
# OpenGL vendor string: NVIDIA Corporation
# OpenGL renderer string: NVIDIA GeForce RTX ...
nvidia-smi
```

Запуск симуляции — без `start_gui.sh`:

```bash
ros2 launch tiago_gazebo tiago_gazebo.launch.py is_public_sim:=True
```

Для TIAGo `GZ_RENDER_ENGINE` не задаётся: используется Gazebo Classic 11.

Возврат к режиму учеников:

```bash
bash scripts/devcontainer-mode.sh students
# Rebuild Container
```

#### Windows + VcXsrv

1. Установите [VcXsrv](https://sourceforge.net/projects/vcxsrv/) и запустите XLaunch:
   - `Multiple windows`;
   - `Display number: -1`;
   - `Start no client`;
   - `Disable access control`.
2. Разрешите VcXsrv в Windows Firewall для частных сетей.
3. В PowerShell из корня проекта:
   ```powershell
   .\scripts\windows-devcontainer-mode.ps1 vcxsrv
   ```
4. **Rebuild Container**.
5. Проверка внутри контейнера:
   ```bash
   xdpyinfo | head -n 3
   rviz2
   ```

Возврат к VNC:

```powershell
.\scripts\windows-devcontainer-mode.ps1 students
```

#### Типичные ошибки

- `cannot open display :N` — не выполнен `xhost +local:` или неверный `DISPLAY`.
- `cannot open display host.docker.internal:0` — VcXsrv не запущен или включён access control.
- `glxinfo` показывает `llvmpipe`/`Mesa Intel` — проверьте `--gpus all`, `NVIDIA_DRIVER_CAPABILITIES=all`, `__NV_PRIME_RENDER_OFFLOAD=1`, `__GLX_VENDOR_LIBRARY_NAME=nvidia`.

## Быстрый старт
После того как вы настроили окружение, проверьте его работу. Все команды выполняются в **контейнере**:

> **Перед каждым запуском.** `tiago_gazebo.launch.py` поднимает Gazebo, `controller_manager`, контроллеры и ROS-стек.
> Второй запуск, пока предыдущий ещё не завершился, **не сработает**: Gazebo не поднимется, контроллеры
> (`controller_manager`) не загрузятся, и режимы манипуляции/навигации будут «пустыми».
> Всегда дожидайтесь полного останова (Ctrl+C), затем проверьте:
> ```bash
> ros2 node list                                              # должно быть пусто
> ps aux | grep -E "gzserver|gzclient|move_group" | grep -v grep   # пусто
> ```
> Если процессы остались — завершите их (`pkill -f gzserver; pkill -f gzclient; pkill -f move_group`) и запускайте заново.

### Запуск симуляции в Gazebo
Перед запуском — убедитесь, что `start_gui.sh` запущен в соседнем терминале (если вы используете первый вариант запуска).
```bash
ros2 launch tiago_gazebo tiago_gazebo.launch.py is_public_sim:=True
```

### Запуск навигации (Nav2)
```bash
# moveit:=False — не поднимать лишний стек MoveIt, если манипуляция не нужна
ros2 launch tiago_gazebo tiago_gazebo.launch.py \
  is_public_sim:=True navigation:=True moveit:=False
```

### Запуск навигации + SLAM
```bash
ros2 launch tiago_gazebo tiago_gazebo.launch.py \
  is_public_sim:=True navigation:=True slam:=True moveit:=False
```
SLAM-карта строится **только при движении робота**: без перемещения и сканирования лидаром карта
останется пустой. После запуска подайте движение (или задайте goal в RViz: 2D Goal Pose):
```bash
ros2 topic pub -r 10 /mobile_base_controller/cmd_vel_unstamped \
  geometry_msgs/msg/Twist '{linear: {x: 0.2}, angular: {z: 0.3}}'
```
Проверка, что карта появилась: `ros2 topic echo /map --once`.
Остановить движение: `Ctrl+C` в терминале с `topic pub`.

### Запуск манипуляции через MoveIt2
```bash
# Симуляция + MoveIt2 (moveit:=True — значение по умолчанию)
ros2 launch tiago_gazebo tiago_gazebo.launch.py is_public_sim:=True moveit:=True

# RViz с плагином MoveIt2 (отдельный терминал)
ros2 launch tiago_moveit_config moveit_rviz.launch.py
```

### Полный стек: навигация + манипуляция
```bash
ros2 launch tiago_gazebo tiago_gazebo.launch.py \
  is_public_sim:=True navigation:=True moveit:=True
```

> **Важно про пакеты.** В TIAGo нет отдельных launch-пакетов `tiago_navigation` и `tiago_moveit` (и нет `tiago_nav_bringup.launch.py`).
> `tiago_navigation` и `tiago_2dnav` — это **мета-пакеты** (зависимости, без launch-файлов).
> Пакета `tiago_moveit` не существует — конфигурация MoveIt2 лежит в `tiago_moveit_config`.
> Все режимы включаются **аргументами одного** `tiago_gazebo.launch.py`: `navigation`, `slam`, `moveit`, `end_effector`, `rviz` и т.д.
> Полный список аргументов: `ros2 launch tiago_gazebo tiago_gazebo.launch.py --show-arguments`.

### ⚠️ Типичные ошибки при запуске режимов

| Симптом | Причина | Решение |
|---------|---------|---------|
| `spawner-... process has died ... exit code 1` (для `arm_controller`, `mobile_base_controller` и др.) | `controller_manager` не поднялся — Gazebo не стартовал, обычно из-за незавершённого предыдущего запуска | Полностью остановить предыдущий launch, проверить `ps aux \| grep gzserver`, перезапустить |
| `[play_motion2_executor]: PlayMotion2 is busy` / `Joint Trajectory failed` | Контроллеры не загружены (см. строку выше) | То же: чистый перезапуск |
| `[arm_tucker]: Failed to tuck arm after 5 tries` | Следствие отсутствия контроллеров | То же |
| `[move_group]: Failed to read controllers from /controller_manager/list_controllers` | То же | То же |
| `[move_group]: Failed to load sensor: pointcloud_octomap_updater` | Не установлен `ros-humble-moveit-ros-perception` (плагин октомапа) | Обновить контейнер (Rebuild); пакет добавлен в Dockerfile |
| SLAM запущен, но карта не строится | Робот не двигается | Подать `cmd_vel` или goal в RViz (см. выше) |
| `process has died ... exit code -11` для `move_group`/`gzclient` при остановке | SIGSEGV при завершении по Ctrl+C — косметика, не причина сбоя | Игнорировать, если стек работал до остановки |

### ⚠️ `diagnostic_aggregator` — ROS1 пакет, отсутствующий в ROS2

Пакет `diagnostic_aggregator` (из стека `ros-perception/diagnostics`) **не был портирован в ROS2 Humble**. PAL Robotics использует его во внутренних launch-файлах:

- `tiago_bringup/launch/twist_mux.launch.py` — закомментирован
- `omni_base_bringup/launch/twist_mux.launch.py` — закомментирован
- `pmb2_bringup/launch/twist_mux.launch.py` — закомментирован

**Назначение:** `diagnostic_aggregator::add_analyzer` загружает YAML-конфиг с иерархией анализаторов (`AnalyzerGroup`, `GenericAnalyzer`), группирует diagnostic статусы от компонентов (джойстик, twist_mux) и публикует агрегированный результат в `/diagnostics`.

**Почему не критичен для симуляции:** twist_mux продолжает работать без aggregator'а — теряется только визуализация диагностики в RViz (вкладка Diagnostics). На управление колёсами не влияет.

Если потребуется полноценная реализация:
1. Создать пакет `diagnostic_aggregator` (ROS2-совместимый), реализующий `add_analyzer`, который загружает analyzers из YAML и публикует в `/diagnostics`.
2. Раскомментировать узлы в трёх launch-файлах выше.
3. Проверить совместимость формата `twist_mux_analyzers.yaml` с новым API.

### ⚠️ `moveit_ros_control_interface` — не доступен через apt для Humble

Пакет `moveit_ros_control_interface` (ROS2-интеграция MoveIt с `ros2_control`) **не выпущен в виде deb-пакета для ROS2 Humble**. Он автоматически собирается из исходников `moveit2` (sparse checkout) скриптом `ros2_ws/fetch_external.sh` при первом запуске контейнера.

**Где используется:** `tiago_moveit_config/config/controllers/*.yaml` — все конфиги контроллеров.

**Статус:** работает — `Ros2ControlManager` загружается, все контроллеры (arm, torso, head, gripper, ft_sensor, mobile_base) конфигурируются и активируются.

## 🧪 Примеры лабораторных работ для студентов
На основе TIAGo можно построить следующие учебные задания:

| Тема | Описание | Используемые источники |
|------|----------|------------------------|
| Введение в ROS2 | Создание узлов, топиков, сервисов, действий | №4, №6 |
| Навигация | Построение карты, планирование маршрута, избегание препятствий | №4, №5, №11 |
| Манипуляция | Планирование траекторий, захват объектов, Pick-and-Place | №4, №6, №10 |
| Восприятие | Распознавание объектов, семантическая сегментация | №4, №12 |
| Интеграция | Объединение навигации и манипуляции в комплексном сценарии | №4, №5, №11 |

## 📝 Лицензия
Этот проект использует ПО PAL Robotics, распространяемое под лицензией Apache 2.0. Подробности см. в официальной документации.

## 🤝 Вклад в проект
Если вы нашли ошибку или хотите дополнить документацию, создайте Issue или Pull Request в этом репозитории.

## 📧 Контакты
Официальная поддержка PAL Robotics: support@pal-robotics.com

Сообщество ROS: answers.ros.org

После выполнения всех шагов вы окажетесь в готовом окружении с TIAGo и сможете начать использовать робота в своих проектах и демонстрациях! 🚀
