# Домашняя работа-v2 17: URDF модели в rviz2

## Цель

Перенести геометрию собственной модели в URDF/Xacro, запустить её в `rviz2` и проверить дерево links, joints и TF.

## Связь с темой занятия

На занятии 17 студент запускал готовую модель и менял параметры Xacro. Дома он использует экспорт из RobotCAD или собирает упрощённую модель вручную, чтобы получить первый проверяемый URDF.

## Предварительные требования

- Выполнены домашние задания 4 и 15: есть CAD-проект и tf-дерево модели.
- Открыт Dev Container Jazzy; доступны `xacro`, `robot_state_publisher`, `joint_state_publisher`, `rviz2`.
- ROS 2 не устанавливается на хост.

## Шаг к виртуальной модели робота

Модель переходит от набора CAD-деталей и статических transform-ов к единому описанию. URDF станет входом для `rviz2`, Gazebo, `ros2_control` и MoveIt2.

## Шаги

### Шаг 1. Подготовить пакет описания

```bash
cd ~/my_robot/ros2_ws/src
ros2 pkg create --build-type ament_python --license Apache-2.0 \
  my_robot_description --dependencies xacro
cd my_robot_description
mkdir -p urdf launch rviz
```

### Шаг 2. Создать упрощённый Xacro

Создайте `urdf/my_robot.urdf.xacro`:

```xml
<?xml version="1.0"?>
<robot name="my_robot" xmlns:xacro="http://www.ros.org/wiki/xacro">
  <xacro:property name="base_length" value="0.40"/>
  <xacro:property name="base_width" value="0.30"/>
  <xacro:property name="base_height" value="0.12"/>

  <link name="base_link">
    <visual>
      <geometry>
        <box size="${base_length} ${base_width} ${base_height}"/>
      </geometry>
    </visual>
    <collision>
      <geometry>
        <box size="${base_length} ${base_width} ${base_height}"/>
      </geometry>
    </collision>
    <inertial>
      <mass value="5.0"/>
      <inertia ixx="0.05" ixy="0" ixz="0"
               iyy="0.08" iyz="0" izz="0.10"/>
    </inertial>
  </link>

  <link name="lidar_link">
    <visual>
      <geometry>
        <cylinder radius="0.04" length="0.05"/>
      </geometry>
    </visual>
  </link>
  <joint name="lidar_joint" type="fixed">
    <parent link="base_link"/>
    <child link="lidar_link"/>
    <origin xyz="0.1 0.0 0.12" rpy="0 0 0"/>
  </joint>
</robot>
```

Если используете экспорт RobotCAD, скопируйте его файлы и проверьте имена links/joints.

### Шаг 3. Создать launch

Создайте `launch/display.launch.py`:

```python
import os
from ament_index_python.packages import get_package_share_directory
from launch import LaunchDescription
from launch.substitutions import Command
from launch_ros.actions import Node
from launch_ros.parameter_descriptions import ParameterValue


def generate_launch_description():
    share = get_package_share_directory('my_robot_description')
    xacro_file = os.path.join(share, 'urdf', 'my_robot.urdf.xacro')
    robot_description = ParameterValue(
        Command(['xacro ', xacro_file]), value_type=str)

    return LaunchDescription([
        Node(package='robot_state_publisher',
             executable='robot_state_publisher',
             parameters=[{'robot_description': robot_description}],
             output='screen'),
        Node(package='joint_state_publisher',
             executable='joint_state_publisher',
             parameters=[{'robot_description': robot_description}],
             output='screen'),
        Node(package='rviz2', executable='rviz2', output='screen'),
    ])
```

### Шаг 4. Зарегистрировать файлы

В `setup.py` добавьте:

```python
(os.path.join('share', package_name, 'launch'), glob('launch/*.launch.py')),
(os.path.join('share', package_name, 'urdf'), glob('urdf/*.xacro')),
```

### Шаг 5. Собрать и запустить

```bash
cd ~/my_robot/ros2_ws
colcon build --packages-select my_robot_description
source install/setup.bash
ros2 launch my_robot_description display.launch.py
```

В `rviz2` добавьте RobotModel и TF, если они не загрузились автоматически.

### Шаг 6. Проверить TF

Во втором терминале:

```bash
ros2 run tf2_tools view_frames
ros2 run tf2_ros tf2_echo base_link lidar_link
```

Убедитесь, что имена совпадают с моделью и что transform вычисляется.

### Шаг 7. Записать результат

В `~/my_robot/diary.md` укажите:

- список links и joints;
- какие joints подвижные, а какие fixed;
- откуда взяты размеры;
- что показывает `view_frames`;
- какие детали пока упрощены.

### Шаг 8. Сохранить в Git

```bash
cd ~/my_robot
git status --short
git add ros2_ws/src/my_robot_description diary.md
git commit -m "Add URDF model and display launch"
```

## Ожидаемый результат

- `ros2 launch` открывает модель в `rviz2`.
- `view_frames` содержит `base_link` и `lidar_link`.
- `tf2_echo` возвращает заданное смещение.
- В дневнике перечислены links/joints и допущения.
- Изменения сохранены в Git.

## Вопросы для самопроверки

1. Почему URDF недостаточно для физической симуляции?
2. Чем `visual` отличается от `collision`?
3. Почему имена joints должны совпадать с будущими контроллерами?
4. Что произойдёт, если не запустить `robot_state_publisher`?

## Критерии оценки

- пакет `my_robot_description` создан официальным генератором;
- Xacro собирается без ошибок;
- модель видна в `rviz2`;
- TF содержит ожидаемые frame-ы;
- в дневнике описаны допущения и упрощения.

## Типичные ошибки

| Симптом | Причина | Исправление |
| --- | --- | --- |
| Модель не видна | Нет `robot_description` | Проверить launch |
| Ошибка xacro | Опечатка в теге | Прочитать сообщение |
| Нет TF | Не запущен `robot_state_publisher` | Запустить узел |
| Старая модель | Не пересобран пакет | `colcon build`, `source` |
| Неверная геометрия | Ошибка в размерах | Сверить с CAD |

## Ссылки

- [`2_knowledge/urdf_xacro.md`](../2_knowledge/urdf_xacro.md)
- [`practice-v2_17_urdf_rviz_v1.md`](../2_practice/practice-v2_17_urdf_rviz_v1.md)
- [`2_code/urdf_demo/`](../2_code/urdf_demo/)
- [ROS 2 Jazzy: URDF tutorials](https://docs.ros.org/en/jazzy/Tutorials/Intermediate/URDF/URDF-Main.html)
- [ROS 2 Jazzy: Using Xacro](https://docs.ros.org/en/jazzy/Tutorials/Intermediate/URDF/Using-Xacro-to-Clean-Up-a-URDF-File.html)
