# Практика-v2 23: мини-проект

## Цель

Запустить систему из четырёх узлов, проверить topic, service и action и объяснить, как механизмы работают вместе.

## Предварительные требования

- Открыт общий Dev Container Jazzy.
- Доступны `rclpy`, `std_msgs`, `std_srvs`, `example_interfaces`.
- Workspace `~/ros2_ws` существует.
- Пакет `mini_project` собран.

## Что получится

- система `sensor_node`, `processor_node`, `alarm_server`, `task_server`;
- данные в `/sensor_data`;
- ответ `/alarm`;
- feedback `/process_task`;
- понимание graph и ролей узлов.

## Шаг 1. Собрать (5 минут)

```bash
cd ~/ros2_ws
colcon build --packages-select mini_project
source install/setup.bash
```

## Шаг 2. Запустить систему (7 минут)

```bash
ros2 launch mini_project system.launch.py threshold:=0.0
```

Порог `0.0` используется только для демонстрации: каждое значение превышает его, поэтому alarm и task срабатывают.

Ожидаемо: четыре узла запущены, в логах видны данные, alarm и feedback.

## Шаг 3. Проверить graph (8 минут)

Во втором терминале:

```bash
ros2 node list
ros2 topic list -t
ros2 service list -t
ros2 action list -t
```

Найдите `/sensor_data`, `/alarm`, `/process_task`. Объясните, кто публикует и кто читает.

## Шаг 4. Проверить topic (7 минут)

```bash
ros2 topic echo /sensor_data --once
ros2 topic hz /sensor_data
```

Ожидаемо: значения обновляются, processor их читает.

## Шаг 5. Вызвать service (7 минут)

```bash
ros2 service call /alarm std_srvs/srv/Trigger "{}"
```

Ожидаемо: `success: true` и сообщение о счётчике alarm. Это отдельный вызов, не связанный с автоматическим срабатыванием.

## Шаг 6. Отправить action (8 минут)

```bash
ros2 action send_goal /process_task \
  example_interfaces/action/Fibonacci "{order: 8}" --feedback
```

Ожидаемо: feedback с последовательностью, затем result. `Ctrl+C` запрашивает cancel.

## Шаг 7. Изменить порог (5 минут)

Остановите launch. Запустите с `threshold:=9.0`:

```bash
ros2 launch mini_project system.launch.py threshold:=9.0
```

Ожидаемо: alarm и task срабатывают реже, потому что не каждое значение превышает порог.

## Шаг 8. Объяснить архитектуру (3 минуты)

Запишите схему:

```text
sensor → /sensor_data → processor
processor → /alarm → alarm_server
processor → /process_task → task_server
```

Подпишите, где topic, service и action.

## Проверка результата

- Четыре узла запущены.
- `/sensor_data` обновляется.
- Service возвращает ответ.
- Action даёт feedback и result.
- Threshold меняет поведение.
- Схема механизмов объяснена.

## Вопросы студентам

1. Почему данные сенсора передаются topic, а не service?
2. Почему alarm — service, а task — action?
3. Что произойдёт, если task_server не запущен?
4. Как threshold влияет на поведение?

## Типичные ошибки

| Симптом | Причина | Исправление |
| --- | --- | --- |
| Processor ждёт service | alarm_server не запущен | Проверить launch |
| Нет action | task_server не запущен | Проверить launch |
| Нет данных | sensor_node не работает | Проверить topic |
| Threshold не применяется | Ошибка типа/имени | Проверить параметры |
| Graph пуст | Не тот domain/контейнер | Проверить окружение |

## Дополнительное задание

Отправьте goal с большим order и отмените его. Объясните, почему cancel — запрос, а не мгновенная остановка. Не подключайте реального робота.

## Ссылки

- [`2_code/mini_project/`](../2_code/mini_project/)
- [`2_knowledge/topics.md`](../2_knowledge/topics.md)
- [`2_knowledge/services.md`](../2_knowledge/services.md)
- [`2_knowledge/actions.md`](../2_knowledge/actions.md)
- [ROS 2 topics](https://docs.ros.org/en/jazzy/Concepts/Basic/About-Topics.html)
- [ROS 2 services](https://docs.ros.org/en/jazzy/Concepts/Basic/About-Services.html)
- [ROS 2 actions](https://docs.ros.org/en/jazzy/Concepts/Basic/About-Actions.html)
