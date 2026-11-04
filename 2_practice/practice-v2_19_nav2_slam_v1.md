# Практика-v2 19: карта и SLAM

## Цель

Запустить SLAM в Gazebo, построить карту при движении робота, проверить `map → odom` и сохранить карту в файлы.

## Предварительные требования

- Открыт общий Dev Container уровня 2 с ROS 2 Jazzy.
- Установлены `slam_toolbox` и `nav2_map_server` (пересоберите контейнер после обновления Dockerfile).
- Пакет `gazebo_demo` собран.
- Workspace `~/ros2_ws` существует.

## Что получится

- работающий `/map` в ROS 2;
- карта, которая растёт при движении;
- файлы `~/my_map.pgm` и `~/my_map.yaml`;
- понимание связи `map → odom → base_link`.

## Шаг 1. Запустить симуляцию (5 минут)

```bash
cd ~/ros2_ws
source install/setup.bash
ros2 launch gazebo_demo gazebo.launch.py
```

Проверьте, что `/scan` и `/odom` публикуются:

```bash
ros2 topic echo /scan --once
ros2 topic echo /odom --once
```

## Шаг 2. Запустить SLAM (5 минут)

Во втором терминале:

```bash
cd ~/ros2_ws
source install/setup.bash
ros2 launch slam_toolbox online_async_launch.py use_sim_time:=true
```

Ожидаемо: узел `slam_toolbox` работает, появляется topic `/map`.

## Шаг 3. Открыть карту в RViz (5 минут)

```bash
ros2 run rviz2 rviz2
```

Добавьте display `Map`, выберите topic `/map`, fixed frame `map`. Добавьте `LaserScan` для `/scan`, если нужно.

## Шаг 4. Проехать по помещению (10 минут)

В третьем терминале медленно ведите робота:

```bash
ros2 topic pub --rate 5 /cmd_vel geometry_msgs/msg/Twist \
  "{linear: {x: 0.15}, angular: {z: 0.0}}"
```

Через несколько секунд остановите `Ctrl+C` и поверните:

```bash
ros2 topic pub --rate 5 /cmd_vel geometry_msgs/msg/Twist \
  "{linear: {x: 0.0}, angular: {z: 0.3}}"
```

Остановите `Ctrl+C` и отправьте нулевую скорость. Карта должна заполняться по мере движения и поворотов.

## Шаг 5. Проверить TF (5 минут)

```bash
ros2 run tf2_ros tf2_echo map base_link
ros2 run tf2_tools view_frames
```

Ожидаемо: `map → odom → base_link` существует, `slam_toolbox` публикует `map → odom`.

## Шаг 6. Сохранить карту (7 минут)

```bash
ros2 run nav2_map_server map_saver_cli -f ~/my_map
ls -l ~/my_map.pgm ~/my_map.yaml
```

Откройте YAML и найдите `resolution`, `origin` и `image`. Эти параметры понадобятся для локализации.

## Шаг 7. Остановить систему (3 минуты)

Остановите `slam_toolbox` и Gazebo через `Ctrl+C`. Проверьте:

```bash
ros2 node list
```

Ожидаемо: узлы завершены.

## Проверка результата

- `/map` существует и обновляется.
- `map → base_link` вычисляется.
- Карта сохраняется в PGM и YAML.
- В YAML есть разрешение и origin.
- Студент объясняет, кто публикует `map → odom`.

## Вопросы студентам

1. Чем SLAM отличается от локализации на готовой карте?
2. Почему для SLAM нужны `/scan`, `/odom` и TF?
3. Что произойдёт, если робот будет двигаться слишком быстро?
4. Зачем нужен `map → odom`?

## Типичные ошибки

| Симптом | Причина | Исправление |
| --- | --- | --- |
| Карта не растёт | Нет `/scan` или `/odom` | Проверить topics |
| Карта пустая | Робот не двигался | Проехать по помещению |
| `map → odom` нет | SLAM не запущен | Проверить узел |
| Карта «плывёт» | Быстрый поворот или шум | Снизить скорость |
| Сохранение не работает | Нет `nav2_map_server` | Установить пакет |

## Дополнительное задание

Постройте карту второго помещения или измените маршрут. Сохраните её под другим именем и сравните размеры. Не используйте реального робота в этом упражнении.

## Ссылки

- [`2_knowledge/nav2_bridge.md`](../2_knowledge/nav2_bridge.md)
- [`2_knowledge/tf2.md`](../2_knowledge/tf2.md)
- [`2_code/gazebo_demo/`](../2_code/gazebo_demo/)
- [Nav2 SLAM tutorial](https://docs.nav2.org/tutorials/docs/navigation2_with_slam.html)
- [slam_toolbox](https://github.com/SteveMacenski/slam_toolbox)
