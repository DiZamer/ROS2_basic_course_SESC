# Занятие 21 — план lecture-v2: MoveIt2

Содержание: [`lecture-v2_content_21_moveit2_v1.md`](lecture-v2_content_21_moveit2_v1.md). Слайды: [`../1_slides/lecture-v2_slides_21_moveit2_v1.md`](../1_slides/lecture-v2_slides_21_moveit2_v1.md).

## Цель занятия

Студент объясняет путь от цели манипулятора до траектории и исполнения, читает интерфейсы MoveIt2 и находит компоненты в TIAGo.

## Подготовка

- Общий Dev Container Jazzy открыт; установлен `ros-jazzy-moveit` (см. Dockerfile).
- Для уровня 3 открыт TIAGo Humble с `tiago_moveit_config` или подготовлен `manipulation.md`.
- Проверены `ros2 interface show moveit_msgs/action/MoveGroup`, `ros2 action list`.
- RViz2 доступен для демонстрации планирования, если конфигурация запущена.

## Тайминг 40+40+40

| Время | Уровень | Итог |
| --- | --- | --- |
| 0–40 | Лекция | Студент различает planning и execution. |
| 40–80 | Практика | Интерфейсы MoveIt2 прочитаны, план объяснён. |
| 80–120 | TIAGo | Студент находит `move_group` и контроллеры. |

## Уровень 1: лекция (0–40)

| Минуты | Блок | Содержание | Проверка |
| --- | --- | --- | --- |
| 0–5 | Задача | Достичь позы без столкновений | Назвать ограничения |
| 5–12 | Компоненты | move_group, scene, IK, planner | Роли компонентов |
| 12–19 | Planning scene | Модель мира и препятствия | Что обновляет сцену |
| 19–26 | Траектория | Путь и исполнение | Planning ≠ execution |
| 26–33 | Интерфейсы | `MoveGroup`, `moveit_msgs` | Найти action |
| 33–40 | Безопасность | Тесты только в симуляции | Сформулировать правило |

Ключевой акцент: MoveIt2 планирует, контроллеры исполняют.

## Уровень 2: практика (40–80)

Инструкция: [`../2_practice/practice-v2_21_moveit2_v1.md`](../2_practice/practice-v2_21_moveit2_v1.md).

| Время | Действие | Проверка |
| --- | --- | --- |
| 40–45 | Проверить пакеты MoveIt2 | `ros2 pkg list` |
| 45–55 | Прочитать `MoveGroup` | Goal/result |
| 55–65 | Найти `move_group` | `node list` |
| 65–75 | Разобрать planning scene | Что входит |
| 75–80 | Сформулировать путь goal→trajectory | Схема |

Если MoveIt2 не установлен в общем контейнере, использовать TIAGo и статический разбор.

## Уровень 3: TIAGo (80–120)

| Время | Действие | Проверяемая идея |
| --- | --- | --- |
| 80–88 | Открыть `manipulation.md` | Конфигурация руки |
| 88–98 | Найти `move_group` | Planning node |
| 98–106 | Проверить контроллеры | `ros2 control` |
| 106–114 | Обсудить цель вне зоны | Planner отказывает |
| 114–120 | Сформулировать безопасный тест | Только симуляция |

Не отправлять движение на реальный робот.

## План Б

- Если MoveIt2 не запускается, использовать CLI и документацию.
- Если TIAGo недоступен, разобрать `manipulation.md` статически.
- Если GUI недоступен, показать interface и схему.

## Домашняя работа

[`../2_homework/homework-v2_21_moveit2_v1.md`](../2_homework/homework-v2_21_moveit2_v1.md): студент описывает манипуляцию своей модели и готовит план интерфейсов.

Материалы: [`../1_demo/demo_21_moveit2.md`](../1_demo/demo_21_moveit2.md), [`../2_knowledge/moveit2_bridge.md`](../2_knowledge/moveit2_bridge.md), [`../2_knowledge/ros2_control.md`](../2_knowledge/ros2_control.md), [`../3_Robot/TIAgo_humble/docs/manipulation.md`](../3_Robot/TIAgo_humble/docs/manipulation.md).
