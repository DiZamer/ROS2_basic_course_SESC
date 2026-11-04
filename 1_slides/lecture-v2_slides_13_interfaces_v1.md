---
marp: true
theme: course
class: legacy
paginate: true
size: 16:9
title: "Занятие 13: собственные интерфейсы — lecture-v2"
description: "Контракты .msg, .srv и .action: от описания до сборки и использования в ROS 2."
footer: 'ROS2 • Занятие 13 • lecture-v2 • лекция 40 мин из 120'
---


<!-- _class: lead -->
<!-- _paginate: false -->

# Собственные интерфейсы: `.msg`, `.srv`, `.action`

## Контракт данных для узлов собственного робота

<span class="tag">Лекция · 40 минут</span><span class="tag">Практика · 40 минут</span><span class="tag">TIAGo · 40 минут</span>

**Вопрос:** как договориться о структуре данных до написания узлов?

---

## Зачем стандартных типов недостаточно

<div class="grid"><div class="card"><h3>Стандартные типы</h3><code>String</code>, <code>Twist</code>, <code>LaserScan</code>, <code>Odometry</code> покрывают общие случаи.</div><div class="card"><h3>Данные модели</h3>Режим сенсора, статус батареи, команда калибровки.</div></div>

<div class="row"><div class="box">Строка без полей</div><div class="arrow">→</div><div class="box">Договорённость в голове</div><div class="arrow">→</div><div class="box">Ошибки чтения</div></div>

<div class="call">Собственный интерфейс фиксирует имена, типы и структуру полей.</div>

---

## Интерфейс — контракт

<div class="row"><div class="box">Отправитель<br><span class="muted">заполняет поля</span></div><div class="arrow">⇄</div><div class="box">Тип<br><span class="muted">общая структура</span></div><div class="arrow">⇄</div><div class="box">Получатель<br><span class="muted">читает поля</span></div></div>

**Аналогия:** бланк документа с заранее определёнными полями.

<div class="warn">Контракт проверяет структуру, но не физический смысл значения и единицы.</div>

---

## Три вида интерфейсов

| Файл | Механизм | Структура |
| --- | --- | --- |
| `msg/SensorStatus.msg` | Topic | поля сообщения |
| `srv/SetSensorMode.srv` | Service | request `---` response |
| `action/Calibrate.action` | Action | goal `---` result `---` feedback |

Имя типа: `my_robot_interfaces/msg/SensorStatus`.

---

## Как устроен пакет интерфейсов

```text
my_robot_interfaces/
├── package.xml
├── CMakeLists.txt
├── msg/SensorStatus.msg
├── srv/SetSensorMode.srv
└── action/Calibrate.action
```

<div class="call">Пакет интерфейсов — отдельный <code>ament_cmake</code>-пакет.</div>

---

## `package.xml`: зависимости и группа

```xml
<buildtool_depend>ament_cmake</buildtool_depend>
<build_depend>rosidl_default_generators</build_depend>
<exec_depend>rosidl_default_runtime</exec_depend>
<depend>std_msgs</depend>
<member_of_group>rosidl_interface_packages</member_of_group>
```

`std_msgs` нужен для поля `Header`. `member_of_group` помечает пакет как пакет интерфейсов.

---

## `CMakeLists.txt`: генерация типов

```cmake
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

Список файлов должен совпадать с фактическими файлами.

---

## Сборка и подключение

```bash
cd ~/ros2_ws
colcon build --packages-select my_robot_interfaces
source install/setup.bash
```

<div class="row"><div class="box">Описание <code>.msg</code></div><div class="arrow">→</div><div class="box"><code>rosidl</code></div><div class="arrow">→</div><div class="box">Классы Python/C++</div><div class="arrow">→</div><div class="box"><code>install/</code></div></div>

Без `source` текущий терминал не увидит новый тип.

---

## Проверка через `ros2 interface`

```bash
ros2 interface package my_robot_interfaces
ros2 interface show my_robot_interfaces/msg/SensorStatus
ros2 interface show my_robot_interfaces/srv/SetSensorMode
ros2 interface show my_robot_interfaces/action/Calibrate
```

Ожидаемо: `sensor_name`, `enabled`, `rate_hz`; `enable`, `success`, `message`; `steps`, `success`, `current_step`.

---

## Использование в Python-узле

```python
from my_robot_interfaces.msg import SensorStatus

msg = SensorStatus()
msg.sensor_name = 'front_lidar'
msg.enabled = True
msg.rate_hz = 10.0
publisher.publish(msg)
```

После изменения интерфейса пересоберите пакет интерфейсов и зависимые узлы.

---

## Ошибки, которые ломают контракт

| Симптом | Причина |
| --- | --- |
| Тип не найден | Пакет не собран или overlay не подключён |
| Ошибка генерации | Файл не указан в `CMakeLists.txt` |
| Нет поля `Header` | Не объявлена зависимость `std_msgs` |
| Python импортирует старое | Зависимый пакет не пересобран |
| Клиент и сервер не соединяются | Разные имена или типы |

---

## Уровень 3: интерфейсы TIAGo

<div class="row"><div class="box"><code>pal_msgs</code><br><span class="muted">платформа</span></div><div class="arrow">→</div><div class="box"><code>nav2_msgs</code><br><span class="muted">навигация</span></div><div class="arrow">→</div><div class="box"><code>moveit_msgs</code><br><span class="muted">манипуляция</span></div></div>

```bash
ros2 interface show nav2_msgs/action/NavigateToPose
```

Goal, result и feedback — разные части одного контракта. Исходники PAL не изменяем.

---

## Практика: свой пакет интерфейсов

<div class="row"><div class="box"><code>ros2 pkg create</code></div><div class="arrow">→</div><div class="box"><code>.msg/.srv/.action</code></div><div class="arrow">→</div><div class="box"><code>colcon build</code></div><div class="arrow">→</div><div class="box"><code>ros2 interface</code></div></div>

Результат: `my_robot_interfaces` собран, три типа доступны, сообщение публикуется через CLI.

Практика: [`practice-v2_13_interfaces_v1.md`](../2_practice/practice-v2_13_interfaces_v1.md)

---

## Источники

- [ROS 2 Jazzy: About ROS 2 interfaces](https://docs.ros.org/en/jazzy/Concepts/About-ROS-Interfaces.html)
- [ROS 2 Jazzy: Creating custom interfaces](https://docs.ros.org/en/jazzy/Tutorials/Beginner-Client-Libraries/Custom-ROS2-Interfaces.html)
- [ROS 2 Jazzy: Creating an action](https://docs.ros.org/en/jazzy/Tutorials/Intermediate/Creating-an-Action.html)
- [Статья курса: interfaces.md](../2_knowledge/interfaces.md)
- [Домашняя работа](../2_homework/homework-v2_13_interfaces_v1.md)
