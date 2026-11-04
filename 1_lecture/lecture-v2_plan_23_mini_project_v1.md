# Занятие 23 — план lecture-v2: мини-проект

Содержание: [`lecture-v2_content_23_mini_project_v1.md`](lecture-v2_content_23_mini_project_v1.md). Слайды: [`../1_slides/lecture-v2_slides_23_mini_project_v1.md`](../1_slides/lecture-v2_slides_23_mini_project_v1.md).

## Цель занятия

Студент запускает систему из четырёх узлов, проверяет topic/service/action и объясняет архитектуру.

## Подготовка

- Общий Dev Container Jazzy открыт.
- Пакет [`../2_code/mini_project/`](../2_code/mini_project/) собран.
- Проверены `ros2 launch`, `ros2 service call`, `ros2 action send_goal`.
- Для уровня 3 подготовлен граф TIAGo или `tiago_architecture.md`.

## Тайминг 40+40+40

| Время | Уровень | Итог |
| --- | --- | --- |
| 0–40 | Лекция | Студент объясняет связи четырёх узлов. |
| 40–80 | Практика | Система запущена, механизмы проверены. |
| 80–120 | TIAGo | Студент сопоставляет схему с TIAGo. |

## Уровень 1: лекция (0–40)

| Минуты | Блок | Содержание | Проверка |
| --- | --- | --- | --- |
| 0–5 | Интеграция | Зачем связывать механизмы | Назвать три механизма |
| 5–12 | Архитектура | sensor → processor → alarm/task | Нарисовать схему |
| 12–19 | Topic | `/sensor_data` | Кто публикует/читает |
| 19–27 | Service/action | `/alarm`, `/process_task` | Роли и различия |
| 27–34 | Параметры/launch | threshold, одна команда | Что меняется |
| 34–40 | Проверка | graph и CLI | План диагностики |

Ключевой акцент: мини-проект показывает, как механизмы работают вместе.

## Уровень 2: практика (40–80)

Инструкция: [`../2_practice/practice-v2_23_mini_project_v1.md`](../2_practice/practice-v2_23_mini_project_v1.md).

| Время | Действие | Проверка |
| --- | --- | --- |
| 40–45 | Собрать `mini_project` | Пакет виден |
| 45–52 | Запустить launch | Четыре узла |
| 52–60 | Проверить topic | `/sensor_data` |
| 60–68 | Вызвать service | Ответ `/alarm` |
| 68–75 | Отправить action | Feedback |
| 75–80 | Изменить threshold | Поведение меняется |

## Уровень 3: TIAGo (80–120)

| Время | Действие | Проверяемая идея |
| --- | --- | --- |
| 80–88 | Открыть карту подсистем | Sensors/Perception/Nav/Base |
| 88–98 | Сопоставить topic | `/scan`, `/odom` |
| 98–106 | Сопоставить service/action | Управление и навигация |
| 106–114 | Сравнить с мини-проектом | Та же архитектура |
| 114–120 | Подготовить вывод к зачёту | Что показать |

Не изменять TIAGo.

## План Б

- Если launch не работает, запустить узлы по отдельности.
- Если graph пуст, проверить domain и контейнер.
- Если TIAGo недоступен, использовать схему и документацию.

## Домашняя работа

[`../2_homework/homework-v2_23_mini_project_v1.md`](../2_homework/homework-v2_23_mini_project_v1.md): студент собирает свою систему из нескольких узлов и готовит демонстрацию к зачёту 2.

Материалы: [`../1_demo/demo_23_mini_project.md`](../1_demo/demo_23_mini_project.md), [`../2_code/mini_project/`](../2_code/mini_project/), [`../2_knowledge/topics.md`](../2_knowledge/topics.md), [`../2_knowledge/services.md`](../2_knowledge/services.md), [`../2_knowledge/actions.md`](../2_knowledge/actions.md).
