# Занятие 22 — план lecture-v2: YOLO и LLM bridge

Содержание: [`lecture-v2_content_22_yolo_llm_v1.md`](lecture-v2_content_22_yolo_llm_v1.md). Слайды: [`../1_slides/lecture-v2_slides_22_yolo_llm_v1.md`](../1_slides/lecture-v2_slides_22_yolo_llm_v1.md).

## Цель занятия

Студент объясняет путь от изображения до решения и проверяет, что perception/LLM не управляют приводами напрямую.

## Подготовка

- Общий Dev Container Jazzy открыт; собран `perception_gate_demo`.
- Проверены `ros2 topic pub/echo`, Python-узел gate.
- Для уровня 3 открыт TIAGo Humble или подготовлены `perception.md`, `llm_bridge.md`.
- Реальная YOLO-модель и LLM не обязательны: практика моделирует факты.

## Тайминг 40+40+40

| Время | Уровень | Итог |
| --- | --- | --- |
| 0–40 | Лекция | Студент различает perception, policy и control. |
| 40–80 | Практика | Gate принимает и блокирует факты. |
| 80–120 | TIAGo | Студент находит camera topic и safety-слои. |

## Уровень 1: лекция (0–40)

| Минуты | Блок | Содержание | Проверка |
| --- | --- | --- | --- |
| 0–5 | Задача | Робот видит объект, что дальше? | Назвать факт и решение |
| 5–12 | YOLO | image → detections | Что публикует модель |
| 12–19 | Граница | perception ≠ control | Кто принимает решение |
| 19–27 | LLM bridge | команда → task planner | Где policy |
| 27–34 | Safety | policy и safety layer | Различить роли |
| 34–40 | Проверка | confidence и допустимые метки | Сформулировать правило |

Ключевой акцент: восприятие публикует факты, решение проходит через policy/safety.

## Уровень 2: практика (40–80)

Инструкция: [`../2_practice/practice-v2_22_yolo_llm_v1.md`](../2_practice/practice-v2_22_yolo_llm_v1.md).

| Время | Действие | Проверка |
| --- | --- | --- |
| 40–45 | Собрать `perception_gate_demo` | Пакет виден |
| 45–52 | Запустить gate | Узел работает |
| 52–62 | Отправить валидный факт | `ALLOW` |
| 62–70 | Отправить низкий confidence | `BLOCK` |
| 70–76 | Отправить неизвестную метку | `BLOCK` |
| 76–80 | Объяснить решение | Схема policy |

## Уровень 3: TIAGo (80–120)

| Время | Действие | Проверяемая идея |
| --- | --- | --- |
| 80–88 | Найти camera topic | `/head_front_camera/rgb/image_raw` |
| 88–98 | Обсудить YOLO-узел | image → detections |
| 98–106 | Найти safety слой | policy/safety |
| 106–114 | Заглушить камеру | Нет детекций |
| 114–120 | Сформулировать вывод | Нет прямого доступа к моторам |

Тесты — только в симуляции.

## План Б

- Если gate не запускается, использовать CLI и статическую схему.
- Если TIAGo недоступен, разобрать `perception.md` и `llm_bridge.md`.
- Если YOLO/LLM не установлены, моделировать факты JSON.

## Домашняя работа

[`../2_homework/homework-v2_22_yolo_llm_v1.md`](../2_homework/homework-v2_22_yolo_llm_v1.md): студент описывает perception/behavior сценарий своей модели и правила policy/safety.

Материалы: [`../1_demo/demo_22_yolo_perception.md`](../1_demo/demo_22_yolo_perception.md), [`../1_demo/demo_22_llm_bridge_safety.md`](../1_demo/demo_22_llm_bridge_safety.md), [`../2_knowledge/yolo_bridge.md`](../2_knowledge/yolo_bridge.md), [`../2_knowledge/llm_bridge.md`](../2_knowledge/llm_bridge.md), [`../2_knowledge/safety.md`](../2_knowledge/safety.md), [`../2_code/perception_gate_demo/`](../2_code/perception_gate_demo/).
