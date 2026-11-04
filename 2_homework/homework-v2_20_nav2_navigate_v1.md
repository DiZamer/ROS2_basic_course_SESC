# Домашняя работа-v2 20: навигация Nav2

## Цель

Пройти маршрут в симуляции через `/navigate_to_pose`, зафиксировать feedback и объяснить, какие компоненты Nav2 участвуют в выполнении.

## Связь с темой занятия

На занятии 20 студент запускал Nav2 с картой и отправлял goal. Дома он повторяет маршрут, проверяет отмену и документирует поведение системы.

## Предварительные требования

- Выполнены домашние задания 17–19: есть Gazebo, URDF и карта `~/my_map.yaml`.
- Открыт Dev Container Jazzy; установлен `nav2_bringup`.
- ROS 2 не устанавливается на хост.

## Шаг к виртуальной модели робота

Модель получает глобальную навигацию: карту, локализацию, планировщик и контроллер. Это последний шаг перед мини-проектом.

## Шаги

### Шаг 1. Запустить Gazebo и Nav2

```bash
cd ~/ros2_ws
source install/setup.bash
ros2 launch gazebo_demo gazebo.launch.py
```

Во втором терминале:

```bash
ros2 launch nav2_bringup bringup_launch.py \
  map:=$HOME/my_map.yaml use_sim_time:=true
```

### Шаг 2. Проверить интерфейсы

```bash
ros2 action list -t
ros2 action info /navigate_to_pose
ros2 topic echo /amcl_pose --once
```

Убедитесь, что action имеет тип `nav2_msgs/action/NavigateToPose`, а AMCL публикует позу.

### Шаг 3. Задать начальную позу

В RViz используйте `2D Pose Estimate` и укажите положение робота на карте. Проверьте:

```bash
ros2 run tf2_ros tf2_echo map base_link
```

### Шаг 4. Отправить goal

Выберите точку на свободной части карты. Через CLI:

```bash
ros2 action send_goal /navigate_to_pose \
  nav2_msgs/action/NavigateToPose \
  "{pose: {header: {frame_id: map}, pose: {position: {x: 1.0, y: 0.0, z: 0.0}, orientation: {w: 1.0}}}}" \
  --feedback
```

Наблюдайте feedback. Запишите, какие поля меняются.

### Шаг 5. Отменить goal

Нажмите `Ctrl+C` во время выполнения. Проверьте статус:

```bash
ros2 action info /navigate_to_pose
```

Ожидаемо: статус canceled. Объясните, почему робот не обязан остановиться мгновенно.

### Шаг 6. Проверить компоненты

```bash
ros2 node list
ros2 topic echo /cmd_vel --once
```

Найдите planner, controller, BT navigator, AMCL и map server. Запишите, кто публикует `/cmd_vel`.

### Шаг 7. Записать результат

В `~/my_robot/diary.md` укажите:

- карту и начальную позу;
- цель и feedback;
- статус после отмены;
- роли planner/controller;
- что нужно проверить на реальном роботе.

### Шаг 8. Сохранить в Git

```bash
cd ~/my_robot
git status --short
git add diary.md
git commit -m "Document Nav2 navigation experiment"
```

Не добавляйте `build/`, `install/`, `log/` и большие логи.

## Ожидаемый результат

- Goal выполняется в симуляции.
- Feedback и статус наблюдаемы.
- Cancel возвращает canceled.
- В дневнике описаны компоненты и ограничения.
- Изменения сохранены в Git.

## Вопросы для самопроверки

1. Чем planner отличается от controller?
2. Зачем нужен локальный costmap?
3. Почему cancel не является E-stop?
4. Что произойдёт при неверной начальной позе?

## Критерии оценки

- Nav2 запускается с картой;
- goal отправлен и выполнен;
- feedback и статус зафиксированы;
- cancel проверен;
- роли компонентов объяснены.

## Типичные ошибки

| Симптом | Причина | Исправление |
| --- | --- | --- |
| Goal отклонён | Нет карты/локализации | Проверить `map→odom` |
| Робот не едет | Нет controller | Проверить логи |
| Путь не строится | Цель вне карты | Выбрать свободную точку |
| Робот застревает | Узкий проход | Изменить цель |
| Cancel не срабатывает | Server занят | Проверить статус |

## Ссылки

- [`2_knowledge/nav2_bridge.md`](../2_knowledge/nav2_bridge.md)
- [`2_knowledge/actions.md`](../2_knowledge/actions.md)
- [`practice-v2_20_nav2_navigate_v1.md`](../2_practice/practice-v2_20_nav2_navigate_v1.md)
- [Nav2 documentation](https://docs.nav2.org/)
- [NavigateToPose](https://docs.nav2.org/commander_server/index.html)
