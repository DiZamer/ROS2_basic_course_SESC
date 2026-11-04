# Практика-v2 13: собственный пакет интерфейсов

## Цель

Создать в Dev Container Jazzy пакет `my_robot_interfaces` с собственными `.msg`, `.srv` и `.action`, собрать его и проверить типы через `ros2 interface`.

## Предварительные требования

- Открыт общий Dev Container уровня 2 с ROS 2 Jazzy.
- Доступны `ros2`, `colcon`, `rosidl_default_generators`.
- Workspace `~/ros2_ws` существует или создаётся на шаге 1.
- Имя `my_robot_interfaces` не занято в `~/ros2_ws/src`.

## Что получится

- пакет `my_robot_interfaces` с тремя типами;
- успешная сборка `colcon build`;
- вывод `ros2 interface show` с ожидаемыми полями;
- сообщение, опубликованное через CLI с собственным типом.

## Шаг 1. Создать пакет интерфейсов (5 минут)

```bash
mkdir -p ~/ros2_ws/src
cd ~/ros2_ws/src
ros2 pkg create --build-type ament_cmake --license Apache-2.0 my_robot_interfaces
cd my_robot_interfaces
mkdir -p msg srv action
```

`--build-type ament_cmake` обязателен: генераторы `rosidl` работают через CMake.

## Шаг 2. Описать три интерфейса (10 минут)

Создайте `msg/SensorStatus.msg`:

```text
std_msgs/Header header
string sensor_name
bool enabled
float32 rate_hz
```

Создайте `srv/SetSensorMode.srv`:

```text
bool enable
---
bool success
string message
```

Создайте `action/Calibrate.action`:

```text
int32 steps
---
bool success
---
int32 current_step
```

В `.srv` ровно один разделитель `---`, в `.action` — два: goal, result, feedback.

## Шаг 3. Настроить package.xml (7 минут)

Откройте `package.xml` и проверьте, что в нём есть следующие строки. Добавьте только отсутствующие, чтобы не дублировать теги:

```xml
<buildtool_depend>ament_cmake</buildtool_depend>
<build_depend>rosidl_default_generators</build_depend>
<exec_depend>rosidl_default_runtime</exec_depend>
<depend>std_msgs</depend>
<member_of_group>rosidl_interface_packages</member_of_group>
```

`std_msgs` нужен из-за поля `Header`. Без `member_of_group` инструменты могут не найти пакет интерфейсов.

## Шаг 4. Настроить CMakeLists.txt (8 минут)

Замените содержимое `CMakeLists.txt` на приведённый вариант, чтобы не оставить второй `ament_package()`:

```cmake
find_package(ament_cmake REQUIRED)
find_package(rosidl_default_generators REQUIRED)
find_package(std_msgs REQUIRED)

rosidl_generate_interfaces(${PROJECT_NAME}
  "msg/SensorStatus.msg"
  "srv/SetSensorMode.srv"
  "action/Calibrate.action"
  DEPENDENCIES std_msgs
)

ament_export_dependencies(rosidl_default_runtime)
ament_package()
```

Список файлов должен совпадать с фактическими именами. Если файл не указан, тип не сгенерируется.

## Шаг 5. Собрать и проверить (7 минут)

```bash
cd ~/ros2_ws
colcon build --packages-select my_robot_interfaces
source install/setup.bash
ros2 interface package my_robot_interfaces
ros2 interface show my_robot_interfaces/msg/SensorStatus
ros2 interface show my_robot_interfaces/srv/SetSensorMode
ros2 interface show my_robot_interfaces/action/Calibrate
```

Ожидаемый результат: команды печатают поля `header`, `sensor_name`, `enabled`, `rate_hz`; для service — `enable`, `success`, `message`; для action — `steps`, `success`, `current_step`.

## Шаг 6. Опубликовать сообщение через CLI (3 минуты)

В первом терминале:

```bash
cd ~/ros2_ws
source install/setup.bash
ros2 topic echo /sensor_status my_robot_interfaces/msg/SensorStatus --once
```

Во втором терминале:

```bash
cd ~/ros2_ws
source install/setup.bash
ros2 topic pub --once /sensor_status my_robot_interfaces/msg/SensorStatus \
  "{sensor_name: front_lidar, enabled: true, rate_hz: 10.0}"
```

Ожидаемый результат: `echo` печатает сообщение с `sensor_name: front_lidar`, `enabled: true`, `rate_hz: 10.0`. Поле `header` остаётся со значениями по умолчанию.

## Проверка результата

- `ros2 interface package my_robot_interfaces` перечисляет три типа.
- `ros2 interface show` печатает ожидаемые поля.
- `ros2 topic echo` получает сообщение собственного типа.
- В `src/my_robot_interfaces` нет файлов, созданных вручную вместо генератора.

## Вопросы студентам

1. Почему пакет интерфейсов создаётся как `ament_cmake`, а не `ament_python`?
2. Что произойдёт, если добавить файл `.msg`, но не указать его в `CMakeLists.txt`?
3. Чем `.srv` отличается от `.action` по структуре?
4. Почему после изменения `.msg` нужно пересобирать зависимые пакеты?

## Типичные ошибки

| Симптом | Причина | Исправление |
| --- | --- | --- |
| `ros2 interface show` не находит тип | Пакет не собран или overlay не подключён | `colcon build`, `source install/setup.bash` |
| Ошибка `rosidl` | Файл не указан в `CMakeLists.txt` | Добавить путь в `rosidl_generate_interfaces` |
| Ошибка поля `Header` | Нет зависимости `std_msgs` | Добавить `std_msgs` в manifest и `DEPENDENCIES` |
| Пакет не виден | Команда выполнена не из корня workspace | Проверить `pwd`, собирать из `~/ros2_ws` |
| CLI не понимает тип | Опечатка в имени пакета или типа | Сверить вывод `ros2 interface package` |

## Дополнительное задание

Добавьте в `SensorStatus.msg` поле `float32 temperature_c` и пересоберите пакет. Проверьте, что `ros2 interface show` показывает новое поле. Не добавляйте поле, смысл и единицы которого не описаны.

## Ссылки

- [`2_knowledge/interfaces.md`](../2_knowledge/interfaces.md) — теория интерфейсов.
- [`2_code/interfaces_demo/`](../2_code/interfaces_demo/) — готовый пример пакета.
- [ROS 2 Jazzy: Creating custom interfaces](https://docs.ros.org/en/jazzy/Tutorials/Beginner-Client-Libraries/Custom-ROS2-Interfaces.html)
- [ROS 2 Jazzy: About ROS 2 interfaces](https://docs.ros.org/en/jazzy/Concepts/About-ROS-Interfaces.html)
- [ROS 2 Jazzy: Creating an action](https://docs.ros.org/en/jazzy/Tutorials/Intermediate/Creating-an-Action.html)
