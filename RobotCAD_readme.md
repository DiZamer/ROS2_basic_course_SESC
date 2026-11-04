# Запуск FreeCAD с RobotCAD в контейнере ROS 2 Jazzy

## Проблема

При работе с RobotCAD в связке «FreeCAD AppImage на хосте + ROS 2 в Docker» возникает ошибка при создании controller/broadcaster:

```text
KeyError: 'type'
...
params[param_name]['type_fc'] = wb_constants.ROS2_CONTROLLERS_PARAMS_TO_FRECAD_PROP_MAP[param['type']]
```

## Причина

FreeCAD, запущенный на хосте, не видит Python-модули и конфигурации контроллеров (`ros2_controllers`), которые находятся внутри Docker-контейнера. Официальная документация RobotCAD также указывает, что **FreeCAD AppImage не входит в список поддерживаемых сред** для работы с ROS-функционалом.

## Решение

Запускать FreeCAD AppImage **внутри** Docker-контейнера, где установлен ROS 2, с явным указанием путей к Python-модулям ROS 2 через параметр `--module-path`.

## Предварительные требования

- Открыт Dev Container курса с ROS 2 Jazzy.
- В контейнере установлен пакет `ros-jazzy-ros2-controllers`. Он уже добавлен в [`.devcontainer/Dockerfile`](.devcontainer/Dockerfile); после обновления конфигурации выполните **Rebuild Container**.
- Файл `FreeCAD_1.1.3-Linux-x86_64-py311.AppImage` лежит в корне проекта, в `/workspaces/ROS2_basic_course_SESC/`.

## Шаги

### 1. Проверить AppImage в контейнере

```bash
cd /workspaces/ROS2_basic_course_SESC
ls -lh FreeCAD_1.1.3-Linux-x86_64-py311.AppImage
chmod +x FreeCAD_1.1.3-Linux-x86_64-py311.AppImage
```

### 2. Активировать окружение ROS 2

```bash
source /opt/ros/jazzy/setup.bash
```

Проверьте, что `PYTHONPATH` содержит пути ROS 2:

```bash
printf '%s\n' "$PYTHONPATH"
```

### 3. Подготовить GUI для контейнера

Для VNC-варианта запустите виртуальный дисплей:

```bash
start_gui.sh
export DISPLAY=:99
```

Если используется прямой X11 или GPU-вариант, шаг с `start_gui.sh` не нужен, но `DISPLAY` должен указывать на рабочий X-сервер.

### 4. Запустить FreeCAD AppImage

```bash
cd /workspaces/ROS2_basic_course_SESC
./FreeCAD_1.1.3-Linux-x86_64-py311.AppImage \
  --appimage-extract-and-run \
  --module-path ${PYTHONPATH//:/' --module-path '}
```

Что делают параметры:

- `--appimage-extract-and-run` — принудительно распаковывает и запускает AppImage, избегая проблем с FUSE и правами доступа;
- `--module-path ...` — добавляет пути Python-модулей ROS 2 в путь поиска FreeCAD, благодаря чему RobotCAD находит `ros2_controllers` и связанные пакеты.

После этого окно выбора controller/broadcaster в RobotCAD открывается без ошибок, и становится доступен полный список контроллеров из ROS 2 Jazzy.

## Проверка

Убедитесь, что пакеты контроллеров установлены в контейнере:

```bash
ros2 pkg list | grep ros2_controllers
```

Если после запуска ошибка сохраняется:

- проверьте, что `source /opt/ros/jazzy/setup.bash` выполнен в том же терминале;
- проверьте, что `PYTHONPATH` не пуст;
- убедитесь, что версия RobotCAD совместима с версией `ros2_controllers` в контейнере;
- проверьте, что AppImage запускается именно внутри контейнера, а не на хосте.

## Примечания

- AppImage весит около 783 МБ и не коммитится в Git; он исключён через `.gitignore` (`FreeCAD*.AppImage`).
- Не запускайте FreeCAD на хосте для работы с ROS-функциями RobotCAD: он не увидит модули контейнера.
- GUI FreeCAD в headless-контейнере требует запущенного дисплея. Для VNC используйте `start_gui.sh` и `DISPLAY=:99`.
- Для реального робота и TIAGo действуют отдельные правила безопасности: не запускайте команды движения из CAD или RobotCAD.
- Если AppImage отсутствует, `ls` завершится ошибкой; скачайте файл в корень проекта или укажите фактический путь.

## Связанные материалы

- [Статья курса: RobotCAD](2_knowledge/robotcad.md)
- [Содержание занятия 4](1_lecture/lecture-v2_content_04_robotcad_v1.md)
- [Практика занятия 4](2_practice/practice-v2_04_robotcad_v1.md)
- [Домашняя работа занятия 4](2_homework/homework-v2_04_robotcad_v1.md)
- [Dev Container курса](.devcontainer/Dockerfile)

## Источники

- [RobotCAD upstream](https://github.com/drfenixion/freecad.robotcad)
- [FreeCAD AppImage](https://www.freecad.org/downloads.php)
- [ROS 2 Jazzy](https://docs.ros.org/en/jazzy/)
