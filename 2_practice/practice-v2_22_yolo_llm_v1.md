# Практика-v2 22: perception, policy и safety

## Цель

Проверить, что факт восприятия не превращается в действие автоматически: gate принимает решение `ALLOW` или `BLOCK` по метке и confidence.

## Предварительные требования

- Открыт общий Dev Container Jazzy.
- Доступны `rclpy`, `std_msgs`, `ros2 topic`.
- Workspace `~/ros2_ws` существует.
- Пакет `perception_gate_demo` не занят.

## Что получится

- Python-узел `perception_gate`;
- topic `/perception_fact` с JSON-фактом;
- topic `/safety_decision` с решением;
- понимание границы perception → policy → action.

## Шаг 1. Собрать пример (5 минут)

Из корня проекта:

```bash
cd /workspaces/ROS2_basic_course_SESC
cp -r 2_code/perception_gate_demo ~/ros2_ws/src/
cd ~/ros2_ws
colcon build --packages-select perception_gate_demo
source install/setup.bash
```

## Шаг 2. Запустить gate (5 минут)

Терминал 1:

```bash
cd ~/ros2_ws
source install/setup.bash
ros2 run perception_gate_demo gate
```

Ожидаемо: `Perception gate ready`.

## Шаг 3. Слушать решения (3 минуты)

Терминал 2:

```bash
cd ~/ros2_ws
source install/setup.bash
ros2 topic echo /safety_decision
```

## Шаг 4. Валидный факт (7 минут)

Терминал 3:

```bash
ros2 topic pub --once /perception_fact std_msgs/msg/String \
  "{data: '{\"label\": \"person\", \"confidence\": 0.9}'}"
```

Ожидаемо: `/safety_decision` получает `ALLOW person:0.90`.

## Шаг 5. Низкая уверенность (7 минут)

```bash
ros2 topic pub --once /perception_fact std_msgs/msg/String \
  "{data: '{\"label\": \"person\", \"confidence\": 0.2}'}"
```

Ожидаемо: `BLOCK low_confidence:0.20`.

## Шаг 6. Неизвестная метка (7 минут)

```bash
ros2 topic pub --once /perception_fact std_msgs/msg/String \
  "{data: '{\"label\": \"car\", \"confidence\": 0.95}'}"
```

Ожидаемо: `BLOCK blocked_label:car`.

## Шаг 7. Некорректный JSON (5 минут)

```bash
ros2 topic pub --once /perception_fact std_msgs/msg/String \
  "{data: 'not json'}"
```

Ожидаемо: `BLOCK invalid_json`.

## Шаг 8. Объяснить схему (1 минута)

Запишите:

```text
fact → gate (policy) → ALLOW/BLOCK → planner/action
```

Gate не публикует `/cmd_vel`. Это важно: perception и policy не управляют моторами напрямую.

## Проверка результата

- Валидный факт даёт `ALLOW`.
- Низкий confidence даёт `BLOCK`.
- Неизвестная метка даёт `BLOCK`.
- Некорректный JSON даёт `BLOCK`.
- Gate не публикует команды движения.

## Вопросы студентам

1. Почему YOLO не должен публиковать `/cmd_vel`?
2. Чем policy layer отличается от safety layer?
3. Почему confidence нужно проверять?
4. Что делать с неизвестной меткой?

## Типичные ошибки

| Симптом | Причина | Исправление |
| --- | --- | --- |
| Gate не видит факт | Неверный topic/тип | Проверить `topic list` |
| JSON не парсится | Ошибка кавычек | Использовать `--once` и одинарные кавычки |
| Всё блокируется | Низкий confidence/метка | Проверить параметры |
| Gate не запускается | Пакет не собран | `colcon build`, `source` |
| Нет решения | Нет подписчика | Проверить `/safety_decision` |

## Дополнительное задание

Добавьте метку `box` в `allowed_labels` через параметр и проверьте, что она проходит. Не добавляйте команды движения.

## Ссылки

- [`2_knowledge/yolo_bridge.md`](../2_knowledge/yolo_bridge.md)
- [`2_knowledge/llm_bridge.md`](../2_knowledge/llm_bridge.md)
- [`2_knowledge/safety.md`](../2_knowledge/safety.md)
- [`2_code/perception_gate_demo/`](../2_code/perception_gate_demo/)
- [vision_msgs](https://github.com/ros-perception/vision_msgs)
