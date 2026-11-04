# Занятие 16 — план lecture-v2: QoS и Lifecycle

Содержание: [`lecture-v2_content_16_qos_lifecycle_v1.md`](lecture-v2_content_16_qos_lifecycle_v1.md). Слайды: [`../1_slides/lecture-v2_slides_16_qos_lifecycle_v1.md`](../1_slides/lecture-v2_slides_16_qos_lifecycle_v1.md).

## Цель занятия

Студент настраивает QoS для publisher/subscriber, видит несовместимость политик и управляет lifecycle-узлом через CLI.

## Подготовка

- Общий Dev Container Jazzy открыт; `rclpy`, `std_msgs` доступны.
- Пакет [`../2_code/qos_lifecycle_demo/`](../2_code/qos_lifecycle_demo/) доступен или собран.
- Проверены команды `ros2 topic info --verbose`, `ros2 lifecycle`.
- Для уровня 3 открыт TIAGo Humble или подготовлен вывод `topic info /scan --verbose`.

## Тайминг 40+40+40

| Время | Уровень | Итог |
| --- | --- | --- |
| 0–40 | Лекция | Студент различает QoS и lifecycle. |
| 40–80 | Практика | Несовместимый QoS виден, lifecycle-переходы выполнены. |
| 80–120 | TIAGo | Студент читает QoS `/scan` и состояния драйверов. |

## Уровень 1: лекция (0–40)

| Минуты | Блок | Содержание | Проверка |
| --- | --- | --- | --- |
| 0–5 | Проблема | Доставка и состояние важны по-разному | Назвать важный поток |
| 5–12 | QoS | reliability, durability, history | Объяснить best effort |
| 12–19 | Совместимость | Пара publisher/subscriber | Предсказать отсутствие связи |
| 19–26 | Lifecycle | Состояния и переходы | Расставить порядок |
| 26–33 | Код | QoSProfile, LifecycleNode | Найти вызовы |
| 33–40 | CLI | `topic info`, `lifecycle set` | Выбрать команду |

Ключевой акцент: QoS и lifecycle — разные механизмы. Один управляет доставкой, другой — состоянием компонента.

## Уровень 2: практика (40–80)

Инструкция: [`../2_practice/practice-v2_16_qos_lifecycle_v1.md`](../2_practice/practice-v2_16_qos_lifecycle_v1.md).

| Время | Действие | Проверка |
| --- | --- | --- |
| 40–45 | Собрать `qos_lifecycle_demo` | Пакет виден |
| 45–52 | Запустить talker с `best_effort` | `topic info` показывает QoS |
| 52–60 | Подписаться reliable и best_effort | Один вариант молчит |
| 60–68 | Запустить lifecycle node | Состояние `unconfigured` |
| 68–75 | Выполнить configure/activate | Появляются сообщения |
| 75–80 | Deactivate и cleanup | Публикация прекращается |

## Уровень 3: TIAGo (80–120)

| Время | Действие | Проверяемая идея |
| --- | --- | --- |
| 80–88 | Проверить QoS `/scan` | Фактические политики |
| 88–98 | Сравнить с `echo` | Несовместимость ломает поток |
| 98–106 | Найти lifecycle-узлы | Драйверы и контроллеры |
| 106–114 | Обсудить безопасный переход | Не на реальном роботе |
| 114–120 | Сформулировать вывод | Состояние и доставка независимы |

Не деактивировать контроллеры в общей симуляции без инструктора.

## План Б

- Если QoS не проявляется, использовать `topic info --verbose` и сохранённый вывод.
- Если lifecycle node не запускается, показать состояния по документации.
- Если TIAGo недоступен, разобрать `qos_profiles.md` и `lifecycle_nodes.md`.

## Домашняя работа

[`../2_homework/homework-v2_16_qos_lifecycle_v1.md`](../2_homework/homework-v2_16_qos_lifecycle_v1.md): студент выбирает QoS для сенсоров модели и добавляет lifecycle-состояние виртуальному компоненту.

Материалы: [`../1_demo/demo_16_qos_lifecycle.md`](../1_demo/demo_16_qos_lifecycle.md), [`../2_knowledge/qos.md`](../2_knowledge/qos.md), [`../2_knowledge/lifecycle.md`](../2_knowledge/lifecycle.md), [`../2_code/qos_lifecycle_demo/`](../2_code/qos_lifecycle_demo/).
