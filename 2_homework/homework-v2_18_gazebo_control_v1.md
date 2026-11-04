# Домашняя работа-v2 18: симуляция и управление

## Цель

Запустить модель в Gazebo, зафиксировать bridge-интерфейсы и объяснить, как команда скорости доходит до колёс. Сравнить простой plugin с `ros2_control`.

## Связь с темой занятия

На занятии 18 студент запускал `gazebo_demo` и отправлял `/cmd_vel` в симуляцию. Дома он повторяет запуск, документирует интерфейсы и готовит модель к следующему шагу — навигации.

## Предварительные требования

- Выполнены домашние задания 17: есть `my_robot_description` и URDF.
- Открыт Dev Container Jazzy; доступны `ros_gz_sim`, `ros_gz_bridge`, `ros2 topic`.
- ROS 2 не устанавливается на хост.

## Шаг к виртуальной модели робота

Модель получает физический мир и управление. Это ещё не навигация, но уже проверка того, что команда скорости и одометрия работают в симуляции.

## Шаги

### Шаг 1. Запустить пример

```bash
cd ~/ros2_ws
source install/setup.bash
ros2 launch gazebo_demo gazebo.launch.py
```

Если пакет не собран:

```bash
cd /workspaces/ROS2_basic_course_SESC
cp -r 2_code/gazebo_demo ~/ros2_ws/src/
cd ~/ros2_ws
colcon build --packages-select gazebo_demo
source install/setup.bash
```

### Шаг 2. Записать интерфейсы

Во втором терминале:

```bash
ros2 topic list -t
ros2 topic echo /odom --once
ros2 topic echo /scan --once
```

Заполните таблицу в `~/my_robot/diary.md`:

| Topic | Тип | Источник | Потребитель |
| --- | --- | --- | --- |
| `/cmd_vel` | `geometry_msgs/msg/Twist` | ? | ? |
| `/odom` | `nav_msgs/msg/Odometry` | ? | ? |
| `/scan` | `sensor_msgs/msg/LaserScan` | ? | ? |
| `/camera/image_raw` | `sensor_msgs/msg/Image` | ? | ? |

Источник — Gazebo plugin или bridge; потребитель — future navigation/perception.

### Шаг 3. Проверить движение

```bash
ros2 topic pub --once /cmd_vel geometry_msgs/msg/Twist \
  "{linear: {x: 0.0}, angular: {z: 0.0}}"
ros2 topic pub --rate 5 /cmd_vel geometry_msgs/msg/Twist \
  "{linear: {x: 0.2}, angular: {z: 0.0}}"
```

Остановите вторую команду через `Ctrl+C` и сразу отправьте нулевую скорость.

### Шаг 4. Сравнить odom

```bash
ros2 topic echo /odom --once
```

Запишите, изменилось ли положение. Объясните, почему одометрия не является абсолютной картой.

### Шаг 5. Сравнить два пути управления

Прочитайте `3_Robot/TIAgo_humble/docs/ros2_control.md` и `simulation.md`. Заполните таблицу:

| Вопрос | Gazebo plugin | `ros2_control` |
| --- | --- | --- |
| Кто принимает `/cmd_vel`? | | |
| Где контроллер? | | |
| Как подключены приводы? | | |
| Когда подходит? | | |

Не запускайте переключение контроллеров на реальном роботе.

### Шаг 6. Записать вывод

В дневнике ответьте:

- какие topics появились благодаря bridge;
- что произошло после нулевой и малой скорости;
- чем plugin отличается от `ros2_control`;
- какие данные понадобятся для Nav2.

### Шаг 7. Сохранить в Git

```bash
cd ~/my_robot
git status --short
git add diary.md
git commit -m "Document Gazebo simulation interfaces"
```

Если вы добавляли код, добавьте только исходники, не `build/`, `install/`, `log/`.

## Ожидаемый результат

- Модель запускается в Gazebo.
- Topics имеют ожидаемые типы.
- Нулевая команда останавливает робота, малая — двигает.
- В дневнике заполнены таблицы интерфейсов и сравнение plugin/`ros2_control`.
- Изменения сохранены в Git.

## Вопросы для самопроверки

1. Зачем нужен bridge между Gazebo и ROS 2?
2. Почему `/odom` не заменяет карту?
3. Чем `controller_manager` отличается от Gazebo plugin?
4. Какие topics понадобятся Nav2?

## Критерии оценки

- модель запускается и видна;
- интерфейсы описаны с типами и потребителями;
- движение проверено в симуляции;
- сравнение plugin/`ros2_control` аргументировано;
- нет команд на реальный робот.

## Типичные ошибки

| Симптом | Причина | Исправление |
| --- | --- | --- |
| Модель не видна | Ошибка spawn | Проверить лог launch |
| Нет `/cmd_vel` | Нет bridge | Проверить `ros_gz_bridge` |
| Робот не едет | Нулевая скорость | Отправить ненулевую |
| `/scan` пуст | Нет сенсора | Проверить URDF и bridge |
| `ros2 control` не работает | Нет controller_manager | Это нормально для gz-demo |

## Ссылки

- [`2_knowledge/simulation.md`](../2_knowledge/simulation.md)
- [`2_knowledge/ros2_control.md`](../2_knowledge/ros2_control.md)
- [`practice-v2_18_gazebo_control_v1.md`](../2_practice/practice-v2_18_gazebo_control_v1.md)
- [`2_code/gazebo_demo/`](../2_code/gazebo_demo/)
- [Gazebo documentation](https://gazebosim.org/docs)
- [ros2_control documentation](https://control.ros.org/)
