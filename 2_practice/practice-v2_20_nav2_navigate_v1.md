# Практика-v2 20: Nav2 и `/navigate_to_pose`

## Цель

Запустить Nav2 с готовой картой, задать начальную позу, отправить goal, наблюдать feedback и отменить задачу в симуляции.

## Предварительные требования

- Открыт общий Dev Container уровня 2 с ROS 2 Jazzy.
- Установлен `nav2_bringup` (см. `.devcontainer/Dockerfile`).
- Пакет `gazebo_demo` собран; карта `~/my_map.yaml` создана на занятии 19.
- Если карты нет, сначала выполните практику 19.

## Что получится

- Nav2 запущен с картой;
- AMCL публикует `map → odom`;
- goal выполняется, feedback виден;
- cancel возвращает статус отмены;
- студент объясняет компоненты Nav2.

## Шаг 1. Запустить Gazebo (5 минут)

```bash
cd ~/ros2_ws
source install/setup.bash
ros2 launch gazebo_demo gazebo.launch.py
```

Проверьте `/scan` и `/odom`.

## Шаг 2. Запустить Nav2 (7 минут)

Во втором терминале:

```bash
cd ~/ros2_ws
source install/setup.bash
ros2 launch nav2_bringup bringup_launch.py \
  map:=$HOME/my_map.yaml use_sim_time:=true
```

Ожидаемо: запускаются map server, AMCL, planner, controller, BT navigator. В логах нет критических ошибок.

## Шаг 3. Задать начальную позу (5 минут)

В RViz:

1. Добавьте display `Map` с topic `/map`.
2. Нажмите `2D Pose Estimate`.
3. Укажите примерное положение робота на карте.

Проверьте:

```bash
ros2 run tf2_ros tf2_echo map base_link
```

Ожидаемо: transform существует.

## Шаг 4. Отправить goal (10 минут)

Через RViz нажмите `Nav2 Goal` и укажите точку на свободной части карты.

Или через CLI:

```bash
ros2 action send_goal /navigate_to_pose \
  nav2_msgs/action/NavigateToPose \
  "{pose: {header: {frame_id: map}, pose: {position: {x: 1.0, y: 0.0, z: 0.0}, orientation: {w: 1.0}}}}" \
  --feedback
```

Ожидаемо: feedback показывает прогресс, робот движется к цели.

## Шаг 5. Отменить goal (6 минут)

В CLI нажмите `Ctrl+C` и запросите cancel. В RViz используйте кнопку отмены, если доступна.

Проверьте статус:

```bash
ros2 action list -t
ros2 action info /navigate_to_pose
```

Ожидаемо: goal завершается со статусом canceled. Робот не обязан остановиться мгновенно: server обрабатывает отмену.

## Шаг 6. Проверить компоненты (5 минут)

```bash
ros2 node list
ros2 topic echo /cmd_vel --once
ros2 topic echo /amcl_pose --once
```

Найдите planner, controller, BT navigator и AMCL. Объясните, кто публикует `/cmd_vel`.

## Шаг 7. Остановить систему (2 минуты)

`Ctrl+C` в терминалах Nav2 и Gazebo. Проверьте, что узлы завершены.

## Проверка результата

- Nav2 запускается с картой.
- `map → base_link` существует после начальной позы.
- Goal выполняется, feedback виден.
- Cancel возвращает статус отмены.
- Студент объясняет роли planner/controller.

## Вопросы студентам

1. Чем planner отличается от controller?
2. Зачем нужен локальный costmap?
3. Почему cancel не заменяет E-stop?
4. Что произойдёт, если начальная поза неверна?

## Типичные ошибки

| Симптом | Причина | Исправление |
| --- | --- | --- |
| Goal отклонён | Нет карты или `map→odom` | Проверить Nav2 и позу |
| Робот не едет | Нет controller/cmd_vel | Проверить логи |
| Путь не строится | Goal вне карты | Выбрать свободную точку |
| Робот застревает | Узкий проход | Изменить цель |
| Cancel не срабатывает | Server занят | Проверить статус |

## Дополнительное задание

Отправьте цель в другую точку и сравните feedback. Не увеличивайте скорость и не отправляйте goal на реальный робот. Запишите, какие компоненты были активны.

## Ссылки

- [`2_knowledge/nav2_bridge.md`](../2_knowledge/nav2_bridge.md)
- [`2_knowledge/actions.md`](../2_knowledge/actions.md)
- [`2_code/gazebo_demo/`](../2_code/gazebo_demo/)
- [Nav2 documentation](https://docs.nav2.org/)
- [NavigateToPose](https://docs.nav2.org/commander_server/index.html)
