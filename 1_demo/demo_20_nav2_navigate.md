# Демонстрация: Nav2 и `/navigate_to_pose`

## Цель

Показать, как Nav2 строит путь и ведёт робота к цели, как выглядит feedback и что происходит при отмене goal.

## Подготовка до занятия

1. Общий Dev Container уровня 2 открыт; установлен `nav2_bringup`.
2. Пакет [`../2_code/gazebo_demo/`](../2_code/gazebo_demo/) собран.
3. Карта `~/my_map.yaml` создана заранее.
4. Для уровня 3 подготовлен `navigation.md`.

## Контейнер

- Уровень 2: общий Dev Container `.devcontainer/` с ROS 2 Jazzy.
- Уровень 3: контейнер `3_Robot/TIAgo_humble/` с ROS 2 Humble.

## Контекст для студентов

> «Карта и локализация отвечают, где робот. Nav2 отвечает, как добраться до цели. Сегодня мы отправим цель и увидим, как система планирует и едет».

## Что показать

### 1. Запуск Gazebo и Nav2

```bash
ros2 launch gazebo_demo gazebo.launch.py
ros2 launch nav2_bringup bringup_launch.py \
  map:=$HOME/my_map.yaml use_sim_time:=true
```

Покажите логи запуска map server, AMCL, planner, controller и BT navigator.

**Что сказать:** «Nav2 — не один узел. Это набор компонентов, которые работают вместе».

### 2. Начальная поза

В RViz нажмите `2D Pose Estimate` и укажите положение робота. Проверьте:

```bash
ros2 run tf2_ros tf2_echo map base_link
```

**Что сказать:** «Без начальной позы AMCL не знает, где робот на карте».

### 3. Goal

Через RViz `Nav2 Goal` или CLI:

```bash
ros2 action send_goal /navigate_to_pose \
  nav2_msgs/action/NavigateToPose \
  "{pose: {header: {frame_id: map}, pose: {position: {x: 1.0, y: 0.0, z: 0.0}, orientation: {w: 1.0}}}}" \
  --feedback
```

Покажите feedback и движение.

**Что сказать:** «Goal — высокоуровневая задача. Planner строит путь, controller ведёт по нему».

### 4. Costmap

В RViz включите `Map`, `Global Costmap` и `Local Costmap`, если доступны. Покажите препятствия и inflation.

**Что сказать:** «Costmap — не карта мира, а стоимость проезда. Она помогает объезжать препятствия».

### 5. Cancel

Нажмите `Ctrl+C` в CLI во время движения. Проверьте статус action.

**Что сказать:** «Cancel — запрос серверу, а не E-stop. Робот не обязан остановиться мгновенно».

### 6. Уровень 3: TIAGo

Покажите `navigation.md` и action `/navigate_to_pose`. Если симуляция запущена, проверьте тип и компоненты. Не отправляйте goal реальному роботу.

**Что сказать:** «В TIAGo та же архитектура, но с реальными ограничениями безопасности».

## Ожидаемый результат

- Nav2 запускается с картой.
- Начальная поза задана, `map → base_link` есть.
- Goal выполняется, feedback виден.
- Cancel возвращает canceled.
- Студент объясняет planner/controller/costmap.

## Типичные проблемы

| Симптом | Причина | Исправление |
| --- | --- | --- |
| Goal отклонён | Нет карты/локализации | Проверить `map→odom` |
| Робот не едет | Нет controller | Проверить логи |
| Путь не строится | Цель вне карты | Выбрать свободную точку |
| Робот застревает | Узкий проход | Изменить цель |
| Cancel не срабатывает | Server занят | Проверить статус |

## План Б

- Если Nav2 не запускается, показать сохранённые логи и схему компонентов.
- Если GUI недоступен, использовать CLI action.
- Если карта отсутствует, использовать сохранённую карту и статический разбор.
- Если TIAGo недоступен, разобрать `navigation.md`.

## Ссылки на материалы курса

- [`../2_knowledge/nav2_bridge.md`](../2_knowledge/nav2_bridge.md)
- [`../2_knowledge/actions.md`](../2_knowledge/actions.md)
- [`../2_practice/practice-v2_20_nav2_navigate_v1.md`](../2_practice/practice-v2_20_nav2_navigate_v1.md)
- [`../2_homework/homework-v2_20_nav2_navigate_v1.md`](../2_homework/homework-v2_20_nav2_navigate_v1.md)
- [`../2_code/gazebo_demo/`](../2_code/gazebo_demo/)

## Связь с роботом

В TIAGo Nav2 управляет мобильной базой через `/navigate_to_pose`, а безопасность обеспечивается отдельными слоями. Понимание компонентов и границ cancel помогает читать реальную навигационную систему.
