# Содержание занятия 16 · lecture-v2

## Паспорт и результат

Занятие 16 объясняет два механизма надёжности: QoS управляет доставкой сообщений, lifecycle — состояниями узла. Студент настраивает QoS для publisher и subscriber, видит несовместимость и управляет lifecycle-узлом через CLI.

К концу занятия студент:

- объясняет reliability, durability и history;
- различает best effort и reliable;
- настраивает QoS в `rclpy` и CLI;
- объясняет, почему `/scan` и `/cmd_vel` требуют разных политик;
- называет состояния lifecycle: unconfigured, inactive, active, finalized;
- выполняет переходы configure, activate, deactivate, cleanup.

Формат: уровень 1 — 40 минут; уровень 2 — 40 минут; уровень 3 — 40 минут; затем домашняя работа.

## Зачем нужны QoS и lifecycle

QoS отвечает на вопрос, как доставлять сообщения. Для видеопотока потеря одного кадра допустима, для команды скорости — нет. Lifecycle отвечает на вопрос, в каком состоянии находится узел: настроен ли он, активен ли, можно ли безопасно остановить.

**Аналогия QoS:** служба доставки. Можно отправить письмо без подтверждения или с уведомлением о вручении. **Аналогия lifecycle:** запуск автомобиля. Сначала ключ, затем стартер, прогрев и движение; переходы выполняются в определённом порядке.

Оба механизма не заменяют проверку данных. QoS гарантирует доставку согласно политике, но не корректность значения. Lifecycle гарантирует порядок состояний, но не безопасность конкретного действия.

## QoS: главные настройки

| Политика | Значения | Смысл |
| --- | --- | --- |
| reliability | `best_effort`, `reliable` | подтверждение доставки |
| durability | `volatile`, `transient_local` | хранить ли старые сообщения |
| history | `keep_last`, `keep_all` | сколько сообщений хранить |
| depth | число | размер очереди |

`best_effort` не гарантирует доставку каждого сообщения. `reliable` пытается доставить, но увеличивает нагрузку. `transient_local` полезен для карт и конфигураций, которые нужны новому подписчику.

Совместимость зависит от пары publisher/subscriber. Если publisher `best_effort`, а subscriber `reliable`, соединения может не быть. Это не ошибка кода, а несовместимость политик.

## QoS в коде

```python
from rclpy.qos import QoSProfile, ReliabilityPolicy, HistoryPolicy

qos = QoSProfile(
    depth=10,
    reliability=ReliabilityPolicy.BEST_EFFORT,
    history=HistoryPolicy.KEEP_LAST,
)
publisher = self.create_publisher(String, '/qos_chatter', qos)
```

Политика задаётся при создании publisher или subscriber. В CLI можно проверить фактические настройки через `ros2 topic info --verbose`.

## Lifecycle: состояния

```text
unconfigured
    │ configure
    ▼
inactive
    │ activate
    ▼
active
    │ deactivate
    ▼
inactive
    │ cleanup
    ▼
unconfigured
```

`configure` подготавливает ресурсы, `activate` разрешает работу, `deactivate` приостанавливает, `cleanup` освобождает. Переходы выполняются через сервисы lifecycle. Узел может отклонить переход, если ресурсы недоступны.

## Lifecycle в коде

```python
from rclpy.lifecycle import LifecycleNode, TransitionCallbackReturn

class DemoLifecycleNode(LifecycleNode):
    def on_configure(self, state):
        self.publisher = self.create_lifecycle_publisher(
            String, '/lifecycle_chatter', 10)
        return TransitionCallbackReturn.SUCCESS

    def on_activate(self, state):
        return super().on_activate(state)
```

Lifecycle publisher не публикует, пока узел не активен. Это удобно для драйверов и контроллеров: можно подготовить узел, но не включать его до проверки.

## CLI

```bash
ros2 topic info /scan --verbose
ros2 topic echo /scan --qos-reliability best_effort --once
ros2 lifecycle list /lifecycle_node
ros2 lifecycle get /lifecycle_node
ros2 lifecycle set /lifecycle_node configure
ros2 lifecycle set /lifecycle_node activate
```

`topic info --verbose` показывает QoS endpoints. `lifecycle list` показывает доступные переходы, `set` выполняет переход. Не выполняйте переходы на реальном роботе без разрешения.

## Уровень 3: TIAGo

В TIAGo QoS задаётся для `/scan`, `/camera`, `/odom` и команд. Lifecycle используется драйверами и контроллерами. Студент находит QoS лидара, сравнивает с CLI-подписчиком и объясняет, почему политики должны быть совместимы.

Смелые тесты: несовместимый QoS для `/scan` и деактивация контроллера — только в изолированной симуляции. После теста возвращайте исходные настройки. Не трогайте реального робота.

## Типичные ошибки

| Симптом | Причина | Исправление |
| --- | --- | --- |
| Subscriber не получает данные | Несовместимый QoS | Сравнить `topic info --verbose` |
| Команда теряется | `best_effort` для важного потока | Использовать `reliable` |
| Lifecycle-узел не публикует | Не выполнен `activate` | Проверить состояние |
| Переход отклонён | Неверный порядок | `configure`, затем `activate` |
| Данные устарели | `transient_local` не настроен | Проверить durability |

## Связи с материалами

- Теория: [`2_knowledge/qos.md`](../2_knowledge/qos.md), [`2_knowledge/lifecycle.md`](../2_knowledge/lifecycle.md).
- Практика: [`2_practice/practice-v2_16_qos_lifecycle_v1.md`](../2_practice/practice-v2_16_qos_lifecycle_v1.md).
- Демонстрация: [`1_demo/demo_16_qos_lifecycle.md`](../1_demo/demo_16_qos_lifecycle.md).
- Домашняя работа: [`2_homework/homework-v2_16_qos_lifecycle_v1.md`](../2_homework/homework-v2_16_qos_lifecycle_v1.md).
- Пример кода: [`2_code/qos_lifecycle_demo/`](../2_code/qos_lifecycle_demo/).
- Документация TIAGo: [`3_Robot/TIAgo_humble/docs/qos_profiles.md`](../3_Robot/TIAgo_humble/docs/qos_profiles.md), [`3_Robot/TIAgo_humble/docs/lifecycle_nodes.md`](../3_Robot/TIAgo_humble/docs/lifecycle_nodes.md).
- Источники: [About QoS](https://docs.ros.org/en/jazzy/Concepts/Intermediate/About-Quality-of-Service-Settings.html), [Managed nodes](https://docs.ros.org/en/jazzy/Tutorials/Intermediate/Managing-Nodes/Managed-Nodes.html).
