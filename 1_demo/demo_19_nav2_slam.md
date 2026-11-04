# Демонстрация: карта и SLAM

## Цель

Показать, как `slam_toolbox` строит карту из `/scan` и `/odom`, как выглядит `map → odom → base_link` и как сохранить карту для навигации.

## Подготовка до занятия

1. Общий Dev Container уровня 2 открыт; установлены `slam_toolbox`, `nav2_map_server`.
2. Пакет [`../2_code/gazebo_demo/`](../2_code/gazebo_demo/) собран.
3. Проверены `ros2 launch`, `rviz2`, `map_saver_cli`.
4. Для уровня 3 подготовлены `navigation.md` и `tf_frames.md`.

## Контейнер

- Уровень 2: общий Dev Container `.devcontainer/` с ROS 2 Jazzy.
- Уровень 3: контейнер `3_Robot/TIAgo_humble/` с ROS 2 Humble.

## Контекст для студентов

> «Робот видит стены, но не знает, где они на плане. SLAM одновременно строит план и определяет, где находится робот».

## Что показать

### 1. Запуск Gazebo и SLAM

```bash
ros2 launch gazebo_demo gazebo.launch.py
ros2 launch slam_toolbox online_async_launch.py use_sim_time:=true
```

Покажите оба терминала.

**Что сказать:** «SLAM получает `/scan`, `/odom` и TF. Без любого из этих входов карта не построится корректно».

### 2. Карта в RViz

Добавьте `Map` с topic `/map`, fixed frame `map`. Покажите пустую карту в начале.

**Что сказать:** «Сначала карта почти пустая. Она будет расти по мере движения».

### 3. Движение

```bash
ros2 topic pub --rate 5 /cmd_vel geometry_msgs/msg/Twist \
  "{linear: {x: 0.15}, angular: {z: 0.0}}"
```

Через несколько секунд `Ctrl+C`, затем поворот:

```bash
ros2 topic pub --rate 5 /cmd_vel geometry_msgs/msg/Twist \
  "{linear: {x: 0.0}, angular: {z: 0.3}}"
```

Остановите и отправьте нулевую скорость.

**Что сказать:** «Карта растёт там, где проехал лидар. Быстрое движение ухудшает сопоставление».

### 4. TF

```bash
ros2 run tf2_ros tf2_echo map base_link
ros2 run tf2_tools view_frames
```

Покажите цепочку `map → odom → base_link`.

**Что сказать:** «SLAM публикует `map → odom`, а одометрия — `odom → base_link`. Вместе они дают положение на карте».

### 5. Сохранение

```bash
ros2 run nav2_map_server map_saver_cli -f ~/my_map
ls -l ~/my_map.pgm ~/my_map.yaml
```

Откройте YAML и покажите `resolution` и `origin`.

**Что сказать:** «Карта — это файлы, а не только окно RViz. Их можно передать навигации».

### 6. Уровень 3: TIAGo

Покажите `navigation.md` и `tf_frames.md`. Если контейнер запущен, проверьте `/map` и `map → odom`. Не останавливайте SLAM в общей сессии.

**Что сказать:** «В TIAGo та же идея, но с реальными картами и навигационным стеком».

## Ожидаемый результат

- `/map` появляется и обновляется.
- Карта растёт при движении.
- `map → base_link` вычисляется.
- Файлы PGM и YAML сохранены.
- Студент объясняет входы SLAM и роль transform-ов.

## Типичные проблемы

| Симптом | Причина | Исправление |
| --- | --- | --- |
| Карта не растёт | Нет `/scan`/`/odom` | Проверить topics |
| `map → odom` нет | SLAM не запущен | Проверить узел |
| Карта искажена | Быстрое движение | Снизить скорость |
| Сохранение не работает | Нет `nav2_map_server` | Установить пакет |
| GUI недоступен | Нет дисплея | Использовать CLI и сохранение |

## План Б

- Если SLAM не запускается, показать сохранённую карту и `tf2_echo`.
- Если GUI недоступен, использовать `ros2 topic echo /map --once`.
- Если TIAGo недоступен, разобрать `navigation.md` статически.
- Если карта не сохраняется, проверить `nav2_map_server` и путь.

## Ссылки на материалы курса

- [`../2_knowledge/nav2_bridge.md`](../2_knowledge/nav2_bridge.md)
- [`../2_knowledge/tf2.md`](../2_knowledge/tf2.md)
- [`../2_practice/practice-v2_19_nav2_slam_v1.md`](../2_practice/practice-v2_19_nav2_slam_v1.md)
- [`../2_homework/homework-v2_19_nav2_slam_v1.md`](../2_homework/homework-v2_19_nav2_slam_v1.md)
- [`../2_code/gazebo_demo/`](../2_code/gazebo_demo/)

## Связь с роботом

В TIAGo SLAM и локализация работают с реальными сенсорами и картами. Ошибка в tf или одометрии проявляется как «плывущая» карта и неуверенная навигация. Понимание этих связей готовит к занятию 20.
