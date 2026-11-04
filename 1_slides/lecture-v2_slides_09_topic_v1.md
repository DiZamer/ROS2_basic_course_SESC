---
marp: true
theme: course
class: legacy
paginate: true
size: 16:9
title: "Занятие 9: Topic, publisher и subscriber — lecture-v2"
description: "Поток сообщений, типы и диагностика ROS 2 topic."
footer: 'ROS2 • Занятие 9 • lecture-v2 • лекция 40 мин из 120'
---


<!-- _class: lead -->
<!-- _paginate: false -->

# Topic: поток сообщений

## Publisher отправляет. Subscriber получает.

<span class="tag">Лекция · 40 минут</span><span class="tag">Практика · 40 минут</span><span class="tag">TIAGo · 40 минут</span>

---

## Один канал — несколько участников

<div class="row"><div class="box">camera_node<br>publisher</div><div class="arrow">→</div><div class="box"><code>/camera/image_raw</code><br><span class="muted">Image</span></div><div class="arrow">→</div><div class="box">detector_node<br>subscriber</div></div>

Publisher и subscriber знают имя и тип интерфейса, но не вызывают друг друга напрямую.

---

## Один topic может иметь несколько readers

<div class="row"><div class="box">lidar_node</div><div class="arrow">→</div><div class="box"><code>/scan</code><br><span class="muted">LaserScan</span></div><div class="arrow">→</div><div class="box">SLAM</div></div>
<div class="row"><div class="box"> </div><div class="arrow"> </div><div class="box">тот же поток</div><div class="arrow">→</div><div class="box">RViz / safety</div></div>

---

## Message type задаёт форму данных

<table><thead><tr><th>Тип</th><th>Пример</th></tr></thead><tbody><tr><td><code>String</code></td><td>Статус или учебный текст</td></tr><tr><td><code>Twist</code></td><td>Линейная и угловая скорость</td></tr><tr><td><code>LaserScan</code></td><td>Углы и массив дальностей</td></tr><tr><td><code>Odometry</code></td><td>Положение и скорость</td></tr></tbody></table>

Тип — контракт полей. QoS и namespace тоже влияют на соединение.

---

## Publisher публикует сообщение

```python
msg = String()
msg.data = 'robot ready'
self.publisher.publish(msg)
```

Узел формирует значение и отправляет объект нужного типа.

---

## Subscriber обрабатывает callback

```python
def callback(self, msg):
    self.get_logger().info(msg.data)
```

ROS вызывает callback при поступлении совместимого сообщения.

---

## Проверить topic со стороны CLI

```bash
ros2 topic list -t
ros2 topic info /chatter --verbose
ros2 topic echo /chatter --once
ros2 topic hz /chatter
```

Порядок диагностики: имя → type → endpoints → данные → частота.

---

## Имя и namespace

<div class="grid"><div class="card"><h3>Absolute</h3><code>/robot1/scan</code><br>полное имя с корнем</div><div class="card"><h3>Relative</h3><code>scan</code><br>разрешается с namespace узла</div></div>

Если topic «не найден», сверить фактическое полное имя через `ros2 topic list`.

---

## Несовпадение типа или QoS

<div class="grid"><div class="card"><h3>Разный type</h3>Publisher <code>String</code>, subscriber ожидает <code>Twist</code> → совместимости нет.</div><div class="card"><h3>QoS</h3>Тип может совпадать, но политики доставки должны быть совместимы.</div></div>

---

## Команда в topic может двигать робота

`/cmd_vel` — не безопасный учебный канал сам по себе.

<div class="warn">Любой motion test — только после проверки subscriber и только в изолированной симуляции. На реальный робот <code>topic pub</code> не запускать.</div>

---

## TIAGo: от датчика к подписчику

<div class="row"><div class="box">LiDAR</div><div class="arrow">→</div><div class="box"><code>/scan</code><br>LaserScan</div><div class="arrow">→</div><div class="box">SLAM / RViz / safety</div></div>

Имена и endpoints проверяй в фактическом графе запущенной симуляции.

---

<!-- _class: lead -->
<!-- _paginate: false -->

# Имя + тип + совместимая доставка

Так узлы ROS 2 находят общий topic.

---

## Источники

- [ROS 2: About Topics](https://docs.ros.org/en/jazzy/Concepts/Basic/About-Topics.html)
- [Python publisher/subscriber](https://docs.ros.org/en/jazzy/Tutorials/Beginner-Client-Libraries/Writing-A-Simple-Py-Publisher-And-Subscriber.html)
- [ROS 2 CLI: topics](https://docs.ros.org/en/jazzy/Tutorials/Beginner-CLI-Tools/Understanding-ROS2-Topics/Understanding-ROS2-Topics.html)
- [Практика](../2_practice/practice-v2_09_topic_v1.md)
