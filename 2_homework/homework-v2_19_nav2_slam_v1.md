# Домашняя работа-v2 19: карта и SLAM

## Цель

Построить карту в симуляции, сохранить её и объяснить, какие данные и frame-ы нужны для SLAM и локализации.

## Связь с темой занятия

На занятии 19 студент запускал `slam_toolbox` и сохранял карту. Дома он повторяет цикл самостоятельно и готовит карту для навигации на занятии 20.

## Предварительные требования

- Выполнены домашние задания 17–18: есть URDF и опыт запуска Gazebo.
- Открыт Dev Container Jazzy; доступны `slam_toolbox`, `nav2_map_server`.
- ROS 2 не устанавливается на хост.

## Шаг к виртуальной модели робота

У модели появляется карта окружения. Это первый шаг к навигации: без карты и локализации робот не сможет строить глобальный маршрут.

## Шаги

### Шаг 1. Запустить Gazebo

```bash
cd ~/ros2_ws
source install/setup.bash
ros2 launch gazebo_demo gazebo.launch.py
```

### Шаг 2. Запустить SLAM

```bash
ros2 launch slam_toolbox online_async_launch.py use_sim_time:=true
```

### Шаг 3. Построить карту

В RViz добавьте `Map` с topic `/map` и fixed frame `map`. Медленно проведите робота по помещению:

```bash
ros2 topic pub --rate 5 /cmd_vel geometry_msgs/msg/Twist \
  "{linear: {x: 0.15}, angular: {z: 0.0}}"
```

Остановите `Ctrl+C`, поверните, снова проедьте. Не увеличивайте скорость: карта может «поплыть».

### Шаг 4. Проверить TF

```bash
ros2 run tf2_ros tf2_echo map base_link
ros2 run tf2_tools view_frames
```

Убедитесь, что цепочка `map → odom → base_link` существует.

### Шаг 5. Сохранить карту

```bash
ros2 run nav2_map_server map_saver_cli -f ~/my_map
```

Проверьте файлы:

```bash
ls -l ~/my_map.pgm ~/my_map.yaml
```

### Шаг 6. Разобрать YAML

Откройте `~/my_map.yaml` и запишите в дневник:

- `resolution`;
- `origin`;
- путь к `image`;
- `occupied_thresh` и `free_thresh`.

Объясните, что означает разрешение карты и как оно связано с размером клетки.

### Шаг 7. Записать ограничения

В `~/my_robot/diary.md` ответьте:

- какие topics нужны SLAM;
- кто публикует `map → odom`;
- почему быстрый поворот ухудшает карту;
- чем симуляция отличается от реального лидара;
- какие данные понадобятся для Nav2.

### Шаг 8. Сохранить в Git

```bash
cd ~/my_robot
mkdir -p maps
cp ~/my_map.pgm ~/my_map.yaml maps/
git status --short
git add maps diary.md
git commit -m "Add SLAM map for simulation"
```

Карта может быть большой; проверьте `.gitignore` и не добавляйте лишние данные.

## Ожидаемый результат

- Карта построена и сохранена.
- `map → base_link` вычисляется.
- YAML содержит разрешение и origin.
- В дневнике объяснены входы SLAM и ограничения.
- Карта добавлена в личный репозиторий.

## Вопросы для самопроверки

1. Почему SLAM требует движения робота?
2. Чем `map` отличается от `odom`?
3. Почему карта может «поплыть»?
4. Какие данные нужны для локализации на готовой карте?

## Критерии оценки

- карта построена в симуляции;
- `map → odom → base_link` существует;
- файлы PGM и YAML сохранены;
- в дневнике объяснены параметры карты;
- нет команд на реальный робот.

## Типичные ошибки

| Симптом | Причина | Исправление |
| --- | --- | --- |
| Карта не растёт | Нет `/scan`/`/odom` | Проверить topics |
| `map → odom` нет | SLAM не запущен | Проверить узел |
| Карта искажена | Быстрое движение | Снизить скорость |
| Сохранение не работает | Нет `nav2_map_server` | Установить пакет |
| YAML не открывается | Ошибка пути | Проверить `~/my_map.yaml` |

## Ссылки

- [`2_knowledge/nav2_bridge.md`](../2_knowledge/nav2_bridge.md)
- [`2_knowledge/tf2.md`](../2_knowledge/tf2.md)
- [`practice-v2_19_nav2_slam_v1.md`](../2_practice/practice-v2_19_nav2_slam_v1.md)
- [Nav2 SLAM tutorial](https://docs.nav2.org/tutorials/docs/navigation2_with_slam.html)
- [slam_toolbox](https://github.com/SteveMacenski/slam_toolbox)
