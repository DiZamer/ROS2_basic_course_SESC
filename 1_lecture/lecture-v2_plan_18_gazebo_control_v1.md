# Занятие 18 — план lecture-v2: Gazebo и ros2_control

Содержание: [`lecture-v2_content_18_gazebo_control_v1.md`](lecture-v2_content_18_gazebo_control_v1.md). Слайды: [`../1_slides/lecture-v2_slides_18_gazebo_control_v1.md`](../1_slides/lecture-v2_slides_18_gazebo_control_v1.md).

## Цель занятия

Студент запускает модель в Gazebo, проверяет topics и понимает разницу между простым Gazebo plugin и `ros2_control`.

## Подготовка

- Общий Dev Container Jazzy открыт; доступны `ros_gz_sim`, `ros_gz_bridge`, `robot_state_publisher`, `rviz2`.
- Пакет [`../2_code/gazebo_demo/`](../2_code/gazebo_demo/) собран.
- Проверены `ros2 launch`, `ros2 topic pub`, `ros2 topic echo`.
- Для уровня 3 открыт TIAGo Humble или подготовлены `simulation.md` и `ros2_control.md`.

## Тайминг 40+40+40

| Время | Уровень | Итог |
| --- | --- | --- |
| 0–40 | Лекция | Студент различает физику, bridge и управление. |
| 40–80 | Практика | Модель едет в Gazebo, topics проверены. |
| 80–120 | TIAGo | Студент читает `controller_manager` и `ros2_control`. |

## Уровень 1: лекция (0–40)

| Минуты | Блок | Содержание | Проверка |
| --- | --- | --- | --- |
| 0–5 | Simulation-first | Зачем физика до реального робота | Назвать риск |
| 5–12 | Gazebo | Мир, модель, plugins, сенсоры | Что считает Gazebo |
| 12–19 | Bridge | `/cmd_vel`, `/odom`, `/scan` | Как ROS видит Gazebo |
| 19–27 | Управление | Plugin или `ros2_control` | Сравнить два пути |
| 27–34 | ros2_control | controller_manager, hardware interface | Назвать роли |
| 34–40 | Безопасность | Движение только в симуляции | Сформулировать правило |

Ключевой акцент: Gazebo — не «игрушка», а полигон для проверки модели и управления.

## Уровень 2: практика (40–80)

Инструкция: [`../2_practice/practice-v2_18_gazebo_control_v1.md`](../2_practice/practice-v2_18_gazebo_control_v1.md).

| Время | Действие | Проверка |
| --- | --- | --- |
| 40–45 | Собрать `gazebo_demo` | Пакет виден |
| 45–52 | Запустить Gazebo | Модель появилась |
| 52–60 | Проверить topics | `/cmd_vel`, `/odom`, `/scan` |
| 60–68 | Отправить нулевую скорость | Робот стоит |
| 68–75 | Отправить малую скорость | Робот едет |
| 75–80 | Остановить и проверить odom | Данные изменились |

## Уровень 3: TIAGo (80–120)

| Время | Действие | Проверяемая идея |
| --- | --- | --- |
| 80–88 | Открыть `simulation.md` | Классический Gazebo и gz-sim |
| 88–98 | Найти `controller_manager` | Контроллеры и hardware interface |
| 98–106 | `ros2 control list_controllers` | Фактическое состояние |
| 106–114 | Обсудить отличие от plugin | Управление приводами |
| 114–120 | Сформулировать безопасный тест | Только симуляция |

Не переключать контроллеры на реальном роботе.

## План Б

- Если Gazebo не запускается, проверить GUI и использовать `topic list`/сохранённый вывод.
- Если bridge не работает, разобрать launch и `ros_gz_bridge`.
- Если TIAGo недоступен, читать `simulation.md` и `ros2_control.md`.

## Домашняя работа

[`../2_homework/homework-v2_18_gazebo_control_v1.md`](../2_homework/homework-v2_18_gazebo_control_v1.md): студент запускает модель в Gazebo, документирует bridge и сравнивает plugin с `ros2_control`.

Материалы: [`../1_demo/demo_18_gazebo_control.md`](../1_demo/demo_18_gazebo_control.md), [`../2_knowledge/simulation.md`](../2_knowledge/simulation.md), [`../2_knowledge/ros2_control.md`](../2_knowledge/ros2_control.md), [`../2_code/gazebo_demo/`](../2_code/gazebo_demo/).
