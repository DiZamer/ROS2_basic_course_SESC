# Демонстрация: собственные интерфейсы ROS 2

## Цель

Показать путь от текстового описания `.msg`, `.srv` и `.action` до сгенерированных типов, доступных в Python и ROS 2 CLI. Студент видит, что интерфейс — это контракт, который собирается и проверяется.

## Подготовка до занятия

1. Общий Dev Container уровня 2 открыт, ROS 2 Jazzy доступен.
2. Пакет [`../2_code/interfaces_demo/`](../2_code/interfaces_demo/) скопирован в `~/ros2_ws/src` или заранее собран.
3. Выполнены команды:

```bash
cd ~/ros2_ws
colcon build --packages-select interfaces_demo
source install/setup.bash
ros2 interface package interfaces_demo
```

4. Для уровня 3 открыт контейнер TIAGo Humble или подготовлен сохранённый вывод `ros2 interface show nav2_msgs/action/NavigateToPose`.
5. Проверено, что `ros2 topic pub` и `ros2 topic echo` работают в контейнере.

## Контейнер

- Уровень 2: общий Dev Container `.devcontainer/` с ROS 2 Jazzy.
- Уровень 3: контейнер `3_Robot/TIAgo_humble/` с ROS 2 Humble.

## Контекст для студентов

> «До сих пор мы пользовались готовыми типами: `String`, `Twist`, `LaserScan`. Сегодня создадим свой тип и увидим, как из трёх строк описания появляется класс, который понимают Python и CLI».

## Что показать

### 1. Структура пакета

```bash
cd ~/ros2_ws/src/interfaces_demo
find . -maxdepth 2 -type f | sort
```

Покажите `package.xml`, `CMakeLists.txt`, `msg/SensorStatus.msg`, `srv/SetSensorMode.srv`, `action/Calibrate.action`.

**Что сказать:** «Файлы интерфейсов — это не код на Python или C++. Это описание контракта. Генератор создаёт код для обоих языков».

### 2. Сборка

```bash
cd ~/ros2_ws
colcon build --packages-select interfaces_demo
source install/setup.bash
```

**Что сказать:** «`colcon` вызывает `rosidl_generate_interfaces`, а результат попадает в `install`».

### 3. Проверка типов

```bash
ros2 interface package interfaces_demo
ros2 interface show interfaces_demo/msg/SensorStatus
ros2 interface show interfaces_demo/srv/SetSensorMode
ros2 interface show interfaces_demo/action/Calibrate
```

Ожидаемый результат: для сообщения видны `header`, `sensor_name`, `enabled`, `rate_hz`; для service — `enable`, `success`, `message`; для action — `steps`, `success`, `current_step`.

**Что сказать:** «Обратите внимание на разделители `---`. В service их один, в action — два».

### 4. Публикация сообщения

Терминал 1:

```bash
cd ~/ros2_ws
source install/setup.bash
ros2 topic echo /sensor_status interfaces_demo/msg/SensorStatus --once
```

Терминал 2:

```bash
cd ~/ros2_ws
source install/setup.bash
ros2 topic pub --once /sensor_status interfaces_demo/msg/SensorStatus \
  "{sensor_name: front_lidar, enabled: true, rate_hz: 10.0}"
```

**Что сказать:** «CLI создаёт сообщение того же типа, что и будущий Python-узел. Поэтому контракт проверяется без написания узла».

### 5. Python-класс

```python
from interfaces_demo.msg import SensorStatus

msg = SensorStatus()
msg.sensor_name = 'front_lidar'
msg.enabled = True
msg.rate_hz = 10.0
```

**Что сказать:** «Имя класса совпадает с именем файла, а поля — с описанием. Если изменить `.msg`, класс нужно пересобрать».

### 6. Уровень 3: тип Nav2

```bash
ros2 interface show nav2_msgs/action/NavigateToPose
```

Покажите структуру goal, result и feedback. Свяжите с занятием 11: `/navigate_to_pose` использует этот тип.

**Что сказать:** «Большая система тоже начинается с контракта. `NavigateToPose` описывает цель навигации, а не конкретный мотор».

## Ожидаемый результат

- `ros2 interface package` перечисляет три типа.
- `ros2 interface show` печатает ожидаемые поля.
- `ros2 topic echo` получает сообщение собственного типа.
- Студент объясняет, где в пакете находится описание и где — сгенерированный код.

## Типичные проблемы

| Симптом | Причина | Исправление |
| --- | --- | --- |
| `Package 'interfaces_demo' not found` | Пакет не собран или overlay не подключён | `colcon build`, `source install/setup.bash` |
| `ros2 interface show` не находит тип | Опечатка в имени пакета или типа | Сверить `ros2 interface package` |
| Ошибка генерации | Файл не указан в `CMakeLists.txt` | Добавить путь в `rosidl_generate_interfaces` |
| Нет `Header` | Нет зависимости `std_msgs` | Проверить `package.xml` и `DEPENDENCIES` |
| `topic echo` ничего не получает | Publisher и echo в разных доменах или запущены не по порядку | Проверить `ROS_DOMAIN_ID` и порядок терминалов |

## План Б

- Если `colcon build` не проходит, показать заранее собранный пакет и вывод `ros2 interface show`.
- Если CLI не видит тип, показать листинг сгенерированных файлов в `install/` и объяснить, что `source` подключает overlay.
- Если TIAGo недоступен, использовать сохранённый вывод `nav2_msgs/action/NavigateToPose` и README.
- Если GUI недоступен, ограничиться CLI: интерфейсы не требуют графики.

## Ссылки на материалы курса

- [`../2_knowledge/interfaces.md`](../2_knowledge/interfaces.md)
- [`../2_practice/practice-v2_13_interfaces_v1.md`](../2_practice/practice-v2_13_interfaces_v1.md)
- [`../2_homework/homework-v2_13_interfaces_v1.md`](../2_homework/homework-v2_13_interfaces_v1.md)
- [`../2_code/interfaces_demo/`](../2_code/interfaces_demo/)
- [ROS 2 Jazzy: About ROS 2 interfaces](https://docs.ros.org/en/jazzy/Concepts/About-ROS-Interfaces.html)

## Связь с роботом

В TIAGo типы `nav2_msgs`, `moveit_msgs` и `pal_msgs` связывают навигацию, манипуляцию и подсистемы платформы. Студент видит, что собственный интерфейс — не учебная формальность, а способ договориться о данных в большой системе.
