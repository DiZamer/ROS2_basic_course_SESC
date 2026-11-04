# Занятие 20 — план lecture-v2: Nav2 и `/navigate_to_pose`

Содержание: [`lecture-v2_content_20_nav2_navigate_v1.md`](lecture-v2_content_20_nav2_navigate_v1.md). Слайды: [`../1_slides/lecture-v2_slides_20_nav2_navigate_v1.md`](../1_slides/lecture-v2_slides_20_nav2_navigate_v1.md).

## Цель занятия

Студент запускает Nav2 с картой, задаёт начальную позу, отправляет goal, читает feedback и выполняет cancel в симуляции.

## Подготовка

- Общий Dev Container Jazzy открыт; установлен `nav2_bringup`.
- Пакет [`../2_code/gazebo_demo/`](../2_code/gazebo_demo/) собран.
- Карта `~/my_map.yaml` из занятия 19 доступна.
- Для уровня 3 открыт TIAGo Humble или подготовлен `navigation.md`.

## Тайминг 40+40+40

| Время | Уровень | Итог |
| --- | --- | --- |
| 0–40 | Лекция | Студент объясняет компоненты Nav2 и costmap. |
| 40–80 | Практика | Goal выполнен и отменён в симуляции. |
| 80–120 | TIAGo | Студент читает action и компоненты Nav2. |

## Уровень 1: лекция (0–40)

| Минуты | Блок | Содержание | Проверка |
| --- | --- | --- | --- |
| 0–5 | Задача | Добраться до цели | Отличие от SLAM |
| 5–12 | Компоненты | Map, AMCL, planner, controller | Назвать роли |
| 12–19 | Costmap | Глобальный и локальный | Объяснить inflation |
| 19–26 | Action | Goal, feedback, result, cancel | Связать с занятием 11 |
| 26–33 | Запуск | `bringup_launch.py`, map | Понять аргументы |
| 33–40 | Безопасность | Cancel ≠ E-stop | Сформулировать правило |

Ключевой акцент: Nav2 — система компонентов, а не один узел.

## Уровень 2: практика (40–80)

Инструкция: [`../2_practice/practice-v2_20_nav2_navigate_v1.md`](../2_practice/practice-v2_20_nav2_navigate_v1.md).

| Время | Действие | Проверка |
| --- | --- | --- |
| 40–45 | Запустить Gazebo | `/scan`, `/odom` |
| 45–52 | Запустить Nav2 с картой | `/map`, `map→odom` |
| 52–60 | Задать начальную позу | AMCL активен |
| 60–70 | Отправить goal | Feedback и движение |
| 70–76 | Отменить goal | Статус canceled |
| 76–80 | Остановить систему | Узлы завершены |

## Уровень 3: TIAGo (80–120)

| Время | Действие | Проверяемая идея |
| --- | --- | --- |
| 80–88 | Найти `/navigate_to_pose` | Action interface |
| 88–98 | Проверить тип | `nav2_msgs/action/NavigateToPose` |
| 98–106 | Найти planner/controller | Компоненты Nav2 |
| 106–114 | Обсудить cancel | Не E-stop |
| 114–120 | Сформулировать безопасный тест | Только симуляция |

Не отправлять goal реальному роботу.

## План Б

- Если Nav2 не запускается, проверить пакет и карту.
- Если goal отклонён, проверить `map→odom` и начальную позу.
- Если GUI недоступен, использовать CLI action.
- Если TIAGo недоступен, разобрать `navigation.md`.

## Домашняя работа

[`../2_homework/homework-v2_20_nav2_navigate_v1.md`](../2_homework/homework-v2_20_nav2_navigate_v1.md): студент проходит маршрут в симуляции, фиксирует feedback и объясняет компоненты Nav2.

Материалы: [`../1_demo/demo_20_nav2_navigate.md`](../1_demo/demo_20_nav2_navigate.md), [`../2_knowledge/nav2_bridge.md`](../2_knowledge/nav2_bridge.md), [`../2_knowledge/actions.md`](../2_knowledge/actions.md), [`../2_code/gazebo_demo/`](../2_code/gazebo_demo/).
