# Домашняя работа-v2 15: tf-дерево модели

## Цель

Добавить в личный проект статические transform-ы для сенсоров модели и проверить дерево координат через `tf2_echo` и `view_frames`.

## Связь с темой занятия

На занятии 15 студент запускал `world → base_link → lidar_link` и видел, как складываются смещения. Дома он описывает крепления сенсоров собственной модели: лидара, камеры и, при необходимости, основания руки.

## Предварительные требования

- Выполнены домашние задания 7–14: существует `~/my_robot/ros2_ws` и пакет `my_robot_core`.
- Открыт Dev Container Jazzy; доступны `tf2_ros`, `tf2_tools`.
- ROS 2 не устанавливается на хост.

## Шаг к виртуальной модели робота

У модели появляется координатная структура: корпус и точки крепления сенсоров. На занятии 17 эти же связи будут взяты из URDF/Xacro, а пока мы задаём их статическими transform-ами.

## Шаги

### Шаг 1. Определить frame-ы модели

Запишите в `~/my_robot/diary.md`:

- `base_link` — корпус;
- `lidar_link` — лидар;
- `camera_link` — камера;
- `arm_base_link` — основание руки, если оно есть.

Для каждого укажите приблизительное смещение от `base_link` в метрах. Не придумывайте точные значения: это первая оценка.

### Шаг 2. Создать launch-файл

Создайте `my_robot_core/launch/model_tf.launch.py`:

```python
from launch import LaunchDescription
from launch_ros.actions import Node


def _static(name, x, y, z, parent, child):
    return Node(
        package='tf2_ros',
        executable='static_transform_publisher',
        name=name,
        arguments=[
            '--x', str(x), '--y', str(y), '--z', str(z),
            '--yaw', '0.0', '--pitch', '0.0', '--roll', '0.0',
            '--frame-id', parent, '--child-frame-id', child,
        ],
    )


def generate_launch_description():
    return LaunchDescription([
        _static('base_to_lidar', 0.15, 0.0, 0.12,
                'base_link', 'lidar_link'),
        _static('base_to_camera', 0.10, 0.0, 0.20,
                'base_link', 'camera_link'),
    ])
```

Добавьте `arm_base_link`, если он есть в модели. Имена frame-ов должны совпадать с будущим URDF.

### Шаг 3. Зарегистрировать launch

В `setup.py` убедитесь, что launch-файлы устанавливаются:

```python
(os.path.join('share', package_name, 'launch'), glob('launch/*.launch.py')),
```

### Шаг 4. Собрать и запустить

```bash
cd ~/my_robot/ros2_ws
colcon build --packages-select my_robot_core
source install/setup.bash
ros2 launch my_robot_core model_tf.launch.py
```

Во втором терминале:

```bash
cd ~/my_robot/ros2_ws
source install/setup.bash
ros2 run tf2_ros tf2_echo base_link lidar_link
ros2 run tf2_ros tf2_echo base_link camera_link
ros2 run tf2_tools view_frames
```

### Шаг 5. Проверить сумму transforms

Добавьте временный `world → base_link` через CLI:

```bash
ros2 run tf2_ros static_transform_publisher \
  --x 1.0 --y 2.0 --z 0.0 \
  --yaw 0.0 --pitch 0.0 --roll 0.0 \
  --frame-id world --child-frame-id base_link
```

В другом терминале:

```bash
ros2 run tf2_ros tf2_echo world lidar_link
```

Убедитесь, что координаты лидара равны сумме `world → base_link` и `base_link → lidar_link`.

### Шаг 6. Записать результат

В дневнике укажите:

- список frame-ов и parent/child;
- смещения и единицы;
- какие transform-ы статические, а какие должны быть динамическими;
- что показал `view_frames`;
- какая связь ещё не описана.

### Шаг 7. Сохранить в Git

```bash
cd ~/my_robot
git status --short
git add ros2_ws/src/my_robot_core diary.md
git commit -m "Add model frame tree"
```

Не добавляйте `build/`, `install/`, `log/`.

## Ожидаемый результат

- `tf2_echo base_link lidar_link` показывает заданное смещение.
- `view_frames` содержит `base_link`, `lidar_link`, `camera_link`.
- `world → lidar_link` вычисляется через цепочку.
- В дневнике объяснено, какие связи статические и почему.

## Вопросы для самопроверки

1. Почему transform-ы образуют цепочку, а не набор независимых пар?
2. Какие frame-ы должны быть динамическими при движении робота?
3. Что произойдёт, если `lidar_link` не связан с `base_link`?
4. Почему имена frame-ов нужно согласовать с будущим URDF?

## Критерии оценки

- создан launch-файл со статическими transform-ами;
- имена и смещения записаны в дневник;
- `tf2_echo` и `view_frames` подтверждают дерево;
- объяснено, какие связи будут динамическими;
- изменения сохранены в Git.

## Типичные ошибки

| Симптом | Причина | Исправление |
| --- | --- | --- |
| `tf2_echo` не находит frame | Опечатка или launch не запущен | Проверить имена и процессы |
| Дерево неполное | Не добавлен transform | Добавить broadcaster |
| Смещение не то | Перепутаны оси | Сверить аргументы |
| `view_frames` не создаёт PDF | Нет `tf2_tools` или прав | Проверить пакет и каталог |
| После правки нет эффекта | Не пересобран пакет | `colcon build`, `source` |

## Ссылки

- [`2_knowledge/tf2.md`](../2_knowledge/tf2.md)
- [`practice-v2_15_tf2_v1.md`](../2_practice/practice-v2_15_tf2_v1.md)
- [`2_code/tf2_demo/`](../2_code/tf2_demo/)
- [ROS 2 Jazzy: tf2 tutorials](https://docs.ros.org/en/jazzy/Tutorials/Intermediate/Tf2/Tf2-Main.html)
