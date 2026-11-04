# Демонстрация: Gazebo и управление

## Цель

Показать, как модель из URDF запускается в Gazebo, как bridge превращает симуляционные данные в ROS 2 topics и как команда скорости двигает робота в изолированной симуляции.

## Подготовка до занятия

1. Общий Dev Container уровня 2 открыт.
2. Пакет [`../2_code/gazebo_demo/`](../2_code/gazebo_demo/) собран:

```bash
cd ~/ros2_ws
colcon build --packages-select gazebo_demo
source install/setup.bash
```

3. Проверены `ros_gz_sim`, `ros_gz_bridge`, `ros2 topic`.
4. Для уровня 3 подготовлены `simulation.md` и `ros2_control.md`.

## Контейнер

- Уровень 2: общий Dev Container `.devcontainer/` с ROS 2 Jazzy и `ros_gz`.
- Уровень 3: контейнер `3_Robot/TIAgo_humble/` с Gazebo Classic 11.

## Контекст для студентов

> «URDF описал тело. Gazebo добавляет физику: гравитацию, контакты и сенсоры. Сегодня мы увидим, как команда из ROS 2 двигает модель в симуляции».

## Что показать

### 1. Запуск

```bash
ros2 launch gazebo_demo gazebo.launch.py
```

Покажите Gazebo с моделью и RViz2.

**Что сказать:** «Launch запускает Gazebo, `robot_state_publisher`, спавн модели и bridge».

### 2. Topics

Во втором терминале:

```bash
ros2 topic list -t
ros2 topic echo /odom --once
ros2 topic echo /scan --once
```

**Что сказать:** «Bridge переводит сообщения Gazebo в ROS 2-типы. Без него ROS-узлы не увидят сенсоры».

### 3. Нулевая команда

```bash
ros2 topic pub --once /cmd_vel geometry_msgs/msg/Twist \
  "{linear: {x: 0.0}, angular: {z: 0.0}}"
```

**Что сказать:** «Нулевая скорость — безопасная проверка, что канал работает».

### 4. Малое движение

```bash
ros2 topic pub --rate 5 /cmd_vel geometry_msgs/msg/Twist \
  "{linear: {x: 0.2}, angular: {z: 0.0}}"
```

Остановите через `Ctrl+C`, затем отправьте нулевую скорость.

**Что сказать:** «Команда проходит через bridge и plugin DiffDrive. В полноценной системе этот путь может идти через `ros2_control`».

### 5. Остановка

```bash
ros2 topic pub --once /cmd_vel geometry_msgs/msg/Twist \
  "{linear: {x: 0.0}, angular: {z: 0.0}}"
```

**Что сказать:** «Остановка — обязательная часть любого motion-теста. На реальном роботе такие команды без инструктора запрещены».

### 6. Уровень 3: TIAGo

Покажите `simulation.md` и `ros2_control.md`. Если контейнер запущен, выполните:

```bash
ros2 control list_controllers
ros2 control list_hardware_interfaces
```

**Что сказать:** «В TIAGo управление идёт через `controller_manager`, а не через простой plugin. Сравните два пути».

## Ожидаемый результат

- Модель видна в Gazebo.
- `/cmd_vel`, `/odom`, `/scan` имеют ожидаемые типы.
- Робот стоит при нулевой скорости и едет при малой.
- После остановки узлы завершаются.
- Студент объясняет разницу plugin/`ros2_control`.

## Типичные проблемы

| Симптом | Причина | Исправление |
| --- | --- | --- |
| Модель не видна | Ошибка spawn/xacro | Проверить лог launch |
| Нет `/cmd_vel` | Нет bridge | Проверить `ros_gz_bridge` |
| Робот не едет | Нулевая скорость | Отправить ненулевую |
| `/scan` пуст | Нет сенсора | Проверить URDF |
| GUI не открывается | Нет дисплея | Использовать CLI |

## План Б

- Если Gazebo не запускается, показать `topic list` и сохранённый вывод.
- Если GUI недоступен, объяснить движение по `/odom`.
- Если TIAGo недоступен, разобрать `simulation.md` и `ros2_control.md` статически.
- Если bridge не работает, показать конфигурацию launch и типы.

## Ссылки на материалы курса

- [`../2_knowledge/simulation.md`](../2_knowledge/simulation.md)
- [`../2_knowledge/ros2_control.md`](../2_knowledge/ros2_control.md)
- [`../2_practice/practice-v2_18_gazebo_control_v1.md`](../2_practice/practice-v2_18_gazebo_control_v1.md)
- [`../2_homework/homework-v2_18_gazebo_control_v1.md`](../2_homework/homework-v2_18_gazebo_control_v1.md)
- [`../2_code/gazebo_demo/`](../2_code/gazebo_demo/)

## Связь с роботом

В TIAGo Gazebo Classic используется для симуляции, а `controller_manager` управляет приводами через `ros2_control`. Понимание обоих путей помогает читать launch-файлы и не путать симуляционный plugin с реальным контроллером.
