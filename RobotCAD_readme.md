# FreeCAD и RobotCAD в Dev Container

## Что уже установлено

В main-контейнере уровня 2 (ROS2 Jazzy) предустановлены:

- **FreeCAD 1.1.3** — официальный Linux AppImage, распакован в `/opt/freecad`;
- **RobotCAD main (commit `d2e3a3b`, v12.10.6)** — addon в `~/.local/share/FreeCAD/Mod/freecad.robotcad`;
- Python-зависимости RobotCAD: `urdf_parser_py`, `xmltodict`, `pycollada`, `PyQt5`, `lxml`;
- `ros-jazzy-ros2-controllers` — контроллеры для RobotCAD.

Отдельно скачивать AppImage и устанавливать addon вручную не нужно.

## Запуск

### VNC/браузер (ученики, по умолчанию)

```bash
start_gui.sh
freecad
```

Окно FreeCAD появится на виртуальном экране в браузере `http://localhost:6080`.

### Ubuntu X11 + NVIDIA dGPU (преподаватель)

```bash
bash scripts/devcontainer-mode.sh teacher
# Rebuild Container
freecad
```

Окно появится на хосте, OpenGL идёт через дискретную NVIDIA.

### Windows + VcXsrv

```powershell
.\scripts\windows-devcontainer-mode.ps1 vcxsrv
# Rebuild Container
```

В контейнере:

```bash
freecad
```

Окно появится на Windows.

## Проверка

```bash
freecad --version
freecadcmd --version
freecad_check.sh
```

`freecad_check.sh` проверяет:

- версию FreeCAD;
- наличие addon RobotCAD;
- загрузку верстака RobotCAD (`CrossWorkbench`);
- появление отдельного окна FreeCAD;
- при передаче файла — открытие проекта:
  ```bash
  freecad_check.sh /workspaces/ROS2_basic_course_SESC/3_Robot/Sample_robot/CAD_urdf_car_with_arm.FCStd
  ```

## Как устроен запуск

`/usr/local/bin/freecad` — обёртка, которая:

1. подключает ROS2 (`/opt/ros/jazzy/setup.bash`);
2. добавляет пути `PYTHONPATH` как `--module-path` — это нужно RobotCAD для доступа к `ros2_controllers`;
3. запускает `/opt/freecad/AppRun`.

`/usr/local/bin/freecadcmd` — консольный FreeCAD для проверки версии и скриптов.

Если предустановленного `/opt/freecad` нет, обёртка ищет `FreeCAD*.AppImage` в `/workspaces/*/` и запускает его через `--appimage-extract-and-run`. Это резервный путь для старого контейнера или ручной сборки.

## RobotCAD

Внутри FreeCAD:

1. Откройте выпадающий список верстаков.
2. Выберите **RobotCAD** (внутреннее имя `CrossWorkbench`).
3. Если верстак не появился, выполните `freecad_check.sh` и проверьте вывод.

Установка через Addon Manager больше не требуется. Она остаётся запасным вариантом, если нужно обновить RobotCAD вручную:

- Edit → Preferences → Addon Manager Options → Custom repositories;
- `https://github.com/drfenixion/freecad.robotcad`, branch `main`;
- Tools → Addon Manager → RobotCAD → Install;
- перезапустить FreeCAD.

## Типичные ошибки

| Симптом | Причина | Решение |
| --- | --- | --- |
| `freecad: command not found` | Контейнер не пересобран после обновления | **Rebuild Container** |
| `cannot open display` | Не запущен дисплей | VNC: `start_gui.sh`; X11: `xhost +local:` и проверить `DISPLAY` |
| Верстак RobotCAD не виден | Addon не загрузился | `freecad_check.sh`, проверить `~/.local/share/FreeCAD/Mod/freecad.robotcad` |
| `No module named xacro` | Не подключён ROS2 | Запускайте через `freecad` (обёртка подключает ROS2) |
| Ошибки pip при старте RobotCAD | Нет сети или зависимость отсутствует | Пересобрать образ; зависимости уже ставятся в Dockerfile |
| `list index out of range` / `Not suited object (Assembly_robot001)` при NewRobot | Старый RobotCAD v9.6.0 не понимает формат Assembly-ссылок FreeCAD 1.1 | Обновить образ: в Dockerfile зафиксирован RobotCAD main `d2e3a3b`; выполнить **Rebuild Container**, закрыть и заново открыть FreeCAD |
| Медленный рендер в VNC | Программный OpenGL | Для скорости используйте `teacher`-профиль с NVIDIA |

## Примечания

- FreeCAD AppImage не коммитится в Git: он скачивается в Docker build по официальному URL и проверяется по SHA256.
- Размер main-образа увеличивается примерно на 2 ГБ.
- FreeCAD установлен только в main-контейнере Jazzy. В TIAgo-контейнере его нет.
- Не запускайте команды движения из CAD/RobotCAD на реальном роботе.

## Связанные материалы

- [Статья курса: RobotCAD](2_knowledge/robotcad.md)
- [Содержание занятия 4](1_lecture/lecture-v2_content_04_robotcad_v1.md)
- [Практика занятия 4](2_practice/practice-v2_04_robotcad_v1.md)
- [Домашняя работа занятия 4](2_homework/homework-v2_04_robotcad_v1.md)
- [Dev Container курса](.devcontainer/Dockerfile)
- [Все режимы GUI](start_options_and_GUI.md)

## Источники

- [RobotCAD upstream](https://github.com/drfenixion/freecad.robotcad)
- [FreeCAD 1.1.3 release](https://github.com/FreeCAD/FreeCAD/releases/tag/1.1.3)
- [ROS 2 Jazzy](https://docs.ros.org/en/jazzy/)
