# Занятие 13 — план lecture-v2: собственные интерфейсы

Содержание: [`lecture-v2_content_13_interfaces_v1.md`](lecture-v2_content_13_interfaces_v1.md). Слайды: [`../1_slides/lecture-v2_slides_13_interfaces_v1.md`](../1_slides/lecture-v2_slides_13_interfaces_v1.md).

## Цель занятия

Студент создаёт пакет интерфейсов, описывает `.msg`, `.srv` и `.action`, собирает пакет и проверяет типы через `ros2 interface`.

## Подготовка

- Общий Dev Container Jazzy открыт, `colcon` и `rosidl` доступны.
- Рабочий workspace `~/ros2_ws` подготовлен; имя `my_robot_interfaces` не занято.
- Для демонстрации заранее собран [`2_code/interfaces_demo/`](../2_code/interfaces_demo/).
- Для уровня 3 открыт контейнер TIAGo Humble либо подготовлен статический набор типов `pal_msgs`, `nav2_msgs`, `moveit_msgs`.
- Проверено, что команды `ros2 interface list` и `ros2 interface show` работают в контейнере.

## Тайминг 40+40+40

| Время | Уровень | Итог |
| --- | --- | --- |
| 0–40 | Лекция | Студент объясняет контракт и три вида интерфейсов. |
| 40–80 | Практика | Пакет `my_robot_interfaces` собран, типы видны в CLI. |
| 80–120 | TIAGo | Студент читает типы `pal_msgs`, `nav2_msgs`, `moveit_msgs`. |

## Уровень 1: лекция (0–40)

| Минуты | Блок | Содержание и визуальная опора | Проверка |
| --- | --- | --- | --- |
| 0–5 | Проблема | Стандартных типов не хватает для данных конкретного робота | Назвать пример своего поля |
| 5–12 | Контракт | Имя типа, поля, единицы, ответственность потребителя | Объяснить, что фиксирует интерфейс |
| 12–20 | Три вида | `.msg`, `.srv`, `.action` и разделители `---` | Распределить три примера |
| 20–28 | Пакет | `ament_cmake`, `msg/`, `srv/`, `action/`, `rosidl` | Назвать обязательные каталоги |
| 28–35 | Сборка | `rosidl_generate_interfaces`, `package.xml`, `colcon` | Показать путь от файла до класса |
| 35–40 | Проверка | `ros2 interface list/show/package` | Найти поле в выводе |

Ключевой акцент: интерфейс — контракт, а не готовая бизнес-логика. Он не проверяет физический смысл значения.

## Уровень 2: практика (40–80)

Инструкция: [`../2_practice/practice-v2_13_interfaces_v1.md`](../2_practice/practice-v2_13_interfaces_v1.md).

| Время | Действие | Проверка |
| --- | --- | --- |
| 40–45 | Создать `my_robot_interfaces` через `ros2 pkg create` | Пакет появился в `src/` |
| 45–55 | Добавить `.msg`, `.srv`, `.action` | Файлы лежат в нужных каталогах |
| 55–63 | Исправить `package.xml` и `CMakeLists.txt` | Есть `rosidl` и `member_of_group` |
| 63–70 | Собрать пакет и подключить overlay | `colcon build` завершён |
| 70–76 | Проверить типы через `ros2 interface` | Поля совпадают с описанием |
| 76–80 | Опубликовать сообщение через CLI | `topic echo` показывает поля |

Не использовать `sudo` и не устанавливать ROS 2 на host. Все команды выполняются в контейнере.

## Уровень 3: TIAGo (80–120)

| Время | Действие | Проверяемая идея |
| --- | --- | --- |
| 80–88 | Открыть `ros2 interface list` в Humble-контейнере | Типы принадлежат установленным пакетам |
| 88–98 | Найти `nav2_msgs/action/NavigateToPose` | Goal, feedback и result имеют разную структуру |
| 98–106 | Сравнить с `sensor_msgs/msg/LaserScan` | Стандартный тип тоже имеет контракт полей |
| 106–114 | Найти пример в `pal_msgs` или `moveit_msgs` | Собственные типы используются большой системой |
| 114–120 | Сформулировать вывод | Интерфейс связывает подсистемы, но не заменяет документацию |

Если контейнер TIAGo недоступен, используется сохранённый вывод `ros2 interface show` и README. Не выдавать статический пример за live-граф.

## План Б

- Если `rosidl` не собирается, проверить `package.xml`, `CMakeLists.txt` и имя пакета; показать заранее собранный `interfaces_demo`.
- Если GUI недоступен, все проверки выполняются через CLI.
- Если TIAGo не запущен, разобрать типы по документации и сохранённому выводу.

## Домашняя работа

[`../2_homework/homework-v2_13_interfaces_v1.md`](../2_homework/homework-v2_13_interfaces_v1.md): студент добавляет в личный workspace пакет `my_robot_interfaces` с типами для своей модели и проверяет их через CLI.

Материалы: [`../1_demo/demo_13_interfaces.md`](../1_demo/demo_13_interfaces.md), [`../2_knowledge/interfaces.md`](../2_knowledge/interfaces.md), [`../2_code/interfaces_demo/`](../2_code/interfaces_demo/), [`../3_Robot/TIAgo_humble/docs/tiago_architecture.md`](../3_Robot/TIAgo_humble/docs/tiago_architecture.md).
