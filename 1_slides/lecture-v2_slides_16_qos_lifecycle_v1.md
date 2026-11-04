---
marp: true
theme: course
class: legacy
paginate: true
size: 16:9
title: "Занятие 16: QoS и Lifecycle — lecture-v2"
description: "Доставка сообщений и управляемые состояния узла."
footer: 'ROS2 • Занятие 16 • lecture-v2 • лекция 40 мин из 120'
---


<!-- _class: lead -->
<!-- _paginate: false -->

# QoS и Lifecycle

## Доставка сообщений и управляемые состояния узла

<span class="tag">Лекция · 40 минут</span><span class="tag">Практика · 40 минут</span><span class="tag">TIAGo · 40 минут</span>

**Вопрос:** почему данные не приходят, хотя topic существует?

---

## Две разные проблемы надёжности

<div class="grid"><div class="card"><h3>Доставка</h3>Сообщение может потеряться или не дойти до подписчика.</div><div class="card"><h3>Состояние</h3>Узел запущен, но ещё не готов работать.</div></div>

<div class="row"><div class="box">Данные</div><div class="arrow">→</div><div class="box">QoS</div><div class="arrow">→</div><div class="box">Доставка</div></div>
<div class="row"><div class="box">Узел</div><div class="arrow">→</div><div class="box">Lifecycle</div><div class="arrow">→</div><div class="box">Готовность</div></div>

---

## QoS: правила доставки

| Политика | Значения | Смысл |
| --- | --- | --- |
| reliability | `best_effort`, `reliable` | подтверждение доставки |
| durability | `volatile`, `transient_local` | хранить ли старые сообщения |
| history | `keep_last`, `keep_all` | сколько хранить |
| depth | число | размер очереди |

`best_effort` допускает потери, `reliable` старается доставить.

---

## Reliability, durability, history

<div class="grid"><div class="card"><h3><code>/scan</code></h3>Потеря кадра допустима: <code>best_effort</code>.</div><div class="card"><h3><code>/cmd_vel</code></h3>Потеря команды опасна: <code>reliable</code>.</div></div>

`transient_local` полезен для карт и конфигураций: новый подписчик получает последнее сообщение.

<div class="warn">QoS не гарантирует правильность значения, только правила доставки.</div>

---

## QoS в коде

```python
from rclpy.qos import (
    QoSProfile, ReliabilityPolicy, HistoryPolicy)

qos = QoSProfile(
    depth=10,
    reliability=ReliabilityPolicy.BEST_EFFORT,
    history=HistoryPolicy.KEEP_LAST,
)
publisher = self.create_publisher(
    String, '/qos_chatter', qos)
```

Профиль передаётся при создании publisher или subscriber.

---

## Несовместимость QoS

<div class="row"><div class="box">Publisher<br><code>best_effort</code></div><div class="arrow">✕</div><div class="box">Subscriber<br><code>reliable</code></div></div>

Соединения может не быть, хотя имена и типы совпадают.

```bash
ros2 topic info /qos_chatter --verbose
ros2 topic echo /qos_chatter --qos-reliability best_effort --once
```

---

## Lifecycle: состояния узла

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

Переходы выполняются в допустимом порядке. Узел может отклонить переход.

---

## Lifecycle в коде

```python
from rclpy.lifecycle import LifecycleNode, TransitionCallbackReturn

class SensorNode(LifecycleNode):
    def on_configure(self, state):
        self.publisher = self.create_lifecycle_publisher(
            String, '/sensor_state', 10)
        return TransitionCallbackReturn.SUCCESS

    def on_activate(self, state):
        return super().on_activate(state)
```

Lifecycle publisher не публикует до активации.

---

## CLI: topic info и lifecycle

```bash
ros2 topic info /scan --verbose
ros2 topic echo /scan --qos-reliability best_effort --once
ros2 lifecycle list /lifecycle_node
ros2 lifecycle get /lifecycle_node
ros2 lifecycle set /lifecycle_node configure
ros2 lifecycle set /lifecycle_node activate
```

Сначала наблюдайте, затем выполняйте переход.

---

## Ошибки доставки и состояний

| Симптом | Причина |
| --- | --- |
| Subscriber молчит | Несовместимый QoS |
| Команда теряется | `best_effort` для важного потока |
| Узел не публикует | Не выполнен `activate` |
| Переход отклонён | Неверный порядок |
| Данные устарели | Не настроен `transient_local` |

---

## Уровень 3: QoS и lifecycle TIAGo

<div class="row"><div class="box"><code>/scan</code><br><span class="muted">best effort</span></div><div class="arrow">→</div><div class="box"><code>/cmd_vel</code><br><span class="muted">reliable</span></div><div class="arrow">→</div><div class="box">lifecycle драйверов</div></div>

В TIAGo QoS и состояния описаны в `qos_profiles.md` и `lifecycle_nodes.md`.

Тесты — только в изолированной симуляции.

---

## Практика: увидеть несовместимость

<div class="row"><div class="box">talker<br><code>best_effort</code></div><div class="arrow">→</div><div class="box">reliable echo<br><span class="muted">молчит</span></div><div class="arrow">→</div><div class="box">best-effort echo<br><span class="muted">получает</span></div></div>

Практика: [`practice-v2_16_qos_lifecycle_v1.md`](../2_practice/practice-v2_16_qos_lifecycle_v1.md)

---

## Практика: пройти состояния

```bash
ros2 lifecycle set /lifecycle_node configure
ros2 lifecycle set /lifecycle_node activate
ros2 topic echo /lifecycle_chatter --once
ros2 lifecycle set /lifecycle_node deactivate
ros2 lifecycle set /lifecycle_node cleanup
```

Публикация появляется только в `active` и прекращается после `deactivate`.

---

## Источники

- [ROS 2 Jazzy: About QoS](https://docs.ros.org/en/jazzy/Concepts/Intermediate/About-Quality-of-Service-Settings.html)
- [ROS 2 Jazzy: Managed nodes](https://docs.ros.org/en/jazzy/Tutorials/Intermediate/Managing-Nodes/Managed-Nodes.html)
- [Статья курса: qos.md](../2_knowledge/qos.md)
- [Статья курса: lifecycle.md](../2_knowledge/lifecycle.md)
- [Домашняя работа](../2_homework/homework-v2_16_qos_lifecycle_v1.md)
