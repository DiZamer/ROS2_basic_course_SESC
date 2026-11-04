# Содержание занятия 18 · lecture-v2

## Паспорт и результат

Занятие 18 показывает, как модель из URDF попадает в симулятор и как команды управления доходят до приводов. Студент запускает Gazebo, проверяет topics через bridge и различает два пути управления: простой plugin и `ros2_control`.

К концу занятия студент:

- объясняет роль Gazebo в simulation-first;
- различает gz-sim и Gazebo Classic;
- показывает путь `/cmd_vel → plugin/controller → колёса`;
- читает topics `/cmd_vel`, `/odom`, `/scan`, `/camera/image_raw`;
- понимает назначение `ros2_control` и `controller_manager`;
- выполняет движение только в изолированной симуляции.

Формат: уровень 1 — 40 минут; уровень 2 — 40 минут; уровень 3 — 40 минут; затем домашняя работа.

## Зачем нужен симулятор

Gazebo добавляет к модели физику: гравитацию, контакты, трение, сенсоры и время симуляции. Это позволяет проверить движение и данные до реального робота. Симуляция не тождественна железу, но ловит ошибки геометрии, конфигурации и логики.

**Аналогия:** лётный тренажёр. Он не заменяет реальный полёт, но позволяет отработать процедуры и увидеть последствия ошибок без риска. В робототехнике simulation-first особенно важен, когда робот дорогой или опасный.

## Gazebo и ros2_control

Gazebo отвечает за физику и сенсоры. `ros2_control` — слой между ROS 2-командами и приводами. В простом учебном примере движение может обрабатывать Gazebo plugin. В полноценной системе команда проходит через `controller_manager` и контроллер, который взаимодействует с hardware interface.

| Путь | Компоненты | Когда использовать |
| --- | --- | --- |
| Простой plugin | `/cmd_vel` → gz-sim DiffDrive | быстрый учебный пример |
| `ros2_control` | `/cmd_vel` → controller → hardware interface | реальные приводы и сложные системы |

Не путайте эти пути. В TIAGo используется `ros2_control` и `controller_manager`, а не только Gazebo plugin.

## Модель и мир

`gazebo_demo` содержит:
- `urdf/simple_robot.urdf.xacro` — модель;
- `world/empty.sdf` — мир gz-sim;
- `launch/gazebo.launch.py` — запуск;
- `rviz/gazebo_demo.rviz` — визуализация.

Модель содержит корпус, колёса, лидар и камеру. Плагины gz-sim публикуют `/cmd_vel`, `/odom`, `/scan`, `/camera/image_raw` через bridge.

## Запуск

```bash
cd ~/ros2_ws
colcon build --packages-select gazebo_demo
source install/setup.bash
ros2 launch gazebo_demo gazebo.launch.py
```

Launch запускает Gazebo, `robot_state_publisher`, спавн модели, bridge и RViz2. Если GUI недоступен, используйте CLI и план Б.

## Проверка topics

```bash
ros2 topic list -t
ros2 topic echo /odom --once
ros2 topic echo /scan --once
ros2 topic hz /scan
```

`/cmd_vel` — команда скорости, `/odom` — одометрия, `/scan` — лидар, `/camera/image_raw` — камера. Типы должны совпадать с ожидаемыми.

## Движение в симуляции

```bash
ros2 topic pub --rate 5 /cmd_vel geometry_msgs/msg/Twist \
  "{linear: {x: 0.2}, angular: {z: 0.0}}"
```

Остановка — `Ctrl+C` и публикация нулевой скорости:

```bash
ros2 topic pub --once /cmd_vel geometry_msgs/msg/Twist \
  "{linear: {x: 0.0}, angular: {z: 0.0}}"
```

Это допустимо только в изолированной симуляции. На реальный робот команду не отправляем.

## ros2_control в TIAGo

В TIAGo `controller_manager` загружает контроллеры и связывает их с hardware interface. Проверить состояние можно командами:

```bash
ros2 control list_controllers
ros2 control list_hardware_interfaces
```

Не переключайте контроллеры на реальном роботе. В симуляции переходы выполняются по инструкции.

## Типичные ошибки

| Симптом | Причина | Исправление |
| --- | --- | --- |
| Модель не появилась | Ошибка spawn или xacro | Проверить лог launch |
| `/cmd_vel` не двигает | Нет bridge или plugin | Проверить `topic list` |
| `/scan` пуст | Нет bridge или сенсора | Проверить bridge |
| Робот «улетает» | Масса/инерция или физика | Проверить URDF и world |
| Контроллер не активен | Не выполнен переход | `ros2 control list_controllers` |

## Связи с материалами

- Теория: [`2_knowledge/simulation.md`](../2_knowledge/simulation.md), [`2_knowledge/ros2_control.md`](../2_knowledge/ros2_control.md).
- Практика: [`2_practice/practice-v2_18_gazebo_control_v1.md`](../2_practice/practice-v2_18_gazebo_control_v1.md).
- Демонстрация: [`1_demo/demo_18_gazebo_control.md`](../1_demo/demo_18_gazebo_control.md).
- Домашняя работа: [`2_homework/homework-v2_18_gazebo_control_v1.md`](../2_homework/homework-v2_18_gazebo_control_v1.md).
- Пример кода: [`2_code/gazebo_demo/`](../2_code/gazebo_demo/).
- Документация TIAGo: [`3_Robot/TIAgo_humble/docs/simulation.md`](../3_Robot/TIAgo_humble/docs/simulation.md), [`3_Robot/TIAgo_humble/docs/ros2_control.md`](../3_Robot/TIAgo_humble/docs/ros2_control.md).
- Источники: [Gazebo](https://gazebosim.org/docs), [ros2_control](https://control.ros.org/).
