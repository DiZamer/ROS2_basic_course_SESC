# Практика-v2 18: Gazebo и управление

## Цель

Запустить модель в Gazebo, проверить bridge topics и отправить безопасную команду скорости в изолированной симуляции.

## Предварительные требования

- Открыт общий Dev Container уровня 2 с ROS 2 Jazzy.
- Доступны `ros_gz_sim`, `ros_gz_bridge`, `robot_state_publisher`, `rviz2`.
- Workspace `~/ros2_ws` существует.
- Пакет `gazebo_demo` не занят.

## Что получится

- модель `simple_robot` в Gazebo;
- topics `/cmd_vel`, `/odom`, `/scan`, `/camera/image_raw`;
- робот стоит при нулевой команде и едет при малой скорости;
- студент объясняет путь команды до колёс.

## Шаг 1. Собрать пример (5 минут)

Из корня проекта:

```bash
cd /workspaces/ROS2_basic_course_SESC
cp -r 2_code/gazebo_demo ~/ros2_ws/src/
cd ~/ros2_ws
colcon build --packages-select gazebo_demo
source install/setup.bash
```

## Шаг 2. Запустить Gazebo (8 минут)

```bash
ros2 launch gazebo_demo gazebo.launch.py
```

Ожидаемо: открывается Gazebo с моделью и RViz2. В терминале видны `robot_state_publisher`, spawn и bridge.

Если GUI недоступен, проверьте лог и перейдите к проверке topics; модель может работать без окна.

## Шаг 3. Проверить topics (8 минут)

Во втором терминале:

```bash
cd ~/ros2_ws
source install/setup.bash
ros2 topic list -t
ros2 topic echo /odom --once
ros2 topic echo /scan --once
ros2 topic hz /scan
```

Ожидаемо: `/cmd_vel` имеет тип `geometry_msgs/msg/Twist`, `/odom` — `nav_msgs/msg/Odometry`, `/scan` — `sensor_msgs/msg/LaserScan`.

## Шаг 4. Остановить робота (5 минут)

```bash
ros2 topic pub --once /cmd_vel geometry_msgs/msg/Twist \
  "{linear: {x: 0.0}, angular: {z: 0.0}}"
```

Ожидаемо: робот остаётся на месте. Это проверка, что командный topic доходит до симуляции.

## Шаг 5. Малое движение (8 минут)

```bash
ros2 topic pub --rate 5 /cmd_vel geometry_msgs/msg/Twist \
  "{linear: {x: 0.2}, angular: {z: 0.0}}"
```

Наблюдайте движение 1–2 секунды, затем `Ctrl+C`. Сразу отправьте нулевую скорость из шага 4.

Ожидаемо: робот проезжает небольшое расстояние, `/odom` обновляется.

## Шаг 6. Проверить одометрию (4 минуты)

```bash
ros2 topic echo /odom --once
```

Сравните положение с ожиданием. Не требуется точная метрология: важно увидеть, что данные меняются после движения.

## Шаг 7. Остановить систему (2 минуты)

`Ctrl+C` в терминале launch. Проверьте:

```bash
ros2 node list
```

Ожидаемо: узлы симуляции завершились.

## Проверка результата

- Gazebo показывает модель.
- Bridge topics имеют ожидаемые типы.
- Нулевая команда не двигает робота.
- Малая скорость двигает робота и меняет `/odom`.
- После остановки узлы завершены.

## Вопросы студентам

1. Что считает Gazebo, а что — ROS 2-узлы?
2. Зачем нужен `ros_gz_bridge`?
3. Чем plugin DiffDrive отличается от `ros2_control`?
4. Почему команду движения нельзя отправлять на реальный робот в этом упражнении?

## Типичные ошибки

| Симптом | Причина | Исправление |
| --- | --- | --- |
| Модель не появилась | Ошибка spawn/xacro | Проверить лог launch |
| Нет `/cmd_vel` | Нет bridge/plugin | Проверить `topic list` |
| Робот не едет | Нулевая скорость или plugin | Проверить команду и bridge |
| `/scan` пуст | Нет сенсора или bridge | Проверить URDF и bridge |
| GUI не открывается | Нет дисплея | Использовать CLI и план Б |

## Дополнительное задание

Отправьте команду с небольшой угловой скоростью `angular.z = 0.3` и наблюдайте поворот. Не увеличивайте скорость и не выполняйте тест вне симуляции. Запишите, как изменился `/odom`.

## Ссылки

- [`2_knowledge/simulation.md`](../2_knowledge/simulation.md)
- [`2_knowledge/ros2_control.md`](../2_knowledge/ros2_control.md)
- [`2_code/gazebo_demo/`](../2_code/gazebo_demo/)
- [Gazebo documentation](https://gazebosim.org/docs)
- [ros_gz bridge](https://github.com/gazebosim/ros_gz)
