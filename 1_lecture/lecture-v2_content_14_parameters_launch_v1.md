# Содержание занятия 14 · lecture-v2

## Паспорт и результат

Занятие 14 показывает, как менять поведение узлов без перекомпиляции и запускать несколько компонентов одной командой. Студент объявляет параметры в Python-узле, передаёт их через YAML, меняет через CLI и запускает систему через Python launch-файл.

К концу занятия студент:

- объясняет, чем parameter отличается от аргумента launch;
- объявляет параметр через `declare_parameter()` и читает через `get_parameter()`;
- передаёт значения из YAML при запуске;
- меняет параметр работающего узла через `ros2 param set`;
- создаёт launch-файл с `Node`, `LaunchDescription` и `DeclareLaunchArgument`;
- проверяет аргументы через `ros2 launch ... --show-args`.

Формат: уровень 1 — 40 минут; уровень 2 — 40 минут; уровень 3 — 40 минут; затем домашняя работа.

## Зачем нужны параметры

Параметр — именованная настройка узла. Он позволяет изменить поведение без правки кода и пересборки. Например, частота публикации, префикс сообщения или режим работы сенсора могут быть параметрами. Значение объявляется в узле, получает тип и описание.

**Аналогия:** параметры — настройки телефона. Яркость и громкость меняются в меню, а не перепрошивкой устройства. Но аналогия ограничена: параметр не меняет структуру программы, он меняет выбранное значение.

Параметр должен быть объявлен до чтения. Если узел не объявил параметр, он не появится в `ros2 param list`, а попытка установить его из CLI может завершиться ошибкой. После объявления узел читает значение через `get_parameter()`.

## Параметры в коде

```python
self.declare_parameter('publish_rate', 1.0)
self.declare_parameter('message_prefix', 'Msg')

rate = self.get_parameter('publish_rate').value
prefix = self.get_parameter('message_prefix').value
```

Тип значения определяется значением по умолчанию: `1.0` — double, `'Msg'` — string. Если затем передать значение другого типа, может возникнуть ошибка несовпадения. Поэтому YAML и launch должны сохранять тип.

## YAML-конфигурация

```yaml
timed_talker:
  ros__parameters:
    publish_rate: 2.0
    message_prefix: "Tick"
```

Имя узла в YAML должно совпадать с именем запущенного node. Секция `ros__parameters` обязательна. Если имя не совпадает, параметры не применятся, и узел использует значения по умолчанию.

YAML удобен тем, что конфигурация хранится рядом с пакетом и попадает в Git. Изменение файла не требует пересборки Python-кода, но требует перезапуска узла, если параметр читается только при старте.

## CLI и динамические параметры

```bash
ros2 param list
ros2 param get /timed_talker publish_rate
ros2 param set /timed_talker publish_rate 5.0
ros2 param dump /timed_talker
```

`param set` меняет значение работающего узла, если параметр поддерживает динамическое обновление. Не все параметры обязаны реагировать на изменение: код должен читать новое значение в подходящий момент. `param dump` сохраняет текущие значения и помогает зафиксировать конфигурацию.

Не используйте `param set` на реальном роботе без понимания последствий. Для учебного talker изменение частоты безопасно, для команд движения — нет.

## Launch-файл

Launch — сценарий запуска нескольких узлов, аргументов и параметров. В Python launch-файле создаётся `LaunchDescription`, добавляются `Node` и `DeclareLaunchArgument`. Аргумент launch доступен через `LaunchConfiguration` и может переопределять значение из YAML.

```python
from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument
from launch.substitutions import LaunchConfiguration, PathJoinSubstitution
from launch_ros.actions import Node
from launch_ros.parameter_descriptions import ParameterValue
from launch_ros.substitutions import FindPackageShare


def generate_launch_description():
    config = PathJoinSubstitution([
        FindPackageShare('params_launch_demo'),
        'config', 'params.yaml'
    ])
    prefix = DeclareLaunchArgument(
        'message_prefix', default_value='Launch'
    )
    node = Node(
        package='params_launch_demo',
        executable='timed_talker',
        name='timed_talker',
        parameters=[config, {
            'message_prefix': ParameterValue(
                LaunchConfiguration('message_prefix'), value_type=str
            ),
        }]
    )
    return LaunchDescription([prefix, node])
```

`ParameterValue(..., value_type=str)` сохраняет тип. Без этого launch может передать строку туда, где ожидается число.

## Запуск и проверка

```bash
ros2 launch params_launch_demo demo.launch.py --show-args
ros2 launch params_launch_demo demo.launch.py message_prefix:=Hello
ros2 param list
ros2 topic echo /chatter
```

`--show-args` показывает доступные аргументы без запуска. `message_prefix:=Hello` переопределяет значение. В другом терминале `topic echo` подтверждает, что сообщения содержат новый префикс.

## Уровень 3: TIAGo

В TIAGo параметры хранятся в YAML-конфигурациях контроллеров и Nav2. Launch-файлы `tiago_bringup` поднимают несколько подсистем и принимают аргументы. На кейсе студент находит параметр через `ros2 param list`, читает значение и объясняет, где оно задано.

Не изменяйте параметры работающей навигации без разрешения. Смелый тест с `param set` выполняется только в изолированной симуляции и только для безопасного параметра. Возврат к исходному значению фиксируется в отчёте.

## Типичные ошибки

| Симптом | Причина | Исправление |
| --- | --- | --- |
| Параметр не виден | Не объявлен в узле | Добавить `declare_parameter` |
| YAML не применился | Имя узла не совпадает | Сверить `name` в launch и ключ YAML |
| Ошибка типа | Строка передана в double | Использовать `ParameterValue` или число |
| Launch не находит файл | Файл не установлен в `setup.py` | Добавить `data_files` и пересобрать |
| Аргумент не работает | Не объявлен `DeclareLaunchArgument` | Добавить аргумент и `LaunchConfiguration` |

## Связи с материалами

- Теория: [`2_knowledge/parameters.md`](../2_knowledge/parameters.md), [`2_knowledge/launch.md`](../2_knowledge/launch.md).
- Практика: [`2_practice/practice-v2_14_parameters_launch_v1.md`](../2_practice/practice-v2_14_parameters_launch_v1.md).
- Демонстрация: [`1_demo/demo_14_parameters_launch.md`](../1_demo/demo_14_parameters_launch.md).
- Домашняя работа: [`2_homework/homework-v2_14_parameters_launch_v1.md`](../2_homework/homework-v2_14_parameters_launch_v1.md).
- Пример кода: [`2_code/params_launch_demo/`](../2_code/params_launch_demo/).
- Источники: [Understanding parameters](https://docs.ros.org/en/jazzy/Tutorials/Beginner-CLI-Tools/Understanding-ROS2-Parameters/Understanding-ROS2-Parameters.html), [Creating a launch file](https://docs.ros.org/en/jazzy/Tutorials/Intermediate/Launch/Creating-Launch-Files.html).
