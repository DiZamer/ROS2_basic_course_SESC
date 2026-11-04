# Содержание занятия 22 · lecture-v2

## Паспорт и результат

Занятие 22 показывает, как восприятие и языковые модели подключаются к ROS 2, не получая прямого доступа к приводам. Студент строит схему `image → detections → policy → action` и проверяет, что решение проходит через слой безопасности.

К концу занятия студент:

- объясняет путь данных от камеры до `/detections`;
- понимает, что YOLO публикует факты, а не команды движения;
- различает perception и behavior;
- объясняет роль policy layer и safety layer;
- проверяет факт по confidence и допустимой метке;
- не отправляет команды на реальный робот.

Формат: уровень 1 — 40 минут; уровень 2 — 40 минут; уровень 3 — 40 минут; затем домашняя работа.

## Восприятие: YOLO

YOLO — модель обнаружения объектов. В ROS 2 она обычно работает в отдельном узле: подписывается на изображение, выполняет inference и публикует результаты.

```text
camera_node
   │ /camera/image_raw
   ▼
yolo_node
   │ /detections
   ▼
perception consumer
```

Результат содержит метки, confidence и координаты. Это факты, а не команды. Даже уверенная детекция не означает, что роботу можно двигаться.

## Граница perception и control

Perception отвечает на вопрос «что видно». Control отвечает на вопрос «что делать». Смешивание этих зон опасно: ошибка модели может напрямую повлиять на движение.

Правило: YOLO публикует факты, planner или safety принимает решение. Если модель ошибочно увидела человека, робот не должен автоматически ехать в его сторону.

## LLM bridge

LLM bridge принимает текст или голос, интерпретирует команду и формирует высокоуровневую задачу. Но между LLM и приводами должны находиться policy layer и safety layer.

```text
Команда → LLM → task planner → policy → safety → Nav2/MoveIt2
```

LLM не должен напрямую публиковать `/cmd_vel` или управлять PWM. Он предлагает задачу, а политика решает, разрешена ли она.

## Policy и safety

Policy layer проверяет допустимость команды: известна ли она, разрешена ли в текущем режиме, не нарушает ли ограничения. Safety layer проверяет состояние робота: E-stop, препятствия, батарея, watchdog.

Эти слои не заменяют друг друга. Policy отвечает за смысл команды, safety — за физическую безопасность.

## Практика

В практике используется `perception_gate_demo`: узел принимает JSON-факт, проверяет метку и confidence и публикует `ALLOW` или `BLOCK`. Это упрощённая модель policy layer.

## Уровень 3: TIAGo

В TIAGo камера публикует изображение, а perception/LLM bridge планируются как отдельные пакеты. Студент находит camera topic и объясняет, где должно находиться решение.

Смелые тесты: заглушить камеру и увидеть, что детекции прекращаются. Только в симуляции.

## Типичные ошибки

| Симптом | Причина | Исправление |
| --- | --- | --- |
| `/detections` пуст | Нет изображения или модели | Проверить камеру и узел |
| Команда выполнена без проверки | Нет policy layer | Добавить проверку |
| LLM предлагает неизвестную команду | Нет валидации | Ограничить словарь |
| Детекция низкой уверенности | Порог слишком низкий | Поднять confidence |
| Камера заглушена | Нет входного потока | Восстановить камеру |

## Связи с материалами

- Теория: [`2_knowledge/yolo_bridge.md`](../2_knowledge/yolo_bridge.md), [`2_knowledge/llm_bridge.md`](../2_knowledge/llm_bridge.md), [`2_knowledge/safety.md`](../2_knowledge/safety.md).
- Практика: [`2_practice/practice-v2_22_yolo_llm_v1.md`](../2_practice/practice-v2_22_yolo_llm_v1.md).
- Демонстрация: [`1_demo/demo_22_yolo_perception.md`](../1_demo/demo_22_yolo_perception.md), [`1_demo/demo_22_llm_bridge_safety.md`](../1_demo/demo_22_llm_bridge_safety.md).
- Домашняя работа: [`2_homework/homework-v2_22_yolo_llm_v1.md`](../2_homework/homework-v2_22_yolo_llm_v1.md).
- Пример кода: [`2_code/perception_gate_demo/`](../2_code/perception_gate_demo/).
- Документация TIAGo: [`3_Robot/TIAgo_humble/docs/perception.md`](../3_Robot/TIAgo_humble/docs/perception.md), [`3_Robot/TIAgo_humble/docs/llm_bridge.md`](../3_Robot/TIAgo_humble/docs/llm_bridge.md).
- Источники: [vision_msgs](https://github.com/ros-perception/vision_msgs), [cv_bridge](https://github.com/ros-perception/vision_opencv), [Nav2 Behavior Trees](https://docs.nav2.org/behavior_trees/index.html).
