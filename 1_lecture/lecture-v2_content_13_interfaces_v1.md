# Содержание занятия 13 · lecture-v2

## Паспорт и результат

Занятие 13 открывает второй семестр. Студент создаёт пакет собственных интерфейсов, описывает `.msg`, `.srv` и `.action`, собирает пакет и проверяет типы через ROS 2 CLI. Эти интерфейсы станут контрактами для узлов собственной модели робота.

К концу занятия студент:

- объясняет, зачем нужны собственные типы вместо строк и наборов чисел;
- различает `.msg`, `.srv` и `.action`;
- создаёт пакет интерфейсов через `ros2 pkg create --build-type ament_cmake`;
- добавляет зависимости `rosidl_default_generators` и `rosidl_default_runtime`;
- собирает пакет и проверяет типы через `ros2 interface show`;
- использует сгенерированный класс в Python-узле и знает, когда нужна пересборка.

Формат: уровень 1 — 40 минут; уровень 2 — 40 минут; уровень 3 — 40 минут; затем домашняя работа.

## Зачем свои интерфейсы

Стандартные типы покрывают общие случаи: `std_msgs/msg/String` передаёт текст, `geometry_msgs/msg/Twist` — скорость, `sensor_msgs/msg/LaserScan` — скан лидара. Но у конкретного робота появляются собственные данные: режим сенсора, команда калибровки, состояние виртуального захвата.

Если передавать такие данные строкой, потребитель не сможет проверить поля и единицы. Если использовать набор чисел без описания, придётся помнить порядок вручную. Собственный интерфейс фиксирует имена, типы и структуру. Это контракт между отправителем и получателем.

**Аналогия:** интерфейс — бланк документа. В бланке заранее определены поля, и обе стороны заполняют один и тот же шаблон. Бланк не гарантирует правильность содержания, но не даёт перепутать дату с номером.

## Три вида интерфейсов

| Файл | Механизм | Структура |
| --- | --- | --- |
| `msg/SensorStatus.msg` | topic | поля сообщения |
| `srv/SetSensorMode.srv` | service | request `---` response |
| `action/Calibrate.action` | action | goal `---` result `---` feedback |

Имя типа состоит из имени пакета и имени файла: `my_robot_interfaces/msg/SensorStatus`. Расширение `.msg`, `.srv` или `.action` в имени типа не пишется.

## Пакет интерфейсов

Пакет интерфейсов — обычный `ament_cmake`-пакет. Внутри есть каталоги `msg/`, `srv/`, `action/`, файл `package.xml` и `CMakeLists.txt`. При сборке генератор `rosidl` создаёт Python- и C++-классы.

```text
my_robot_interfaces/
├── package.xml
├── CMakeLists.txt
├── msg/SensorStatus.msg
├── srv/SetSensorMode.srv
└── action/Calibrate.action
```

Пакет интерфейсов лучше держать отдельно от пакета узлов. Тогда один контракт используют несколько приложений, а изменение типа не требует переписывать код потребителей.

## package.xml и CMakeLists.txt

В `package.xml` нужны:

- `ament_cmake` как build tool;
- `rosidl_default_generators` как build dependency;
- `rosidl_default_runtime` как exec dependency;
- `std_msgs`, если интерфейс использует `std_msgs/Header`;
- `member_of_group rosidl_interface_packages`, чтобы инструменты нашли пакет интерфейсов.

В `CMakeLists.txt` вызывается `rosidl_generate_interfaces` со списком файлов. Если файл не указан в списке, тип не будет сгенерирован. Для полей из `std_msgs` добавляется `DEPENDENCIES std_msgs`.

## Сборка и проверка

```bash
cd ~/ros2_ws
colcon build --packages-select my_robot_interfaces
source install/setup.bash
ros2 interface show my_robot_interfaces/msg/SensorStatus
ros2 interface package my_robot_interfaces
```

`--packages-select` собирает только нужный пакет. `source` подключает overlay текущей shell-сессии. `interface show` печатает поля, `interface package` перечисляет все типы пакета.

Если `ros2 interface show` не находит тип, проверьте сборку, имя пакета и подключённый overlay. Не переустанавливайте ROS 2.

## Использование в узле

```python
from my_robot_interfaces.msg import SensorStatus

msg = SensorStatus()
msg.sensor_name = 'front_lidar'
msg.enabled = True
msg.rate_hz = 10.0
publisher.publish(msg)
```

После изменения `.msg` нужно пересобрать пакет интерфейсов и зависимые пакеты. Иначе Python может импортировать старую версию класса. В `package.xml` узла добавьте зависимость от пакета интерфейсов.

## Уровень 3: интерфейсы TIAGo

В TIAGo собственные типы встречаются в `pal_msgs`, `nav2_msgs` и `moveit_msgs`. Например, `nav2_msgs/action/NavigateToPose` описывает цель навигации, feedback и result. `sensor_msgs/msg/LaserScan` — стандартный тип, но его поля и единицы важны для потребителя.

На кейсе студент находит один тип через `ros2 interface show`, объясняет его структуру и показывает, где он используется в графе. Исходники PAL не изменяются, пакеты не пересобираются.

## Типичные ошибки

| Симптом | Причина | Исправление |
| --- | --- | --- |
| Тип не найден | Пакет не собран или overlay не подключён | `colcon build`, `source install/setup.bash` |
| Ошибка генерации | Файл не указан в `CMakeLists.txt` | Добавить путь в `rosidl_generate_interfaces` |
| Нет поля `Header` | Не объявлена зависимость `std_msgs` | Добавить `std_msgs` в manifest и `DEPENDENCIES` |
| Python не импортирует тип | Зависимый пакет не пересобран | Пересобрать интерфейсы и узел |
| Клиент и сервер не соединяются | Разные имена или типы | Проверить `ros2 service list -t` |

## Связи с материалами

- Теория: [`2_knowledge/interfaces.md`](../2_knowledge/interfaces.md).
- Практика: [`2_practice/practice-v2_13_interfaces_v1.md`](../2_practice/practice-v2_13_interfaces_v1.md).
- Демонстрация: [`1_demo/demo_13_interfaces.md`](../1_demo/demo_13_interfaces.md).
- Домашняя работа: [`2_homework/homework-v2_13_interfaces_v1.md`](../2_homework/homework-v2_13_interfaces_v1.md).
- Пример пакета: [`2_code/interfaces_demo/`](../2_code/interfaces_demo/).
- Источники: [About ROS 2 interfaces](https://docs.ros.org/en/jazzy/Concepts/About-ROS-Interfaces.html), [Creating custom interfaces](https://docs.ros.org/en/jazzy/Tutorials/Beginner-Client-Libraries/Custom-ROS2-Interfaces.html), [Creating an action](https://docs.ros.org/en/jazzy/Tutorials/Intermediate/Creating-an-Action.html).
