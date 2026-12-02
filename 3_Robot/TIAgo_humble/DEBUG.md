# DEBUG — журнал анализа ошибок и доработок TIAGo

Журнал ведёт ИИ-агент (opencode). Сюда записываются: анализ ошибок, установленные причины, внесённые исправления и доработки проекта.
Записи добавляются **в конец файла** (хронологический порядок).

## Формат записи

- **Дата** — когда проводился разбор.
- **Симптом** — что наблюдалось (команда, ошибка, лог).
- **Причина** — установлена по логам, файлам, сравнением конфигураций.
- **Исправление** — что изменено.
- **Файлы** — затронутые пути (`file:line`).
- **Статус** — применено / требует Rebuild / наблюдение.

---

## 2026-09-28 — postCreate-регрессия и починка сборки контейнера

**Симптом.** `postCreateCommand from devcontainer.json failed with exit code 127`:
```
exec: "bash -lc 'source ...'": stat ...: no such file or directory
```

**Причина.** `postCreateCommand` был задан JSON-**массивом** (`["bash -lc '...'"]`). Массив в Dev Container Spec — exec-форма (argv): первый элемент считается путём к исполняемому файлу, поэтому CLI искал файл с именем, равным всей строке команды. В истории VS Code прежние рабочие версии всегда были строкой.

**Исправление.**
- Логика вынесена в скрипты `.devcontainer/post_create.sh` (одноразовая подготовка: `src/` + overlay в `~/.bashrc`) и `.devcontainer/post_start.sh` (`vcs import`, `fetch_external.sh`, `rosdep`, `colcon build`, идемпотентно).
- В `devcontainer.json` и `devcontainer_prod.json` `postCreateCommand`/`postStartCommand` заданы **строками**, вызывающими эти скрипты.
- Убрана висячая запятая после `forwardPorts` (была в исходнике).

**Файлы.** `3_Robot/TIAgo_humble/.devcontainer/{post_create.sh,post_start.sh,devcontainer.json,devcontainer_prod.json}`, `README.md`, `gitignore_TIAgo.md`, `nvidia_gpu-x11_conf.md`, `TIAgo_configuration.md`, `2_knowledge/docker_devcontainer.md`, `1_slides/lecture_02_container_git.md`, `1_lecture/lecture_plan_02_container_git.md`.

**Статус.** Применено.

---

## 2026-09-28 — Двухэкранный запуск Gazebo и RViz2 (Вариант 1)

**Симптом.** При `start_gui.sh --displays 2` и команде `DISPLAY=:99 ros2 launch tiago_gazebo ...` и Gazebo, и встроенный RViz2 оказывались на первом экране; вторая вкладка пустая.

**Причина.** `tiago_gazebo.launch.py` поднимает Gazebo и RViz2 вместе, оба наследуют `DISPLAY=:99`. У PAL-пакета нет аргумента `rviz_display`/`additional_env` (править PAL нельзя).

**Исправление (вариант C, без нового пакета).**
- `rviz:=False` отключает встроенный/навигационный RViz (флаг `rviz` общий — `CommonArgs.rviz`); RViz2 запускается отдельно:
  `DISPLAY=:100 rviz2 -d /workspaces/TIAgo_humble/ros2_ws/install/tiago_gazebo/share/tiago_gazebo/config/tiago_sim.rviz`.
- Сценарии «навигация + два экрана» и «манипуляция + два экрана» задокументированы.

**Файлы.** `README.md` (раздел «Две вкладки»), `start_options_and_GUI.md`, комментарий Варианта 1 в обоих `devcontainer*.json`.

**Статус.** Применено.

---

## 2026-09-29 — Режимы навигации/SLAM/манипуляции: разбор логов запусков

**Симптомы.**
- «Навигация + SLAM» запустила Gazebo и RViz2, но карта не строилась.
- «Манипуляция» запустилась с ошибками без режима манипуляции.

**Причина (по `~/.ros/log`, запуск манипуляции `2026-09-29-05-32-46-...-11601`).**
- Gazebo в этом запуске **не стартовал** (`gzserver`/`gzclient` отсутствуют среди процессов) — предыдущий запуск ещё не завершился. Следствие: не поднялся `controller_manager`, и все 7 спейвнеров упали (`exit code 1`):
  `arm_controller`, `ft_sensor_controller`, `mobile_base_controller`, `gripper_controller`, `joint_state_broadcaster`, `head_controller`, `torso_controller`.
- Без контроллеров `play_motion2` не выполнил траекторию: `PlayMotion2 is busy`, `Joint Trajectory failed`, `[arm_tucker]: Failed to tuck arm after 5 tries`.
- `[move_group]: Failed to read controllers from /controller_manager/list_controllers within 3 seconds` — то же следствие.
- SLAM (запуск `05-31-33-...-9055`): стек поднялся корректно (`sync_slam_toolbox_node`, `map_saver`, `amcl`, контроллеры; arm/torso goal reached success). Карта не строится, потому что **робот не двигался** — SLAM Toolbox создаёт карту только при движении и сканировании.
- `process has died ... exit code -11` у `move_group`/`gzclient` — **SIGSEGV при завершении по Ctrl+C**, не причина сбоя (в логе аккуратное `signal_handler(SIGINT)`).

**Исправление (документация).**
- Предупреждение о полном останове предыдущего launch перед новым (`ros2 node list` пусто, `ps aux | grep gzserver` пусто).
- Для навигации/SLAM — `moveit:=False` (не поднимать лишний стек).
- Для SLAM — команда подачи движения и проверка `ros2 topic echo /map --once`.
- Добавлена таблица «Типичные ошибки при запуске режимов».

**Файлы.** `README.md` («Быстрый старт», «Типичные ошибки»), `start_options_and_GUI.md`.

**Статус.** Применено.

---

## 2026-09-29 — Дефект контейнера: плагин `pointcloud_octomap_updater`

**Симптом.** При запуске с sensor manager (параметры `octomap_updater.*` в `/tmp/launch_params_*`):
```
[ERROR] ... Failed to load sensor: `pointcloud_octomap_updater`
[ERROR] ... Exception while loading octomap updater 'occupancy_map_monitor/PointCloudOctomapUpdater'
```

**Причина.** `tiago_moveit_config/config/sensors_3d.yaml` требует плагин `occupancy_map_monitor/PointCloudOctomapUpdater`. Пакет `ros-humble-moveit-ros-perception`, который его регистрирует, **не установлен** (в образе есть только `moveit-ros-occupancy-map-monitor`). Отсутствовал в **обоих** — и в fork, и в оригинале. Срабатывает только при `use_sensor_manager:=True` (по умолчанию `False`, `common.py:109-113`).

**Исправление.** В Dockerfile добавлен `ros-humble-moveit-ros-perception`.

**Файлы.** `.devcontainer/Dockerfile:58`.

**Статус.** Требует **Rebuild Container**.

---

## 2026-09-29 — Сравнение оригинала (`ROS2_course_ini`) и fork (`ROS2_basic_course_SESC`)

**Вопрос.** Не потеряны ли в fork пакеты / не сконфигурированы ли иначе, раз «в оригинале команды работали, а в fork перестали».

**Метод.** Рекурсивное сравнение `ros2_ws` и `.devcontainer` двух проектов.

**Результат сравнения.**

| Что сравнивалось | Результат |
|---|---|
| `ros2_ws/tiago.repos` | Идентичен (19 репозиториев) |
| `ros2_ws/src/` — состав | Идентичен (19 пакетов) |
| `ros2_ws/src/` — содержимое файлов | Побайтово идентично (`diff -r` без отличий) |
| Коммиты PAL-пакетов (HEAD) | Совпадают все |
| `moveit_ros_control_interface` | Содержимое идентично; отличается только git-remote (оригинал → `ROS2_short_course`, fork → `ROS2_basic_course_SESC`) |
| `ros2_ws/install/` — состав | Идентичен (54 записи, 43 пакета) |
| `ros2_ws/build/` — собрано пакетов | Идентично (43) |
| `fetch_external.sh`, `patch_twist_mux.py` | Идентичны |
| `sensors_3d.yaml`, `move_group.launch.py` | Идентичны |

**Реальные расхождения.**

| Область | Оригинал | Fork |
|---|---|---|
| `Dockerfile` | без `moveit-ros-perception`; `COPY ros2_ws/...` | + `ros-humble-moveit-ros-perception`, `x11-utils`, `xterm`; `COPY .devcontainer/...` |
| `start_gui.sh`, `novnc_index.html` | базовая версия | улучшенные (идемпотентность, `--displays`, noVNC-редирект) |
| `README.md` | те же неверные команды (`tiago_navigation nav2_bringup.launch.py`, `tiago_moveit moveit.launch.py`) | команды исправлены на флаги `tiago_gazebo.launch.py` |
| `devcontainer.json` | `"image": "tiago_humble:gpu"` | сборка из Dockerfile |

**Вывод.** Fork **не потерял пакеты и не переконфигурирован**: `src/`, PAL-конфиги, `install/`, `build/`, `tiago.repos` идентичны оригиналу. Причины симптомов — в **процессе запуска** (неверные команды, незавершённый Gazebo), а не в fork. `pointcloud_octomap_updater` отсутствовал в обоих, исправлен в Dockerfile.

**Статус.** Анализ выполнен; исправление octomap требует Rebuild.

---

## 2026-12-01 — регрессия GUI: активный Вариант 5 и возврат к VNC

**Симптом.** Контейнер не запускается на Windows; на Ubuntu rviz2 не открывается. В `devcontainer.json` активен Вариант 5 (`--gpus all`, `DISPLAY=:1`, X11-mount), хотя документация обещает Вариант 1 (VNC).

**Причина.** Коммит `8119c33` переключил активные `devcontainer.json` на Вариант 5, а `devcontainer_prod.json` и документацию оставил на Варианте 1. Позже конфиги разошлись. Вариант 5 требует Linux + X11 + NVIDIA toolkit и не работает на Windows; VNC-вариант не требует ничего, кроме Docker.

**Исправление.**
- Активный `devcontainer.json` снова VNC для учеников.
- Вместо `devcontainer_prod.json` — профили `students-vnc.json`, `teacher-ubuntu-x11-gpu.json`, `windows-x11.json` в `.devcontainer/profiles/`.
- Добавлен `scripts/devcontainer-mode.sh` (`students` / `teacher` / `windows` / `status` / `check`).
- Добавлены Windows-скрипты `scripts/windows-devcontainer-mode.*`.
- Добавлен pre-push hook, блокирующий teacher-конфиг в Git.
- `teacher`-профиль: `--gpus all`, `--network=host`, X11 mount, `DISPLAY=${localEnv:DISPLAY}`, `NVIDIA_DRIVER_CAPABILITIES=all`, PRIME offload NVIDIA. `MESA_LOADER_DRIVER_OVERRIDE=zink` не используется: на проверенной машине он даёт `DRI3 not available`.
- Добавлены `gui_check.sh`, `mesa-utils`, `xauth`, `dbus-x11`.
- `devcontainer_prod.json` удалён; ссылки в документации обновлены.
- Ошибочно tracked артефакты `3_Robot/TIAgo_humble/build|install|log` удалены из Git.

**Проверено.** VNC: rviz2, turtlesim, `gazebo_demo` с `GZ_RENDER_ENGINE=ogre`. Teacher: `glxinfo` показывает NVIDIA RTX 5060, rviz2 и Gazebo используют GPU (`nvidia-smi`). Windows-эмуляция VcXsrv: rviz2 через `host.docker.internal:0`. TIAgo: VNC rviz2 и Gazebo Classic; teacher-профиль использует NVIDIA.

**Статус.** Применено.

---

## 2026-12-01 — FreeCAD 1.1.3 и RobotCAD в main-контейнере

**Задача.** Нужен рабочий FreeCAD с addon RobotCAD внутри main-контейнера Jazzy, во всех режимах GUI.

**Решение.**
- В `.devcontainer/Dockerfile` добавлен multi-stage build: скачивание официального FreeCAD 1.1.3 AppImage с проверкой SHA256, распаковка в `/opt/freecad`.
- Добавлена обёртка `/usr/local/bin/freecad`: подключает ROS2, передаёт `PYTHONPATH` как `--module-path`, запускает `/opt/freecad/AppRun`.
- Добавлен `/usr/local/bin/freecadcmd`.
- RobotCAD main (commit `d2e3a3b`, v12.10.6) клонируется в `~/.local/share/FreeCAD/Mod/freecad.robotcad`.
- В FreeCAD Python предустановлены `urdf_parser_py`, `xmltodict`, `pycollada`, `PyQt5`, `lxml`, чтобы addon не пытался ставить их из сети.
- `freecad_check.sh` проверяет версию, addon, загрузку `CrossWorkbench` и отдельное окно.

**Проверено.**
- VNC: FreeCAD 1.1.3, `CrossWorkbench`, окно, открытие `.FCStd`.
- Teacher X11 + NVIDIA: `glxinfo` показывает RTX 5060, FreeCAD в `nvidia-smi`.
- Windows-эмуляция VcXsrv: FreeCAD и RobotCAD через `host.docker.internal:0`.
- `freecadcmd -c "import freecad.cross"` работает без сети.

**Стоимость.** main-образ вырос примерно до 12 ГБ. FreeCAD добавлен только в main-контейнер, не в TIAgo.

**Статус.** Применено.

---

## 2026-12-01 — RobotCAD NewRobot из Assembly на FreeCAD 1.1.3

**Симптом.**
```
File ".../robot_proxy.py", line 1538, in get_assembly_elements
    if root_grounded_joint_of_root_assembly.ObjectToGround.Name in [r2_name_path[0], r2_name_path[1]]:
IndexError: list index out of range
```
и `Not suited object (Assembly_robot001) to create robot link` при `NewRobot` из Assembly.

**Причина.** RobotCAD v9.6.0 читал `Reference1[1][0]`/`Reference2[1][0]` в формате FreeCAD 1.0. В FreeCAD 1.1 структура Assembly-ссылок изменилась: путь объекта содержит имя объекта-владельца. Без него `split('.')` даёт список из одного элемента, а код обращается к `[1]`.

**Исправление.**
- RobotCAD обновлён с `v9.6.0` до main `d2e3a3bd6186491db39bc08ec7034a1ce90cd88b` (v12.10.6).
- В main появилась `get_assembly_reference_as_in_fc_1_0()`, которая для FreeCAD 1.1 собирает ссылку как `Object.Name + '.' + Reference[1][0]`.
- Dockerfile фиксирует этот commit через `git fetch --depth 1 <sha>`.
- Проверено: `CrossWorkbench` загружается, `freecad_check.sh` проходит.

**Файлы.** `.devcontainer/Dockerfile`, `RobotCAD_readme.md`, документация занятия 4.

**Статус.** Требует **Rebuild Container**. После пересборки закрыть и заново открыть FreeCAD, затем повторить `NewRobot`.

---

## 2026-12-01 — Windows build: apt mirror response mixup

**Симптом.** На Windows Docker Desktop сборка падает на `apt-get update`:
```
File has unexpected size (19315644 != 1808488). Mirror sync in progress?
```
для `noble/main amd64 Packages`, хотя 19.3 МБ — размер `noble/universe Packages`. Похожая ошибка для `packages.ros.org`. Шаг `ADD FreeCAD` при этом отменяется BuildKit.

**Причина.** Сбой HTTP-pipelining/кэширования apt: ответы зеркал перепутались. Это не ошибка FreeCAD и не неверный SHA256.

**Исправление.** В оба Dockerfile добавлен `/etc/apt/apt.conf.d/99course-apt`:
```
Acquire::http::Pipeline-Depth "0";
Acquire::https::Pipeline-Depth "0";
Acquire::http::No-Cache "true";
Acquire::https::No-Cache "true";
Acquire::Retries "5";
```
Перед `apt-get update` очищаются `/var/lib/apt/lists/*`.

**Проверено.** `docker build --network=host` на Ubuntu: apt-стадия и установка ROS-пакетов проходят, сборка доходит до FreeCAD/RobotCAD и завершается успешно.

**Статус.** Требует **Rebuild Container** на Windows.

---

## 2026-12-01 — WSL: Xvfb/x11vnc не стартуют, Permission denied у скриптов

**Симптомы.**
```
_XSERVTransmkdir: ERROR: euid != 0, directory /tmp/.X11-unix will not be created
Failed to connect to localhost:5900: [Errno 111] Connection refused
rviz2: could not connect to display :99
```
и `Permission denied` при `./scripts/devcontainer-mode.sh`.

**Причина.**
- В WSL/контейнере отсутствовал `/tmp/.X11-unix`; Xvfb не может создать его от пользователя `ubuntu`.
- `start_gui.sh` запускал websockify сразу после x11vnc, не дожидаясь открытия порта 5900.
- ZIP-архив и WSL `/mnt/c` теряют execute-бит у `scripts/*.sh`.

**Исправление.**
- `start_gui.sh` создаёт `/tmp/.X11-unix` с правами 1777.
- Добавлены ожидания готовности Xvfb (`xdpyinfo`) и портов x11vnc/noVNC (`netstat`).
- Логи: `/tmp/xvfb-99.log`, `/tmp/x11vnc-99.log`, `/tmp/websockify-99.log`.
- В оба Dockerfile добавлено создание `/tmp/.X11-unix` от root.
- Документация переведена на `bash scripts/...`; добавлен раздел про Permission denied.
- `gui_check.sh` проверяет X11-сокет, порт 5900 и noVNC.

**Проверено.** В контейнере удалён `/tmp/.X11-unix`; `start_gui.sh` создал каталог, поднял Xvfb/x11vnc/noVNC; `gui_check.sh` прошёл; повторный запуск не создаёт дубли.

**Статус.** Требует **Rebuild Container** и обновления рабочей копии.

---

## 2026-12-02 — Корневые build/install и дубль overlay TIAGo

**Симптом.** В `3_Robot/TIAgo_humble` одновременно существовали `build/`, `install/`, `log/`, `src/` в корне и в `ros2_ws/`. Контейнер мог подключать корневой overlay вместо штатного.

**Причина.** `post_create.sh` и `post_start.sh` вычисляли workspace как корень репозитория и запускали `colcon build` оттуда (`post_start.sh:47`). Colcon рекурсивно находил пакеты в `ros2_ws/src` — это подтверждает `log/build_2026-09-28_17-24-15/logger_all.log:9` и `build/tiago_robot/CMakeCache.txt:296` — и складывал артефакты в корень. Корневой `src/` при этом создавался пустым: `vcs import` не срабатывал, потому что `tiago.repos` уже лежал в `ros2_ws`, а скрипты не использовали `set -e` и продолжали сборку.

**Исправление.**
- Удалены корневые `build/`, `install/`, `log/`, `src/`.
- `post_create.sh` и `post_start.sh` теперь используют `WS=/workspaces/$WS_BASENAME/ros2_ws` для `src/`, `install/`, `tiago.repos`, `fetch_external.sh` и `colcon build`.
- `post_start.sh` идемпотентно удаляет из `~/.bashrc` устаревшую строку `source /workspaces/TIAgo_humble/install/setup.bash` и добавляет строку для `ros2_ws/install/setup.bash`.

**Файлы.** `.devcontainer/post_create.sh`, `.devcontainer/post_start.sh`, `DEBUG.md`.

**Статус.** Применено. Для уже созданного контейнера достаточно перезапуска (сработает `postStartCommand`); при необходимости — Rebuild Container.

---

## Дальнейшие шаги

1. **Rebuild Container** — применить `ros-humble-moveit-ros-perception` из Dockerfile.
2. Запускать режимы чисто и последовательно, флагами (`navigation:=True`, `slam:=True`, `moveit:=True`), с полным остановом предыдущего launch.
3. Для SLAM — подавать движение, проверять `/map`.
