# Демонстрация: QoS и lifecycle

## Цель

Показать, что несовместимый QoS блокирует доставку, а lifecycle-узел публикует данные только в активном состоянии. Студент видит два независимых механизма надёжности.

## Подготовка до занятия

1. Общий Dev Container уровня 2 открыт.
2. Пакет [`../2_code/qos_lifecycle_demo/`](../2_code/qos_lifecycle_demo/) собран:

```bash
cd ~/ros2_ws
colcon build --packages-select qos_lifecycle_demo
source install/setup.bash
```

3. Проверены `ros2 topic info --verbose`, `ros2 lifecycle list/set`.
4. Для уровня 3 подготовлен вывод `ros2 topic info /scan --verbose`.

## Контейнер

- Уровень 2: общий Dev Container `.devcontainer/` с ROS 2 Jazzy.
- Уровень 3: контейнер `3_Robot/TIAgo_humble/` с ROS 2 Humble.

## Контекст для студентов

> «Данные могут быть правильными, но не доставляться. Узел может быть запущен, но не активен. Сегодня мы увидим обе ситуации и научимся их различать».

## Что показать

### 1. Talker с `best_effort`

```bash
ros2 run qos_lifecycle_demo qos_talker
```

В логе: `QoS reliability: best_effort`.

**Что сказать:** «Publisher явно выбрал политику. Это не настройка по умолчанию».

### 2. Фактический QoS

Во втором терминале:

```bash
ros2 topic info /qos_chatter --verbose
```

Покажите reliability `BEST_EFFORT` у publisher.

**Что сказать:** «CLI видит фактические настройки, а не только имя topic».

### 3. Несовместимый подписчик

```bash
ros2 topic echo /qos_chatter --qos-reliability reliable --once
```

Ожидаемо: сообщение не приходит.

**Что сказать:** «Reliable-подписчик не соединяется с best-effort publisher. Это не ошибка узла, а несовместимость политик».

### 4. Совместимый подписчик

```bash
ros2 topic echo /qos_chatter --qos-reliability best_effort --once
```

Ожидаемо: сообщение получено.

**Что сказать:** «Мы не меняли код publisher-а, только политику CLI-подписчика».

### 5. Lifecycle node

```bash
ros2 run qos_lifecycle_demo lifecycle_node
```

Во втором терминале:

```bash
ros2 lifecycle get /lifecycle_node
ros2 lifecycle list /lifecycle_node
```

Ожидаемо: `unconfigured`, доступен `configure`.

**Что сказать:** «Узел запущен, но ещё не готов публиковать данные».

### 6. Переходы

```bash
ros2 lifecycle set /lifecycle_node configure
ros2 lifecycle set /lifecycle_node activate
ros2 topic echo /lifecycle_chatter --once
```

Ожидаемо: после активации сообщения появляются. Затем:

```bash
ros2 lifecycle set /lifecycle_node deactivate
ros2 lifecycle set /lifecycle_node cleanup
```

Публикация прекращается.

**Что сказать:** «Lifecycle управляет состоянием, а QoS — доставкой. Это разные оси».

### 7. Уровень 3: TIAGo

Покажите `docs/qos_profiles.md` и `docs/lifecycle_nodes.md`. Если контейнер запущен, проверьте QoS `/scan` и состояние одного lifecycle-узла. Не выполняйте переходы на общей симуляции без инструктора.

## Ожидаемый результат

- `topic info` показывает `BEST_EFFORT`.
- Reliable echo не получает данные, best-effort получает.
- Lifecycle node проходит состояния.
- До `activate` сообщений нет, после — есть.
- Студент объясняет разницу между QoS и lifecycle.

## Типичные проблемы

| Симптом | Причина | Исправление |
| --- | --- | --- |
| Reliable echo молчит | Несовместимый QoS | Использовать `best_effort` |
| Lifecycle node не найден | Узел не запущен | Проверить процесс |
| Нет сообщений после activate | Publisher не создан | Проверить `on_configure` |
| Переход отклонён | Неверный порядок | `configure`, затем `activate` |
| Состояние не меняется | Опечатка в имени | Сверить `ros2 node list` |

## План Б

- Если QoS не проявляется, показать сохранённый вывод `topic info --verbose`.
- Если lifecycle node не стартует, разобрать состояния по документации.
- Если TIAGo недоступен, использовать `qos_profiles.md` и `lifecycle_nodes.md` статически.
- Если GUI недоступен, CLI достаточно.

## Ссылки на материалы курса

- [`../2_knowledge/qos.md`](../2_knowledge/qos.md)
- [`../2_knowledge/lifecycle.md`](../2_knowledge/lifecycle.md)
- [`../2_practice/practice-v2_16_qos_lifecycle_v1.md`](../2_practice/practice-v2_16_qos_lifecycle_v1.md)
- [`../2_homework/homework-v2_16_qos_lifecycle_v1.md`](../2_homework/homework-v2_16_qos_lifecycle_v1.md)
- [`../2_code/qos_lifecycle_demo/`](../2_code/qos_lifecycle_demo/)

## Связь с роботом

В TIAGo QoS лидара, камеры и команд отличается, а драйверы и контроллеры используют lifecycle. Понимание этих механизмов помогает объяснить, почему поток «есть в списке», но данные не приходят, или почему узел запущен, но не работает.
