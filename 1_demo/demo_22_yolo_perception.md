# Демонстрация: YOLO и граница perception/control

## Цель

Показать путь `image → detections → policy → decision` и доказать, что perception-узел не управляет приводами.

## Подготовка до занятия

1. Общий Dev Container Jazzy открыт.
2. Собран `perception_gate_demo`.
3. Проверены `ros2 topic pub/echo`.
4. Для уровня 3 подготовлен `perception.md` TIAGo.

## Контейнер

- Уровень 2: общий Dev Container `.devcontainer/`.
- Уровень 3: контейнер `3_Robot/TIAgo_humble/`.

## Контекст для студентов

> «YOLO отвечает на вопрос, что видно. Но решение, можно ли ехать, принимает другой слой».

## Что показать

### 1. Схема

```text
camera → /camera/image_raw → yolo_node → /detections → policy → action
```

**Что сказать:** «Detection — это факт с меткой и confidence, а не команда мотору».

### 2. Запуск gate

```bash
ros2 run perception_gate_demo gate
```

Во втором терминале:

```bash
ros2 topic echo /safety_decision
```

### 3. Валидный факт

```bash
ros2 topic pub --once /perception_fact std_msgs/msg/String \
  "{data: '{\"label\": \"person\", \"confidence\": 0.9}'}"
```

Ожидаемо: `ALLOW person:0.90`.

### 4. Низкий confidence

```bash
ros2 topic pub --once /perception_fact std_msgs/msg/String \
  "{data: '{\"label\": \"person\", \"confidence\": 0.2}'}"
```

Ожидаемо: `BLOCK low_confidence:0.20`.

### 5. Неизвестная метка

```bash
ros2 topic pub --once /perception_fact std_msgs/msg/String \
  "{data: '{\"label\": \"car\", \"confidence\": 0.95}'}"
```

Ожидаемо: `BLOCK blocked_label:car`.

### 6. Уровень 3: TIAGo

Покажите `perception.md` и camera topic `/head_front_camera/rgb/image_raw`. Если камера заглушена, детекции прекращаются. Не управляйте приводами.

**Что сказать:** «В TIAGo perception также отделён от управления. Ошибка модели не должна напрямую менять движение».

## Ожидаемый результат

- Факт с высокой уверенностью разрешён.
- Низкий confidence и неизвестная метка заблокированы.
- Gate не публикует `/cmd_vel`.
- Студент объясняет границу perception/control.

## Типичные проблемы

| Симптом | Причина | Исправление |
| --- | --- | --- |
| Gate не видит факт | Неверный topic | Проверить `topic list` |
| JSON не парсится | Ошибка кавычек | Использовать одинарные кавычки |
| Всё блокируется | Порог/метка | Проверить параметры |
| Нет решения | Нет подписчика | Проверить `/safety_decision` |

## План Б

- Если gate не запускается, показать статический JSON и решение.
- Если TIAGo недоступен, разобрать `perception.md`.
- Если GUI недоступен, CLI достаточно.

## Ссылки на материалы курса

- [`../2_knowledge/yolo_bridge.md`](../2_knowledge/yolo_bridge.md)
- [`../2_knowledge/safety.md`](../2_knowledge/safety.md)
- [`../2_practice/practice-v2_22_yolo_llm_v1.md`](../2_practice/practice-v2_22_yolo_llm_v1.md)
- [`../2_code/perception_gate_demo/`](../2_code/perception_gate_demo/)

## Связь с роботом

В TIAGo камера и perception — источники фактов, а навигация и манипуляция — потребители решений. Граница между ними защищает робота от ошибочных детекций.
