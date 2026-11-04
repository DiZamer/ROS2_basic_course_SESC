# Интерфейсы ROS 2 — собственные `.msg`, `.srv` и `.action`

## Коротко

Интерфейс — это контракт типа данных между узлами. `.msg` описывает сообщение для topic, `.srv` — запрос и ответ service, `.action` — цель, результат и промежуточный feedback action. Собственный интерфейс нужен, когда стандартных типов `std_msgs`, `geometry_msgs` или `sensor_msgs` не хватает для данных конкретного робота.

## Что это

В ROS 2 интерфейс хранится в отдельном пакете и описывается текстовым файлом. Из описания генератор создаёт код для Python и C++, поэтому publisher и subscriber, client и server, action client и server используют одинаковую структуру полей.

Три вида файлов:

| Файл | Для какого механизма | Что описывает |
| --- | --- | --- |
| `msg/SensorStatus.msg` | topic | поля одного сообщения |
| `srv/SetSensorMode.srv` | service | request, разделитель `---`, response |
| `action/Calibrate.action` | action | goal, разделитель `---`, result, `---`, feedback |

Имя типа складывается из имени пакета и имени файла: `my_robot_interfaces/msg/SensorStatus`, `my_robot_interfaces/srv/SetSensorMode`, `my_robot_interfaces/action/Calibrate`.

## Зачем нужно

Стандартные типы покрывают общие случаи: строку, скорость, изображение, скан лидара. Но у конкретного робота появляются собственные данные: режим сенсора, команда калибровки, состояние виртуального захвата. Если передавать их строкой или набором чисел без контракта, потребитель не сможет надёжно проверить поля и единицы.

Собственный интерфейс решает три задачи:

- фиксирует имена и типы полей;
- позволяет инструментам ROS 2 проверить совместимость publisher и subscriber;
- даёт единый тип для Python- и C++-узлов, CLI и документации.

Интерфейс не заменяет проектную договорённость о смысле полей. Тип `float32 distance` не сообщает, в каких единицах измерено расстояние и в каком frame. Эти правила фиксируют в README пакета и комментариях к полям.

## Аналогия

Интерфейс похож на бланк документа. В бланке заранее определены поля: «дата», «номер», «подпись». Обе стороны заполняют и читают один и тот же бланк, поэтому не путают дату с номером. Если в бланк добавили поле, нужно обновить шаблон у всех участников.

Аналогия ограничена: ROS 2 проверяет типы полей, но не проверяет физический смысл значения. Бланк может быть заполнен формально правильно и при этом содержать неверные данные.

## Как работает в ROS 2

Пакет интерфейсов — это обычный `ament_cmake`-пакет с файлами в каталогах `msg/`, `srv/` и `action/`. При сборке `rosidl` генерирует исходный код сообщений. Другие пакеты объявляют зависимость от пакета интерфейсов и импортируют сгенерированные классы.

```mermaid
flowchart LR
    A["msg/SensorStatus.msg"] --> B["rosidl_generate_interfaces"]
    B --> C["Python-класс SensorStatus"]
    B --> D["C++-класс SensorStatus"]
    C --> E["publisher / subscriber"]
    D --> E
```

Порядок работы:

1. Создать пакет интерфейсов.
2. Описать поля в `.msg`, `.srv` или `.action`.
3. Добавить зависимости `rosidl_default_generators` и `rosidl_default_runtime`.
4. Вызвать `rosidl_generate_interfaces` в `CMakeLists.txt`.
5. Собрать пакет и проверить типы через `ros2 interface`.
6. Импортировать тип в узле и пересобрать зависимые пакеты.

Пакет интерфейсов лучше держать отдельно от пакета узлов. Тогда несколько приложений могут использовать один контракт, а изменение типа не требует пересборки всего workspace.

## Схема

```text
my_robot_interfaces/
├── package.xml
├── CMakeLists.txt
├── msg/
│   └── SensorStatus.msg
├── srv/
│   └── SetSensorMode.srv
└── action/
    └── Calibrate.action
```

## Команды

### Создать пакет интерфейсов

```bash
cd ~/ros2_ws/src
ros2 pkg create --build-type ament_cmake --license Apache-2.0 my_robot_interfaces
```

`ament_cmake` обязателен: генераторы `rosidl` работают через CMake, а не через Python-шаблон.

### Собрать и подключить пакет

```bash
cd ~/ros2_ws
colcon build --packages-select my_robot_interfaces
source install/setup.bash
```

`--packages-select` собирает только нужный пакет. После `source` типы становятся доступны в текущей shell-сессии.

### Посмотреть интерфейсы

```bash
ros2 interface list | grep my_robot_interfaces
ros2 interface show my_robot_interfaces/msg/SensorStatus
ros2 interface show my_robot_interfaces/srv/SetSensorMode
ros2 interface package my_robot_interfaces
```

- `list` показывает доступные типы;
- `show` выводит поля выбранного типа;
- `package` перечисляет интерфейсы одного пакета.

### Проверить использование в узле

```bash
ros2 topic list -t
ros2 service list -t
ros2 action list -t
```

Флаг `-t` показывает тип рядом с именем интерфейса. Это первый шаг проверки, что узел использует ожидаемый контракт.

## Код

### `msg/SensorStatus.msg`

```text
std_msgs/Header header
string sensor_name
bool enabled
float32 rate_hz
```

Поле `header` берётся из `std_msgs`, поэтому пакет должен зависеть от `std_msgs`. Для собственного интерфейса с `Header` добавьте зависимость в `package.xml` и в вызов генератора.

### `srv/SetSensorMode.srv`

```text
bool enable
---
bool success
string message
```

До `---` идёт request, после — response. Клиент заполняет `enable`, сервер возвращает `success` и пояснение.

### `action/Calibrate.action`

```text
int32 steps
---
bool success
---
int32 current_step
```

Первая часть — goal, вторая — result, третья — feedback. В action ровно два разделителя `---`.

### `package.xml`

```xml
<buildtool_depend>ament_cmake</buildtool_depend>
<build_depend>rosidl_default_generators</build_depend>
<exec_depend>rosidl_default_runtime</exec_depend>
<depend>std_msgs</depend>
<member_of_group>rosidl_interface_packages</member_of_group>
```

`member_of_group` помечает пакет как пакет интерфейсов. Без него инструменты могут не найти сгенерированные типы.

### `CMakeLists.txt`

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

Список файлов в `rosidl_generate_interfaces` должен совпадать с фактическими файлами в каталогах.

### Использование в Python-узле

```python
from my_robot_interfaces.msg import SensorStatus

msg = SensorStatus()
msg.sensor_name = 'front_lidar'
msg.enabled = True
msg.rate_hz = 10.0
publisher.publish(msg)
```

После изменения интерфейса пересоберите пакет интерфейсов и зависимые пакеты. Иначе Python может импортировать старую версию класса.

## Ожидаемый результат

После сборки команда

```bash
ros2 interface show my_robot_interfaces/msg/SensorStatus
```

печатает поля `header`, `sensor_name`, `enabled`, `rate_hz`. В `ros2 topic list -t` поток, использующий этот тип, отображается как `my_robot_interfaces/msg/SensorStatus`. Узел-потребитель импортирует тот же класс без ошибки `ModuleNotFoundError`.

## Типичные ошибки

| Симптом | Причина | Что проверить |
| --- | --- | --- |
| `ros2 interface show` не находит тип | Пакет не собран или overlay не подключён | `colcon build`, `source install/setup.bash` |
| `ModuleNotFoundError` в Python | Зависимый пакет не пересобран после изменения интерфейса | Пересобрать пакет интерфейсов и узел |
| Ошибка генерации `rosidl` | Файл не указан в `CMakeLists.txt` или неверный путь | Список `rosidl_generate_interfaces` |
| Не собирается поле `Header` | Нет зависимости `std_msgs` | `package.xml` и `DEPENDENCIES` |
| Клиент и сервер не соединяются | Разные имена или типы service | `ros2 service list -t` с обеих сторон |
| Action не принимает goal | Неверное число разделителей `---` | Формат `.action`: goal, result, feedback |
| Имя типа не совпадает | Опечатка в имени пакета или файла | Имя пакета и имя файла без расширения |

Имена полей в ROS 2 используют строчные буквы, цифры и подчёркивания. Не начинайте имя с цифры и не используйте дефисы.

## Связанные темы

- [`topics.md`](topics.md) — поток сообщений и message type.
- [`services.md`](services.md) — request, response и service server.
- [`actions.md`](actions.md) — goal, feedback, result и cancel.
- [`packages.md`](packages.md) — устройство пакета и зависимости.
- [`colcon.md`](colcon.md) — сборка workspace и выбор пакетов.

## Источники

- [ROS 2 Jazzy: About ROS 2 interfaces](https://docs.ros.org/en/jazzy/Concepts/About-ROS-Interfaces.html)
- [ROS 2 Jazzy: Creating custom interfaces](https://docs.ros.org/en/jazzy/Tutorials/Beginner-Client-Libraries/Custom-ROS2-Interfaces.html)
- [ROS 2 Jazzy: Creating an action](https://docs.ros.org/en/jazzy/Tutorials/Intermediate/Creating-an-Action.html)
- [rosidl_default_generators](https://docs.ros.org/en/jazzy/p/rosidl_default_generators/)

## Далее рекомендуется

- Прочитать [`topics.md`](topics.md) и [`services.md`](services.md), чтобы увидеть, где применяются `.msg` и `.srv`.
- Разобрать [`actions.md`](actions.md) перед созданием собственного `.action`.
- Повторить [`colcon.md`](colcon.md), если пакет интерфейсов не находится после сборки.
- Перейти к практике занятия 13: создать пакет `my_robot_interfaces`, собрать его и проверить типы через `ros2 interface`.
