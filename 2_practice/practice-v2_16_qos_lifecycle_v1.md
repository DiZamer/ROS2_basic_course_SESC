# Практика-v2 16: QoS и lifecycle

## Цель

Увидеть, как несовместимый QoS блокирует обмен сообщениями, и пройти lifecycle-переходы узла от `unconfigured` до `active` и обратно.

## Предварительные требования

- Открыт общий Dev Container уровня 2 с ROS 2 Jazzy.
- Доступны `rclpy`, `std_msgs`, `ros2 lifecycle`.
- Workspace `~/ros2_ws` существует.
- Пакет `qos_lifecycle_demo` не занят.

## Что получится

- talker с QoS `best_effort`;
- reliable-подписчик не получает сообщения, best-effort получает;
- lifecycle node проходит `configure → activate → deactivate → cleanup`;
- студент объясняет разницу между доставкой и состоянием.

## Шаг 1. Скопировать пример (3 минуты)

Из корня проекта:

```bash
cd /workspaces/ROS2_basic_course_SESC
cp -r 2_code/qos_lifecycle_demo ~/ros2_ws/src/
cd ~/ros2_ws
colcon build --packages-select qos_lifecycle_demo
source install/setup.bash
```

## Шаг 2. Запустить talker (4 минуты)

Терминал 1:

```bash
cd ~/ros2_ws
source install/setup.bash
ros2 run qos_lifecycle_demo qos_talker
```

Ожидаемо: в логе `QoS reliability: best_effort`, сообщения публикуются раз в секунду.

## Шаг 3. Проверить QoS endpoints (5 минут)

Терминал 2:

```bash
cd ~/ros2_ws
source install/setup.bash
ros2 topic info /qos_chatter --verbose
```

Найдите QoS publisher. Ожидаемо: reliability `BEST_EFFORT`.

## Шаг 4. Сравнить подписчиков (10 минут)

Reliable-подписчик:

```bash
ros2 topic echo /qos_chatter --qos-reliability reliable --once
```

Ожидаемо: команда не получает сообщение и завершается по таймауту или молчит.

Best-effort-подписчик:

```bash
ros2 topic echo /qos_chatter --qos-reliability best_effort --once
```

Ожидаемо: сообщение получено. Это не «сломанный» reliable, а несовместимая пара политик.

## Шаг 5. Запустить lifecycle node (8 минут)

Терминал 3:

```bash
cd ~/ros2_ws
source install/setup.bash
ros2 run qos_lifecycle_demo lifecycle_node
```

Терминал 2:

```bash
ros2 lifecycle list /lifecycle_node
ros2 lifecycle get /lifecycle_node
```

Ожидаемо: состояние `unconfigured`, доступен переход `configure`.

## Шаг 6. Выполнить переходы (8 минут)

```bash
ros2 lifecycle set /lifecycle_node configure
ros2 lifecycle get /lifecycle_node
ros2 lifecycle set /lifecycle_node activate
```

Во втором терминале:

```bash
ros2 topic echo /lifecycle_chatter --once
```

Ожидаемо: после `activate` сообщения появляются. До активации lifecycle publisher не публикует.

## Шаг 7. Остановить и очистить (2 минуты)

```bash
ros2 lifecycle set /lifecycle_node deactivate
ros2 lifecycle set /lifecycle_node cleanup
ros2 lifecycle get /lifecycle_node
```

Ожидаемо: публикация прекращается, состояние возвращается к `unconfigured`.

## Проверка результата

- `topic info` показывает `BEST_EFFORT`.
- Reliable echo не получает сообщения, best-effort получает.
- Lifecycle node проходит состояния в правильном порядке.
- До `activate` сообщений нет, после — есть.
- После `cleanup` состояние снова `unconfigured`.

## Вопросы студентам

1. Почему reliable-подписчик не получает данные от best-effort publisher?
2. Для какого потока `best_effort` допустим, а для какого — нет?
3. Чем `deactivate` отличается от `cleanup`?
4. Почему lifecycle publisher не публикует до активации?

## Типичные ошибки

| Симптом | Причина | Исправление |
| --- | --- | --- |
| Reliable echo молчит | Несовместимый QoS | Использовать `best_effort` |
| Lifecycle node не найден | Узел не запущен | Проверить процесс |
| Переход отклонён | Неверный порядок | `configure`, затем `activate` |
| Нет сообщений после activate | Publisher не создан | Проверить `on_configure` |
| Состояние не меняется | Опечатка в имени узла | Сверить `ros2 node list` |

## Дополнительное задание

Запустите talker с параметром `reliability:=reliable`:

```bash
ros2 run qos_lifecycle_demo qos_talker \
  --ros-args -p reliability:=reliable
```

Проверьте, что reliable echo теперь получает сообщения, а best-effort тоже совместим. Объясните, почему направление совместимости несимметрично.

## Ссылки

- [`2_knowledge/qos.md`](../2_knowledge/qos.md)
- [`2_knowledge/lifecycle.md`](../2_knowledge/lifecycle.md)
- [`2_code/qos_lifecycle_demo/`](../2_code/qos_lifecycle_demo/)
- [ROS 2 Jazzy: About QoS](https://docs.ros.org/en/jazzy/Concepts/Intermediate/About-Quality-of-Service-Settings.html)
- [ROS 2 Jazzy: Managed nodes](https://docs.ros.org/en/jazzy/Tutorials/Intermediate/Managing-Nodes/Managed-Nodes.html)
