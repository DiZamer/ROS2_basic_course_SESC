# Домашняя работа-v2 13: интерфейсы собственной модели

## Цель

Добавить в личный проект робота пакет `my_robot_interfaces` с типами для статуса, команды режима и длительной задачи. Собрать пакет и доказать через ROS 2 CLI, что типы доступны.

## Связь с темой занятия

На занятии 13 студент создал учебный пакет `my_robot_interfaces` с `SensorStatus`, `SetSensorMode` и `Calibrate`. Дома он переносит тот же подход в личную модель: описывает поля, которые понадобятся узлам на занятиях 14–23.

## Предварительные требования

- Выполнены домашние задания 7–11: существует `~/my_robot/ros2_ws` и пакет `my_robot_core`.
- Открыт Dev Container Jazzy; команды `ros2`, `colcon` доступны.
- ROS 2 не устанавливается на хост.
- Имя `my_robot_interfaces` не занято в личном workspace.

## Шаг к виртуальной модели робота

В модели появляется слой контрактов: сообщение о состоянии робота, команда включения виртуального сенсора и действие калибровки. Эти типы станут основой для узлов, параметров, launch и симуляции.

## Шаги

### Шаг 1. Создать пакет интерфейсов

```bash
cd ~/my_robot/ros2_ws/src
ros2 pkg create --build-type ament_cmake --license Apache-2.0 my_robot_interfaces
cd my_robot_interfaces
mkdir -p msg srv action
```

### Шаг 2. Описать типы модели

`msg/RobotStatus.msg`:

```text
std_msgs/Header header
string robot_name
string mode
bool sensor_enabled
float32 battery_percent
```

`srv/SetMode.srv`:

```text
string mode
---
bool success
string message
```

`action/Dock.action`:

```text
float32 target_x
float32 target_y
---
bool success
string message
---
float32 distance_left
```

Поля должны отражать реальные данные модели. Не добавляйте поле, если не можете объяснить его единицы и назначение.

### Шаг 3. Настроить manifest и сборку

Проверьте `package.xml` и добавьте только отсутствующие строки:

```xml
<buildtool_depend>ament_cmake</buildtool_depend>
<build_depend>rosidl_default_generators</build_depend>
<exec_depend>rosidl_default_runtime</exec_depend>
<depend>std_msgs</depend>
<member_of_group>rosidl_interface_packages</member_of_group>
```

Замените содержимое `CMakeLists.txt` на приведённый вариант:

```cmake
find_package(ament_cmake REQUIRED)
find_package(rosidl_default_generators REQUIRED)
find_package(std_msgs REQUIRED)

rosidl_generate_interfaces(${PROJECT_NAME}
  "msg/RobotStatus.msg"
  "srv/SetMode.srv"
  "action/Dock.action"
  DEPENDENCIES std_msgs
)

ament_export_dependencies(rosidl_default_runtime)
ament_package()
```

### Шаг 4. Собрать и проверить

```bash
cd ~/my_robot/ros2_ws
colcon build --packages-select my_robot_interfaces
source install/setup.bash
ros2 interface package my_robot_interfaces
ros2 interface show my_robot_interfaces/msg/RobotStatus
ros2 interface show my_robot_interfaces/srv/SetMode
ros2 interface show my_robot_interfaces/action/Dock
```

### Шаг 5. Зафиксировать контракт в дневнике

Добавьте в `~/my_robot/diary.md`:

- имя пакета и трёх типов;
- назначение каждого поля;
- единицы числовых полей;
- какой узел будет публиковать или использовать тип;
- что ещё не проверено.

### Шаг 6. Сохранить в Git

```bash
cd ~/my_robot
git status --short
git add ros2_ws/src/my_robot_interfaces diary.md
git commit -m "Add robot interface contracts"
```

Не добавляйте `build/`, `install/` и `log/`.

## Ожидаемый результат

- `ros2 interface package my_robot_interfaces` показывает три типа.
- `ros2 interface show` печатает поля из файлов.
- В дневнике объяснено назначение и единицы полей.
- Изменения сохранены в личном Git-репозитории.

## Вопросы для самопроверки

1. Почему `RobotStatus` использует `std_msgs/Header`, а `SetMode` — нет?
2. Чем `.action` отличается от `.srv` по структуре и назначению?
3. Что произойдёт с потребителем, если изменить имя поля в `.msg`?
4. Почему пакет интерфейсов собирается отдельно от `my_robot_core`?

## Критерии оценки

- пакет создан официальным генератором, а не копированием каталога;
- все три файла указаны в `CMakeLists.txt`;
- сборка завершается без ошибок;
- типы видны через `ros2 interface`;
- поля описаны в дневнике с единицами и потребителем;
- в Git нет сгенерированных каталогов.

## Типичные ошибки

| Симптом | Причина | Исправление |
| --- | --- | --- |
| Тип не найден | Не выполнен `source` в текущем терминале | `source ~/my_robot/ros2_ws/install/setup.bash` |
| Ошибка `rosidl` | Файл не указан в `CMakeLists.txt` | Добавить путь в `rosidl_generate_interfaces` |
| Нет `Header` | Нет зависимости `std_msgs` | Добавить `std_msgs` в manifest и `DEPENDENCIES` |
| Сборка идёт не тот пакет | Команда выполнена не из корня workspace | Перейти в `~/my_robot/ros2_ws` |
| Изменения не видны в узле | Зависимый пакет не пересобран | Пересобрать интерфейсы и узел |

## Ссылки

- [`2_knowledge/interfaces.md`](../2_knowledge/interfaces.md)
- [`practice-v2_13_interfaces_v1.md`](../2_practice/practice-v2_13_interfaces_v1.md)
- [`2_code/interfaces_demo/`](../2_code/interfaces_demo/)
- [ROS 2 Jazzy: About ROS 2 interfaces](https://docs.ros.org/en/jazzy/Concepts/About-ROS-Interfaces.html)
- [ROS 2 Jazzy: Creating custom interfaces](https://docs.ros.org/en/jazzy/Tutorials/Beginner-Client-Libraries/Custom-ROS2-Interfaces.html)
