# Запуск и вывод GUI

Документ описывает вывод графики из Dev Container курса: режим учеников по умолчанию, режим преподавателя Ubuntu + NVIDIA dGPU и режим Windows + VcXsrv.

Короткая выжимка — в [`README.md`](README.md). Уровень 3 (TIAGo) — в [`3_Robot/TIAgo_humble/README.md`](3_Robot/TIAgo_humble/README.md).

---

## 1. Как устроены режимы

VS Code Dev Containers читает **только** `.devcontainer/devcontainer.json`. Файла `devcontainer_prod.json` больше нет: вместо него используются профили в `.devcontainer/profiles/`.

| Профиль | Для кого | Что делает |
| --- | --- | --- |
| `students-vnc.json` | все ученики, по умолчанию | Xvfb + x11vnc + noVNC внутри контейнера |
| `teacher-ubuntu-x11-gpu.json` | преподаватель на Ubuntu | нативный X11 + дискретная NVIDIA |
| `windows-x11.json` | ученики Windows с VcXsrv | нативный X11 через `host.docker.internal:0` |

Активный конфиг переключается скриптом:

```bash
bash scripts/devcontainer-mode.sh students   # версия для учеников
bash scripts/devcontainer-mode.sh teacher    # Ubuntu X11 + NVIDIA dGPU
bash scripts/devcontainer-mode.sh windows    # Windows + VcXsrv
bash scripts/devcontainer-mode.sh status     # текущий режим
bash scripts/devcontainer-mode.sh check      # проверка, что активен students
```

После переключения выполните **Dev Containers: Rebuild Container**.

Скрипт меняет только два файла:

- `.devcontainer/devcontainer.json`
- `3_Robot/TIAgo_humble/.devcontainer/devcontainer.json`

Перед `git push` выполните:

```bash
bash scripts/devcontainer-mode.sh students
git status
```

Для защиты от случайного push установите хук один раз:

```bash
bash scripts/install-git-hooks.sh
```

---

## 2. Режим учеников — VNC/браузер (по умолчанию)

Работает на Windows и Linux без X11-сервера на хосте. VcXsrv не нужен.

### Запуск

```bash
start_gui.sh
```

В браузере на хосте откройте:

```text
http://localhost:6080
```

`start_gui.sh` запускается внутри контейнера и только в одном экземпляре. При повторном запуске выводится `Error: start_gui.sh is already running.` — остановите текущий (`Ctrl+C`) и запустите снова.

### Два экрана

```bash
start_gui.sh --displays 2
```

| Дисплей | `DISPLAY` | VNC | Web |
| --- | --- | --- | --- |
| 0 | `:99` | 5900 | 6080 |
| 1 | `:100` | 5901 | 6081 |
| 2 | `:101` | 5902 | 6082 |
| 3 | `:102` | 5903 | 6083 |

Пример:

```bash
start_gui.sh --displays 2

DISPLAY=:99  rviz2
DISPLAY=:100 ros2 run turtlesim turtlesim_node
```

Gazebo + RViz2:

```bash
DISPLAY=:99 ros2 launch gazebo_demo gazebo.launch.py rviz_display:=:100
```

### Проверка

```bash
DISPLAY=:99 gui_check.sh
```

Скрипт проверяет X-дисплей, OpenGL, запуск `rviz2`, окно `rviz2` и HTTP-доступ к noVNC.

---

## 3. Режим преподавателя — Ubuntu X11 + NVIDIA dGPU

Даёт аппаратный рендеринг Gazebo/RViz2/FreeCAD на дискретной NVIDIA.

### Требования на хосте

- native Docker Engine (docker-ce), не Docker Desktop;
- NVIDIA-драйвер и `nvidia-container-toolkit`;
- работающий X-сервер (`echo $DISPLAY` не пустой);
- утилита `xhost` (`x11-xserver-utils`).

Проверка GPU:

```bash
nvidia-smi
docker run --rm --gpus all nvidia/cuda:12.8.0-runtime-ubuntu22.04 nvidia-smi
```

### Включение

```bash
bash scripts/devcontainer-mode.sh teacher
```

Затем в VS Code: **Dev Containers: Rebuild Container**.

Скрипт:

- проверяет `DISPLAY`, `nvidia-smi` и NVIDIA runtime;
- выполняет `xhost +local:`;
- копирует `teacher-ubuntu-x11-gpu.json` в активные конфиги.

### Как устроен GPU-рендер

Профиль использует NVIDIA PRIME offload:

```text
NVIDIA_DRIVER_CAPABILITIES=all
__NV_PRIME_RENDER_OFFLOAD=1
__GLX_VENDOR_LIBRARY_NAME=nvidia
```

Проверка внутри контейнера:

```bash
glxinfo -B | grep -E 'OpenGL vendor|OpenGL renderer'
```

Ожидаемый результат:

```text
OpenGL vendor string: NVIDIA Corporation
OpenGL renderer string: NVIDIA GeForce RTX 5060 Laptop GPU/PCIe/SSE2
```

Если видите `llvmpipe` или `Mesa Intel`, проверьте переменные окружения и наличие `--gpus all`.

### Запуск приложений

`start_gui.sh` не нужен: окна идут прямо на X-сервер хоста.

```bash
rviz2
ros2 launch gazebo_demo gazebo.launch.py
```

Для gz-sim используется `GZ_RENDER_ENGINE=ogre2`.

Проверка загрузки GPU:

```bash
nvidia-smi
```

В списке процессов должны быть `gz sim gui`, `gzserver`, `rviz2` или `FreeCAD`.

### Возврат к режиму учеников

```bash
bash scripts/devcontainer-mode.sh students
```

И снова **Rebuild Container**.

---

## 4. Windows + VcXsrv

Нужен только тем ученикам, кто хочет окна прямо на Windows. По умолчанию используется VNC, и VcXsrv не требуется.

### VcXsrv

1. Установите [VcXsrv](https://sourceforge.net/projects/vcxsrv/).
2. Запустите **XLaunch**:
   - `Multiple windows`;
   - `Display number: 0` (именно `0`: профиль использует `host.docker.internal:0`, порт 6000);
   - `Start no client`;
   - включите `Disable access control`.
3. Разрешите VcXsrv в Windows Firewall для частных сетей.

Важно: пункты `Multiple windows`, `Display number: 0`, `Start no client`, `Disable access control` выбираются в окне **XLaunch** на Windows, а не вводятся в терминал контейнера. VcXsrv должен оставаться запущенным — при его закрытии GUI-приложения в контейнере перестанут подключаться.

### Переключение конфигурации

Если проект открыт из WSL (типичный вариант курса), переключение удобнее делать из **WSL-терминала хоста**:

```bash
bash scripts/devcontainer-mode.sh windows
bash scripts/devcontainer-mode.sh status
```

Если используете Windows PowerShell, запускайте `.cmd`-обёртку (обходит ExecutionPolicy):

```powershell
cd \\wsl.localhost\Ubuntu\home\ubuntu\Coding\ROS2_basic_course_SESC
.\scripts\windows-devcontainer-mode.cmd vcxsrv
```

При запуске `.ps1` напрямую может потребоваться:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\windows-devcontainer-mode.ps1 vcxsrv
```

Затем в VS Code: **Dev Containers: Rebuild Container**.

Проверка внутри контейнера:

```bash
echo $DISPLAY                                  # host.docker.internal:0
getent hosts host.docker.internal
DISPLAY=host.docker.internal:0 xdpyinfo | head -n 3
rviz2
ros2 run turtlesim turtlesim_node
```

Ожидаемо: `xdpyinfo` подключается, окна появляются на Windows отдельными окнами.

### Возврат к VNC

Из WSL-терминала хоста:

```bash
bash scripts/devcontainer-mode.sh students
```

Или в Windows PowerShell:

```powershell
.\scripts\windows-devcontainer-mode.cmd students
```

Затем в VS Code: **Dev Containers: Rebuild Container**.

### Если не работает

- `cannot open display host.docker.internal:0` — VcXsrv не запущен, включён access control или выбран другой номер дисплея (нужен `:0`, порт 6000).
- Окно не появляется — проверьте Windows Firewall и что XLaunch слушает порт 6000.
- `getent hosts host.docker.internal` не резолвится — проверьте, что используется Docker Desktop и контейнер запущен.
- Не запускайте контейнер с `--gpus all` на Windows: профиль `windows-x11.json` этого не требует.

---

## 5. Движок Gazebo

| Режим | Профиль | `GZ_RENDER_ENGINE` |
| --- | --- | --- |
| VNC/браузер, CPU | `students-vnc.json` | `ogre` |
| Ubuntu X11 + NVIDIA | `teacher-ubuntu-x11-gpu.json` | `ogre2` |
| Windows + VcXsrv | `windows-x11.json` | не задан, по умолчанию |
| TIAGo (Gazebo Classic) | все профили | не используется |

---

## 6. TIAgo

TIAgo использует ту же схему профилей в `3_Robot/TIAgo_humble/.devcontainer/profiles/`:

```bash
bash scripts/devcontainer-mode.sh teacher
# Rebuild Container из папки TIAgo_humble
```

Для TIAgo `GZ_RENDER_ENGINE` не задаётся: там Gazebo Classic 11.

---

## 7. FreeCAD и RobotCAD

В main-контейнере Jazzy предустановлены FreeCAD 1.1.3 и RobotCAD main (v12.10.6). `freecad` использует текущий `DISPLAY`, поэтому работает во всех режимах:

```bash
# VNC
start_gui.sh
DISPLAY=:99 freecad

# Ubuntu X11 + NVIDIA
bash scripts/devcontainer-mode.sh teacher
# Rebuild Container
freecad

# Windows + VcXsrv
# PowerShell:
.\scripts\windows-devcontainer-mode.cmd vcxsrv
# Rebuild Container
freecad
```

Проверка:

```bash
freecad --version
freecadcmd --version
freecad_check.sh
```

`freecad_check.sh` проверяет версию, addon RobotCAD, загрузку верстака `CrossWorkbench` и появление отдельного окна. Подробности — [`RobotCAD_readme.md`](RobotCAD_readme.md).

---

## 8. Диагностика

Общая проверка GUI:

```bash
gui_check.sh
```

Проверка NVIDIA:

```bash
nvidia-smi
glxinfo -B | grep -E 'OpenGL vendor|OpenGL renderer'
```

Проверка X11:

```bash
xdpyinfo | head -n 3
xwininfo -root -tree | head
```

### Если `start_gui.sh` не запускается

Сначала проверьте, что скрипт вообще исполняется:

```bash
bash start_gui.sh
```

Если `./scripts/devcontainer-mode.sh` выдаёт `Permission denied`, это потеря execute-бита (ZIP-архив или WSL `/mnt/c`). Запускайте через `bash`:

```bash
bash scripts/devcontainer-mode.sh status
bash scripts/devcontainer-mode.sh students
```

`start_gui.sh` теперь сам создаёт `/tmp/.X11-unix` и ждёт готовности Xvfb, x11vnc и noVNC. Логи:

```bash
tail -n 50 /tmp/xvfb-99.log
tail -n 50 /tmp/x11vnc-99.log
tail -n 50 /tmp/websockify-99.log
```

x11vnc запускается без `-quiet`, поэтому его ошибки попадают в `/tmp/x11vnc-99.log`. Если появилось `Error: start_gui.sh is already running.`, остановите старый экземпляр (`Ctrl+C`) перед новым запуском.

Если в логе Xvfb:

```text
_XSERVTransmkdir: ERROR: euid != 0
```

значит контейнер собран со старым `start_gui.sh` или каталог не создался. Пересоберите контейнер; вручную:

```bash
mkdir -p /tmp/.X11-unix && chmod 1777 /tmp/.X11-unix
```

Если в логе websockify:

```text
Failed to connect to localhost:5900: Connection refused
```

x11vnc не поднялся. Смотрите `/tmp/x11vnc-99.log`; новый `start_gui.sh` не запускает websockify, пока порт 5900 не откроется.

### Типичные ошибки

| Ошибка | Причина | Исправление |
| --- | --- | --- |
| `cannot open display :N` | Нет доступа к X-серверу | `xhost +local:` на хосте, проверить `echo $DISPLAY` |
| `cannot open display host.docker.internal:0` | VcXsrv не запущен / access control | Запустить XLaunch, включить `Disable access control` |
| `Wayland display server detected` | VS Code/Wayland экспортирует `WAYLAND_DISPLAY` | Обновить `start_gui.sh` (сбрасывает переменную) или `unset WAYLAND_DISPLAY` перед запуском |
| `Permission denied` при `./scripts/...` | Нет execute-бита (ZIP, WSL `/mnt/c`) | `bash scripts/devcontainer-mode.sh ...` |
| `_XSERVTransmkdir: euid != 0` | Нет `/tmp/.X11-unix` | Rebuild с новым `start_gui.sh`; вручную `mkdir -p /tmp/.X11-unix && chmod 1777 /tmp/.X11-unix` |
| `rviz2 could not connect to display :99` | `start_gui.sh` не запущен | Сначала `start_gui.sh`, затем `rviz2` в другом терминале |
| `Failed to connect to localhost:5900` | x11vnc не поднялся | Смотреть `/tmp/x11vnc-99.log`; Rebuild с новым `start_gui.sh` |
| `code 404` в websockify | favicon/статика браузера | Не критично, если WebSocket подключается |
| `glxinfo` показывает `llvmpipe` | Нет GPU/PRIME env | Проверить `--gpus all`, `NVIDIA_DRIVER_CAPABILITIES=all`, `__NV_PRIME_RENDER_OFFLOAD=1` |
| `glxinfo` показывает `Mesa Intel` | Используется встроенная графика | Проверить `__GLX_VENDOR_LIBRARY_NAME=nvidia` |
| Окно не появляется в браузере | `start_gui.sh` не запущен | Запустить `start_gui.sh`, открыть `http://localhost:6080` |
| Порт 6080 занят | Другой контейнер/сервис | Остановить старый контейнер или изменить порт в профиле |
| `Package '...' not found` | Overlay не подключён | **Rebuild Container** |
| Gazebo падает / чёрный экран | Неверный движок рендера | VNC: `ogre`; NVIDIA: `ogre2` |

---

## 9. Шпаргалка

```bash
# Ученики, VNC
bash scripts/devcontainer-mode.sh students
start_gui.sh
DISPLAY=:99 rviz2

# Преподаватель, Ubuntu X11 + NVIDIA
bash scripts/devcontainer-mode.sh teacher
# Rebuild Container
rviz2
nvidia-smi

# Windows + VcXsrv
# PowerShell:
.\scripts\windows-devcontainer-mode.cmd vcxsrv
# Rebuild Container
rviz2

# FreeCAD + RobotCAD (в любом режиме)
freecad
freecad_check.sh

# Перед push
bash scripts/devcontainer-mode.sh students
bash scripts/devcontainer-mode.sh check
git status
```
