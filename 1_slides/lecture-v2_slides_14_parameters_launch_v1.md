---
marp: true
theme: course
class: legacy
paginate: true
size: 16:9
title: "Занятие 14: Parameters и launch — lecture-v2"
description: "Настройка узлов без пересборки и запуск системы одной командой."
footer: 'ROS2 • Занятие 14 • lecture-v2 • лекция 40 мин из 120'
---


<!-- _class: lead -->
<!-- _paginate: false -->

# Parameters и launch

## Настройка узлов и запуск системы одной командой

<span class="tag">Лекция · 40 минут</span><span class="tag">Практика · 40 минут</span><span class="tag">TIAGo · 40 минут</span>

**Вопрос:** как менять поведение робота, не пересобирая код?

---

## Зачем менять поведение без пересборки

<div class="grid"><div class="card"><h3>В коде</h3>Частота, префикс, режим сенсора «зашиты» в исходник.</div><div class="card"><h3>В конфигурации</h3>Значения вынесены в YAML и аргументы запуска.</div></div>

<div class="row"><div class="box">Изменить значение</div><div class="arrow">→</div><div class="box">Перезапустить</div><div class="arrow">→</div><div class="box">Проверить</div></div>

<div class="call">Параметр меняет значение. Launch описывает состав и порядок запуска.</div>

---

## Parameter — настройка узла

```python
self.declare_parameter('publish_rate', 1.0)
self.declare_parameter('message_prefix', 'Msg')

rate = self.get_parameter('publish_rate').value
prefix = self.get_parameter('message_prefix').value
```

<div class="warn">Параметр должен быть объявлен до чтения. Иначе он не появится в <code>ros2 param list</code>.</div>

---

## YAML: имя узла и `ros__parameters`

```yaml
timed_talker:
  ros__parameters:
    publish_rate: 2.0
    message_prefix: "Tick"
```

<div class="row"><div class="box">Ключ YAML</div><div class="arrow">↔</div><div class="box"><code>name</code> в launch</div><div class="arrow">→</div><div class="box">Параметры применены</div></div>

Несовпадение имени — частая причина «конфигурация не работает».

---

## CLI: list, get, set, dump

```bash
ros2 param list
ros2 param get /timed_talker publish_rate
ros2 param set /timed_talker publish_rate 5.0
ros2 param dump /timed_talker
```

| Команда | Вопрос |
| --- | --- |
| `list` | какие параметры объявлены? |
| `get` | чему равно значение? |
| `set` | можно ли изменить на лету? |
| `dump` | как выглядит текущая конфигурация? |

---

## Динамическое изменение

<div class="row"><div class="box"><code>param set</code></div><div class="arrow">→</div><div class="box">Работающий node</div><div class="arrow">→</div><div class="box">Новое значение</div></div>

Эффект зависит от кода: параметр должен читаться в подходящий момент.

<div class="call">Не все параметры обязаны реагировать на изменение без перезапуска.</div>

---

## Launch — сценарий запуска

<div class="grid"><div class="card"><h3>Что описывает</h3>Пакет, executable, имя node, параметры, аргументы.</div><div class="card"><h3>Что получает</h3>Одну команду вместо ручного запуска нескольких процессов.</div></div>

**Аналогия:** сценарий театральной постановки: кто выходит, когда и с какими настройками.

---

## `LaunchDescription`, `Node`, аргументы

```python
from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument
from launch_ros.actions import Node

def generate_launch_description():
    prefix = DeclareLaunchArgument(
        'message_prefix', default_value='Launch')
    node = Node(
        package='param_demo_pkg',
        executable='timed_talker',
        parameters=[{'message_prefix': LaunchConfiguration('message_prefix')}]
    )
    return LaunchDescription([prefix, node])
```

---

## `ParameterValue` сохраняет тип

```python
from launch_ros.parameter_descriptions import ParameterValue

'publish_rate': ParameterValue(
    LaunchConfiguration('publish_rate'), value_type=float
)
```

<div class="warn">Без <code>value_type</code> строка может попасть в параметр, который ожидает число.</div>

---

## Сборка и `--show-args`

```bash
cd ~/ros2_ws
colcon build --packages-select param_demo_pkg
source install/setup.bash
ros2 launch param_demo_pkg demo.launch.py --show-args
ros2 launch param_demo_pkg demo.launch.py message_prefix:=Hello
```

`--show-args` показывает аргументы без запуска. `name:=value` переопределяет значение.

---

## Ошибки конфигурации

| Симптом | Причина |
| --- | --- |
| YAML не применяется | Имя node не совпадает |
| Параметр не виден | Не объявлен в коде |
| Ошибка типа | Строка вместо double |
| Launch не находит файл | Нет `data_files` в `setup.py` |
| Аргумент не работает | Нет `DeclareLaunchArgument` |

---

## Уровень 3: параметры TIAGo

<div class="row"><div class="box"><code>ros2 param list</code></div><div class="arrow">→</div><div class="box">YAML контроллера</div><div class="arrow">→</div><div class="box">Launch подсистемы</div></div>

```bash
ros2 param list
ros2 param get /controller_manager update_rate
```

В TIAGo параметры задают поведение контроллеров и Nav2. Меняем только в изолированной симуляции.

---

## Практика: параметры и launch

<div class="row"><div class="box"><code>ros2 pkg create</code></div><div class="arrow">→</div><div class="box">node + YAML</div><div class="arrow">→</div><div class="box">launch</div><div class="arrow">→</div><div class="box"><code>param set</code></div></div>

Результат: talker работает с YAML, аргумент launch меняет префикс, `param set` меняет частоту.

Практика: [`practice-v2_14_parameters_launch_v1.md`](../2_practice/practice-v2_14_parameters_launch_v1.md)

---

## Источники

- [ROS 2 Jazzy: Understanding parameters](https://docs.ros.org/en/jazzy/Tutorials/Beginner-CLI-Tools/Understanding-ROS2-Parameters/Understanding-ROS2-Parameters.html)
- [ROS 2 Jazzy: Creating a launch file](https://docs.ros.org/en/jazzy/Tutorials/Intermediate/Launch/Creating-Launch-Files.html)
- [Статья курса: parameters.md](../2_knowledge/parameters.md)
- [Статья курса: launch.md](../2_knowledge/launch.md)
- [Домашняя работа](../2_homework/homework-v2_14_parameters_launch_v1.md)
