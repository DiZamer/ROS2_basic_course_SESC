# Домашняя работа-v2 16: QoS и lifecycle модели

## Цель

Выбрать QoS для потоков собственной модели, настроить его в коде и добавить lifecycle-состояние виртуальному сенсорному компоненту.

## Связь с темой занятия

На занятии 16 студент увидел несовместимость `best_effort` и `reliable`, а также прошёл lifecycle-переходы. Дома он применяет эти механизмы к своей модели: статус робота и виртуальный сенсор.

## Предварительные требования

- Выполнены домашние задания 7–15: есть `~/my_robot/ros2_ws`, `my_robot_core` и tf-дерево.
- Открыт Dev Container Jazzy; доступны `rclpy`, `std_msgs`, `ros2 lifecycle`.
- ROS 2 не устанавливается на хост.

## Шаг к виртуальной модели робота

У модели появляются политики доставки и управляемое состояние компонента. Это подготовка к симуляции: драйверы и контроллеры тоже используют QoS и lifecycle.

## Шаги

### Шаг 1. Выбрать QoS для двух потоков

Запишите в `~/my_robot/diary.md`:

| Поток | Данные | Reliability | Почему |
| --- | --- | --- | --- |
| `/robot_status` | статус | reliable | статус нельзя терять |
| `/sensor_preview` | быстрый обзор | best_effort | потеря кадра допустима |

Не копируйте таблицу без объяснения. Для каждого потока укажите потребителя и последствия потери сообщения.

### Шаг 2. Настроить QoS в publisher

В `my_robot_core/my_robot_core/robot_status_publisher.py` добавьте:

```python
from rclpy.qos import QoSProfile, ReliabilityPolicy, HistoryPolicy

qos = QoSProfile(
    depth=10,
    reliability=ReliabilityPolicy.RELIABLE,
    history=HistoryPolicy.KEEP_LAST,
)
self.publisher = self.create_publisher(String, '/robot_status', qos)
```

Для второго потока создайте отдельный publisher с `BEST_EFFORT` или объясните, почему он пока не нужен.

### Шаг 3. Добавить lifecycle-узел

Создайте `my_robot_core/my_robot_core/sensor_lifecycle_node.py`:

```python
import rclpy
from rclpy.lifecycle import LifecycleNode, TransitionCallbackReturn
from std_msgs.msg import String


class SensorLifecycleNode(LifecycleNode):
    def __init__(self):
        super().__init__('sensor_lifecycle_node')
        self.publisher = None
        self.timer = None

    def on_configure(self, state):
        self.publisher = self.create_lifecycle_publisher(
            String, '/sensor_state', 10)
        self.timer = self.create_timer(1.0, self._publish)
        return TransitionCallbackReturn.SUCCESS

    def on_activate(self, state):
        return super().on_activate(state)

    def on_deactivate(self, state):
        return super().on_deactivate(state)

    def on_cleanup(self, state):
        if self.timer is not None:
            self.destroy_timer(self.timer)
            self.timer = None
        if self.publisher is not None:
            self.destroy_publisher(self.publisher)
            self.publisher = None
        return TransitionCallbackReturn.SUCCESS

    def _publish(self):
        msg = String()
        msg.data = 'virtual sensor active'
        self.publisher.publish(msg)


def main(args=None):
    rclpy.init(args=args)
    node = SensorLifecycleNode()
    try:
        rclpy.spin(node)
    finally:
        node.destroy_node()
        rclpy.shutdown()
```

Добавьте entry point `sensor_lifecycle_node` в `setup.py`.

### Шаг 4. Собрать и проверить QoS

```bash
cd ~/my_robot/ros2_ws
colcon build --packages-select my_robot_core
source install/setup.bash
ros2 run my_robot_core robot_status_publisher
```

Во втором терминале:

```bash
ros2 topic info /robot_status --verbose
ros2 topic echo /robot_status --qos-reliability reliable --once
```

Убедитесь, что политика соответствует выбранной.

### Шаг 5. Проверить lifecycle

```bash
ros2 run my_robot_core sensor_lifecycle_node
```

Во втором терминале:

```bash
ros2 lifecycle get /sensor_lifecycle_node
ros2 lifecycle set /sensor_lifecycle_node configure
ros2 lifecycle set /sensor_lifecycle_node activate
ros2 topic echo /sensor_state --once
ros2 lifecycle set /sensor_lifecycle_node deactivate
ros2 lifecycle set /sensor_lifecycle_node cleanup
```

Ожидаемо: сообщения появляются только после `activate` и прекращаются после `deactivate`.

### Шаг 6. Записать результат

В дневнике укажите:

- выбранные QoS и обоснование;
- состояния lifecycle и переходы;
- что произошло при несовместимом QoS;
- какие потоки ещё не имеют QoS-политики.

### Шаг 7. Сохранить в Git

```bash
cd ~/my_robot
git status --short
git add ros2_ws/src/my_robot_core diary.md
git commit -m "Add QoS profiles and sensor lifecycle"
```

## Ожидаемый результат

- `topic info` показывает выбранную reliability;
- reliable echo получает статус;
- lifecycle node проходит `configure → activate → deactivate → cleanup`;
- сообщения появляются только в active-состоянии;
- в дневнике есть обоснование политик.

## Вопросы для самопроверки

1. Почему для статуса выбран reliable, а для preview — best_effort?
2. Что произойдёт при несовместимом QoS?
3. Чем `deactivate` отличается от `cleanup`?
4. Почему lifecycle publisher не работает до `activate`?

## Критерии оценки

- QoS настроен в коде и виден через CLI;
- lifecycle-узел собирается и проходит переходы;
- сообщения появляются только в active;
- в дневнике объяснён выбор политик;
- изменения сохранены в Git.

## Типичные ошибки

| Симптом | Причина | Исправление |
| --- | --- | --- |
| QoS не виден | Publisher не создан с профилем | Проверить `create_publisher` |
| Echo молчит | Несовместимая пара | Использовать тот же reliability |
| Lifecycle не найден | Узел не запущен | Проверить процесс |
| Нет сообщений после activate | Нет publisher | Проверить `on_configure` |
| Переход отклонён | Неверный порядок | `configure`, затем `activate` |

## Ссылки

- [`2_knowledge/qos.md`](../2_knowledge/qos.md)
- [`2_knowledge/lifecycle.md`](../2_knowledge/lifecycle.md)
- [`practice-v2_16_qos_lifecycle_v1.md`](../2_practice/practice-v2_16_qos_lifecycle_v1.md)
- [`2_code/qos_lifecycle_demo/`](../2_code/qos_lifecycle_demo/)
- [ROS 2 Jazzy: About QoS](https://docs.ros.org/en/jazzy/Concepts/Intermediate/About-Quality-of-Service-Settings.html)
- [ROS 2 Jazzy: Managed nodes](https://docs.ros.org/en/jazzy/Tutorials/Intermediate/Managing-Nodes/Managed-Nodes.html)
