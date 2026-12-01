# NVIDIA GPU + X11 в DevContainer — конфигурация и диагностика

Документ описывает режим преподавателя на Ubuntu: нативный X11 и дискретная NVIDIA.

По умолчанию активен **VNC-профиль для учеников**. Режим NVIDIA включается скриптом:

```bash
bash scripts/devcontainer-mode.sh teacher
```

Затем в VS Code: **Dev Containers: Rebuild Container**.

Вернуться к ученикам:

```bash
bash scripts/devcontainer-mode.sh students
# Rebuild Container
```

---

## Рабочая конфигурация

Профиль: `.devcontainer/profiles/teacher-ubuntu-x11-gpu.json`.

Ключевые настройки:

```jsonc
"mounts": [
  "source=/tmp/.X11-unix,target=/tmp/.X11-unix,type=bind"
],
"runArgs": [
  "--privileged",
  "--shm-size=1g",
  "--network=host",
  "--gpus", "all"
],
"containerEnv": {
  "QT_X11_NO_MITSHM": "1",
  "DISPLAY": "${localEnv:DISPLAY}",
  "GZ_RENDER_ENGINE": "ogre2",
  "NVIDIA_DRIVER_CAPABILITIES": "all",
  "__NV_PRIME_RENDER_OFFLOAD": "1",
  "__GLX_VENDOR_LIBRARY_NAME": "nvidia"
},
"forwardPorts": []
```

`DISPLAY` берётся из хоста автоматически. `GZ_RENDER_ENGINE=ogre2` нужен для gz-sim (уровень 2); для TIAGo (Gazebo Classic) эта переменная не задаётся.

---

## Как работает рендер

На ноутбуках с гибридной графикой X-сервер обычно работает на встроенной Intel, а NVIDIA используется через PRIME offload. Профиль явно направляет OpenGL в NVIDIA:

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

`MESA_LOADER_DRIVER_OVERRIDE=zink` в актуальном профиле **не используется**: на проверенной конфигурации он приводил к `DRI3 not available`, тогда как PRIME offload работает.

---

## Требования на хосте

- native Docker Engine (`docker-ce`), не Docker Desktop;
- NVIDIA-драйвер;
- `nvidia-container-toolkit`;
- работающий X-сервер (`echo $DISPLAY`);
- `xhost` из `x11-xserver-utils`.

Проверка:

```bash
nvidia-smi
docker run --rm --gpus all nvidia/cuda:12.8.0-runtime-ubuntu22.04 nvidia-smi
```

Если GPU не виден:

```bash
sudo nvidia-ctk runtime configure --runtime=docker
sudo systemctl restart docker
docker context use default
```

---

## Диагностика

### 1. X11

```bash
echo $DISPLAY
ls -la /tmp/.X11-unix
xhost
```

Скрипт `teacher` выполняет `xhost +local:`. При необходимости вручную:

```bash
xhost +local:
```

### 2. GPU в контейнере

```bash
nvidia-smi
echo $NVIDIA_DRIVER_CAPABILITIES
echo $__NV_PRIME_RENDER_OFFLOAD
echo $__GLX_VENDOR_LIBRARY_NAME
```

Ожидаемо: `nvidia-smi` показывает дискретную GPU, переменные заданы.

### 3. OpenGL

```bash
glxinfo -B
```

Если `llvmpipe`:

- проверьте `--gpus all`;
- проверьте `NVIDIA_DRIVER_CAPABILITIES=all`;
- проверьте `__NV_PRIME_RENDER_OFFLOAD=1` и `__GLX_VENDOR_LIBRARY_NAME=nvidia`.

Если `Mesa Intel`:

- приложение не подхватило PRIME offload;
- проверьте, что профиль активен: `bash scripts/devcontainer-mode.sh status`.

### 4. Проверка GUI

```bash
gui_check.sh
```

Скрипт проверяет X-дисплей, OpenGL и запуск `rviz2`.

### 5. Проверка симуляции

```bash
nvidia-smi
```

Во время работы Gazebo/RViz2 в списке процессов должны быть `gz sim gui`, `gzserver`, `rviz2` или `FreeCAD`.

---

## Типичные ошибки

| Симптом | Причина | Решение |
| --- | --- | --- |
| `nvidia-smi: not found` | Нет `--gpus all` или NVIDIA runtime | Проверить профиль и `nvidia-container-toolkit` |
| `cannot open display :N` | Нет доступа к X11 | `xhost +local:`, проверить `DISPLAY` |
| `glxinfo` показывает `llvmpipe` | Не сработал PRIME offload | Проверить три NVIDIA-переменные |
| `glxinfo` показывает `Mesa Intel` | Используется встроенная графика | `__GLX_VENDOR_LIBRARY_NAME=nvidia` |
| `DRI3 not available` при `zink` | Zink не подходит на этой конфигурации | Использовать PRIME offload, не zink |
| Gazebo падает/чёрный экран | Неверный движок рендера | Для Jazzy: `GZ_RENDER_ENGINE=ogre2`; для TIAGo переменная не нужна |
| Окно не появляется | Неверный `DISPLAY` | `echo $DISPLAY` на хосте, `DISPLAY=${localEnv:DISPLAY}` в профиле |

---

## Связанные документы

- [`README.md`](README.md) — запуск TIAGo.
- [`../../start_options_and_GUI.md`](../../start_options_and_GUI.md) — все режимы GUI.
- [`../.bash scripts/devcontainer-mode.sh`](../.bash scripts/devcontainer-mode.sh) — переключение профилей.
