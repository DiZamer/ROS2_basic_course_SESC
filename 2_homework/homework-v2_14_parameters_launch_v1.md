# Домашняя работа-v2 14: параметры и launch модели

## Цель

Добавить в `my_robot_core` параметры `robot_name` и `report_period`, вынести значения в YAML и запускать узел через launch-файл. Проверить параметры через CLI и изменить безопасный параметр на лету.

## Связь с темой занятия

На занятии 14 студент создал talker с параметрами и launch-аргументом. Дома он переносит этот механизм в собственный узел `robot_state_node` и готовит запуск модели одной командой.

## Предварительные требования

- Выполнены домашние задания 7–13: существует `~/my_robot/ros2_ws` и пакет `my_robot_core`.
- Открыт Dev Container Jazzy; `ros2`, `colcon` доступны.
- ROS 2 не устанавливается на хост.

## Шаг к виртуальной модели робота

У модели появляется конфигурация запуска: имя робота и период отчёта задаются снаружи кода. На следующем занятии эти же приёмы помогут запускать описание робота и tf2-узлы.

## Шаги

### Шаг 1. Добавить параметры в узел

Откройте `my_robot_core/my_robot_core/robot_state_node.py` и объявите параметры до создания таймера:

```python
self.declare_parameter('robot_name', 'my_robot')
self.declare_parameter('report_period', 2.0)
```

В `_report` используйте значения:

```python
name = self.get_parameter('robot_name').value
period = self.get_parameter('report_period').value
self.get_logger().info(
    f'{name}: heartbeat #{self._ticks}, period={period:.1f}s'
)
```

Если таймер создан с фиксированным периодом, изменение `report_period` не перестроит его автоматически. Для домашнего задания достаточно показать значение в логе и объяснить ограничение.

### Шаг 2. Создать YAML

Создайте `my_robot_core/config/robot.yaml`:

```yaml
robot_state_node:
  ros__parameters:
    robot_name: "home_rover"
    report_period: 3.0
```

Ключ верхнего уровня должен совпадать с именем узла в launch.

### Шаг 3. Создать launch-файл

Создайте `my_robot_core/launch/robot.launch.py`:

```python
from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument
from launch.substitutions import LaunchConfiguration, PathJoinSubstitution
from launch_ros.actions import Node
from launch_ros.parameter_descriptions import ParameterValue
from launch_ros.substitutions import FindPackageShare


def generate_launch_description():
    config = PathJoinSubstitution([
        FindPackageShare('my_robot_core'), 'config', 'robot.yaml'
    ])
    name_arg = DeclareLaunchArgument(
        'robot_name', default_value='home_rover'
    )
    node = Node(
        package='my_robot_core',
        executable='robot_state_node',
        name='robot_state_node',
        parameters=[config, {
            'robot_name': ParameterValue(
                LaunchConfiguration('robot_name'), value_type=str
            ),
        }],
        output='screen',
    )
    return LaunchDescription([name_arg, node])
```

### Шаг 4. Зарегистрировать файлы

В `setup.py` добавьте:

```python
(os.path.join('share', package_name, 'config'), glob('config/*.yaml')),
(os.path.join('share', package_name, 'launch'), glob('launch/*.launch.py')),
```

Проверьте, что entry point `robot_state_node` уже существует.

### Шаг 5. Собрать и проверить

```bash
cd ~/my_robot/ros2_ws
colcon build --packages-select my_robot_core
source install/setup.bash
ros2 launch my_robot_core robot.launch.py --show-args
ros2 launch my_robot_core robot.launch.py robot_name:=lab_rover
```

Во втором терминале:

```bash
cd ~/my_robot/ros2_ws
source install/setup.bash
ros2 param list
ros2 param get /robot_state_node robot_name
ros2 param get /robot_state_node report_period
ros2 param set /robot_state_node report_period 1.0
```

### Шаг 6. Записать результат

В `~/my_robot/diary.md` укажите:

- какие параметры объявлены и зачем;
- какие значения приходят из YAML;
- какой аргумент launch переопределяет;
- что изменилось после `param set`, а что требует перезапуска;
- где находится launch-файл.

### Шаг 7. Сохранить в Git

```bash
cd ~/my_robot
git status --short
git add ros2_ws/src/my_robot_core diary.md
git commit -m "Add robot parameters and launch file"
```

Не добавляйте `build/`, `install/`, `log/`.

## Ожидаемый результат

- `ros2 param list` показывает `robot_name` и `report_period`.
- `ros2 launch ... robot_name:=lab_rover` меняет имя в логе.
- `param set report_period 1.0` меняет отображаемое значение, но не обязательно период таймера.
- launch-файл находится через `ros2 launch my_robot_core robot.launch.py`.

## Вопросы для самопроверки

1. Почему параметр должен быть объявлен до чтения?
2. Где launch берёт YAML и как находит пакет?
3. Почему изменение `report_period` может не перестроить таймер?
4. Что произойдёт, если имя узла в YAML не совпадёт с `name`?

## Критерии оценки

- параметры объявлены и видны через CLI;
- YAML и launch-файл зарегистрированы в `setup.py`;
- запуск с аргументом меняет значение;
- в дневнике объяснено различие параметра и аргумента launch;
- изменения сохранены в Git без сгенерированных каталогов.

## Типичные ошибки

| Симптом | Причина | Исправление |
| --- | --- | --- |
| YAML не применяется | Имя узла не совпадает | Сверить ключ и `name` в launch |
| Launch не находит файл | Нет `data_files` | Добавить `config` и `launch` |
| Ошибка типа | Строка вместо double | Использовать `ParameterValue` |
| Параметр не виден | Не объявлен | Добавить `declare_parameter` |
| Таймер не изменился | Период задан при создании | Объяснить ограничение или пересоздать таймер |

## Ссылки

- [`2_knowledge/parameters.md`](../2_knowledge/parameters.md)
- [`2_knowledge/launch.md`](../2_knowledge/launch.md)
- [`practice-v2_14_parameters_launch_v1.md`](../2_practice/practice-v2_14_parameters_launch_v1.md)
- [ROS 2 Jazzy: Understanding parameters](https://docs.ros.org/en/jazzy/Tutorials/Beginner-CLI-Tools/Understanding-ROS2-Parameters/Understanding-ROS2-Parameters.html)
- [ROS 2 Jazzy: Creating a launch file](https://docs.ros.org/en/jazzy/Tutorials/Intermediate/Launch/Creating-Launch-Files.html)
