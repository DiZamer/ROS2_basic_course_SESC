# Практика-v2 14: параметры и launch

## Цель

Создать Python-узел с параметрами `publish_rate` и `message_prefix`, передать значения через YAML и launch-аргумент, изменить параметр на лету и проверить результат через ROS 2 CLI.

## Предварительные требования

- Открыт общий Dev Container уровня 2 с ROS 2 Jazzy.
- Workspace `~/ros2_ws` существует; `colcon` и `rclpy` доступны.
- Имя `param_demo_pkg` не занято в `~/ros2_ws/src`.

## Что получится

- пакет `param_demo_pkg` с talker-узлом;
- YAML-файл с параметрами;
- launch-файл с аргументом `message_prefix`;
- подтверждённое изменение частоты и префикса через CLI.

## Шаг 1. Создать пакет (5 минут)

```bash
cd ~/ros2_ws/src
ros2 pkg create --build-type ament_python --license Apache-2.0 \
  param_demo_pkg --dependencies rclpy std_msgs
cd ~/ros2_ws/src/param_demo_pkg
mkdir -p config launch
```

## Шаг 2. Добавить узел (10 минут)

Создайте `param_demo_pkg/param_demo_pkg/timed_talker.py`:

```python
import rclpy
from rclpy.node import Node
from std_msgs.msg import String


class TimedTalker(Node):
    def __init__(self):
        super().__init__('timed_talker')
        self.declare_parameter('publish_rate', 1.0)
        self.declare_parameter('message_prefix', 'Msg')
        self.publisher = self.create_publisher(String, '/chatter', 10)
        self.count = 0
        self.last_time = None
        self.create_timer(0.05, self._tick)

    def _tick(self):
        rate = self.get_parameter('publish_rate').value
        if rate <= 0:
            return
        now = self.get_clock().now()
        if self.last_time is None:
            self.last_time = now
        elapsed = (now - self.last_time).nanoseconds / 1e9
        if elapsed < 1.0 / rate:
            return
        prefix = self.get_parameter('message_prefix').value
        msg = String()
        msg.data = f'{prefix} #{self.count}'
        self.publisher.publish(msg)
        self.get_logger().info(msg.data)
        self.count += 1
        self.last_time = now


def main(args=None):
    rclpy.init(args=args)
    node = TimedTalker()
    try:
        rclpy.spin(node)
    finally:
        node.destroy_node()
        rclpy.shutdown()
```

Параметры объявлены до первого чтения. Тип задаётся значением по умолчанию.

## Шаг 3. Добавить YAML и launch (10 минут)

`config/params.yaml`:

```yaml
timed_talker:
  ros__parameters:
    publish_rate: 2.0
    message_prefix: "Yaml"
```

`launch/demo.launch.py`:

```python
from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument
from launch.substitutions import LaunchConfiguration, PathJoinSubstitution
from launch_ros.actions import Node
from launch_ros.parameter_descriptions import ParameterValue
from launch_ros.substitutions import FindPackageShare


def generate_launch_description():
    config = PathJoinSubstitution([
        FindPackageShare('param_demo_pkg'), 'config', 'params.yaml'
    ])
    prefix = DeclareLaunchArgument(
        'message_prefix', default_value='Launch'
    )
    node = Node(
        package='param_demo_pkg',
        executable='timed_talker',
        name='timed_talker',
        parameters=[config, {
            'message_prefix': ParameterValue(
                LaunchConfiguration('message_prefix'), value_type=str
            ),
        }],
        output='screen',
    )
    return LaunchDescription([prefix, node])
```

`ParameterValue(..., value_type=str)` сохраняет тип строки.

## Шаг 4. Зарегистрировать файлы и executable (8 минут)

В `setup.py` добавьте `config` и `launch` в `data_files`:

```python
(os.path.join('share', package_name, 'config'), glob('config/*.yaml')),
(os.path.join('share', package_name, 'launch'), glob('launch/*.launch.py')),
```

И добавьте entry point:

```python
'timed_talker = param_demo_pkg.timed_talker:main',
```

Без `data_files` launch не найдёт YAML и файл запуска.

## Шаг 5. Собрать и запустить (5 минут)

```bash
cd ~/ros2_ws
colcon build --packages-select param_demo_pkg
source install/setup.bash
ros2 launch param_demo_pkg demo.launch.py --show-args
ros2 launch param_demo_pkg demo.launch.py message_prefix:=Hello
```

Во втором терминале:

```bash
cd ~/ros2_ws
source install/setup.bash
ros2 param list
ros2 param get /timed_talker publish_rate
ros2 param get /timed_talker message_prefix
ros2 topic echo /chatter
```

Ожидаемо: сообщения содержат `Hello`, частота соответствует значению из YAML.

## Шаг 6. Изменить параметр на лету (2 минуты)

В третьем терминале:

```bash
cd ~/ros2_ws
source install/setup.bash
ros2 param set /timed_talker publish_rate 1.0
ros2 param get /timed_talker publish_rate
```

В терминале с `echo` частота должна уменьшиться. Код читает `publish_rate` на каждом тике, поэтому изменение применяется без перезапуска.

## Проверка результата

- `--show-args` показывает аргумент `message_prefix`.
- `param get` возвращает значения из YAML и launch.
- `param set` меняет частоту, и это видно по `topic echo`.
- После `Ctrl+C` процессы завершаются, `ros2 node list` не показывает talker.

## Вопросы студентам

1. Чем parameter отличается от аргумента launch?
2. Почему имя узла в YAML должно совпадать с `name` в launch?
3. Что произойдёт, если передать строку в параметр типа double?
4. Почему `param set` не всегда меняет поведение узла?

## Типичные ошибки

| Симптом | Причина | Исправление |
| --- | --- | --- |
| `Package 'param_demo_pkg' not found` | Overlay не подключён | `source install/setup.bash` |
| Launch не находит YAML | Нет `data_files` | Добавить `config` и пересобрать |
| Параметр не виден | Не объявлен | Добавить `declare_parameter` |
| Ошибка типа | Строка вместо double | Проверить YAML и `ParameterValue` |
| Аргумент не применяется | Не объявлен `DeclareLaunchArgument` | Добавить аргумент |

## Дополнительное задание

Добавьте параметр `enabled` типа `bool`. Если он равен `false`, узел не публикует сообщения. Проверьте изменение через `ros2 param set /timed_talker enabled false`. Не используйте этот параметр для управления физическим роботом.

## Ссылки

- [`2_knowledge/parameters.md`](../2_knowledge/parameters.md)
- [`2_knowledge/launch.md`](../2_knowledge/launch.md)
- [`2_code/params_launch_demo/`](../2_code/params_launch_demo/)
- [ROS 2 Jazzy: Understanding parameters](https://docs.ros.org/en/jazzy/Tutorials/Beginner-CLI-Tools/Understanding-ROS2-Parameters/Understanding-ROS2-Parameters.html)
- [ROS 2 Jazzy: Creating a launch file](https://docs.ros.org/en/jazzy/Tutorials/Intermediate/Launch/Creating-Launch-Files.html)
