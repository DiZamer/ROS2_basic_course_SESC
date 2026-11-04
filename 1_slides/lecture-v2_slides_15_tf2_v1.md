---
marp: true
theme: course
paginate: true
size: 16:9
title: "Занятие 15: tf2 и дерево координат — lecture-v2"
description: "Frame, transform и дерево координат робота."
footer: 'ROS2 • Занятие 15 • lecture-v2 • лекция 40 мин из 120'
---

<!-- _class: lead -->
<!-- _paginate: false -->

# tf2 и дерево координат

## Как связать сенсоры, корпус и карту

<span class="tag">Лекция · 40 минут</span><span class="tag">Практика · 40 минут</span><span class="tag">TIAGo · 40 минут</span>

**Вопрос:** как понять, где находится датчик относительно робота и мира?

---

## Зачем сенсору координаты

<div class="split">
<div>

### Измерение без контекста

<ul>
<li>Лидар сообщает расстояния, но не своё положение на корпусе.</li>
<li>Камера даёт изображение, но для объединения нужен frame.</li>
<li>Навигация сравнивает цель на карте с положением базы.</li>
</ul>

</div>
<div class="pipeline" style="flex-direction:column; gap:6px; margin:0;">
<div class="step">Измерение<small>расстояние, кадр</small></div>
<div class="arrow">↓</div>
<div class="step">Transform<small>сдвиг и поворот</small></div>
<div class="arrow">↓</div>
<div class="step">Положение<small>в общей системе</small></div>
</div>
</div>

<div class="callout bottom">Transform превращает измерение в точку, которую можно сопоставить с миром.</div>

---

## Frame и transform

<div class="split">
<div>

### Два разных понятия

<div class="columns2">
<div class="card"><h3>Frame</h3><p>Именованная система координат: <code>base_link</code>, <code>lidar_link</code>, <code>map</code>.</p></div>
<div class="card"><h3>Transform</h3><p>Сдвиг и поворот между parent и child.</p></div>
</div>

**Аналогия:** GPS-координаты здания и поэтажный план комнаты.

</div>
<div class="figure">
<img src="assets/tf2-transform.svg" alt="Parent и child frames с осями и transform">
<div class="caption">Transform переводит координаты из child в parent</div>
</div>
</div>

<div class="callout bottom">Frame задаёт систему координат, transform — переход между ними.</div>

---

## Static и dynamic transform

<div class="split-wide">
<div class="figure">
<img src="assets/tf2-static-dynamic.svg" alt="Сравнение static и dynamic transform">
<div class="caption">Static — крепление; dynamic — движение</div>
</div>
<div>

### Что меняется во времени?

<table>
<tr><th>Источник</th><th>Пример</th></tr>
<tr><td><code>static_transform_publisher</code></td><td><code>base_link → lidar_link</code></td></tr>
<tr><td><code>robot_state_publisher</code></td><td>суставы из URDF</td></tr>
<tr><td>SLAM / AMCL</td><td><code>map → odom</code></td></tr>
</table>

</div>
</div>

<div class="warn bottom">Ошибка в static-смещении выглядит как постоянный сдвиг всех дочерних frame-ов.</div>

---

## Типичное дерево робота

<div class="split">
<div class="figure">
<img src="assets/tf2-tree.svg" alt="Дерево map, odom, base_link и сенсоров">
<div class="caption">Дерево должно быть связным</div>
</div>
<div>

### Путь от карты к сенсору

<ul>
<li><code>map</code> — глобальная карта.</li>
<li><code>odom</code> — локальная одометрия.</li>
<li><code>base_link</code> — корпус.</li>
<li>Сенсоры и рука крепятся статически.</li>
</ul>

</div>
</div>

<div class="callout bottom">Если ребра нет, tf2 не сможет вычислить преобразование.</div>

---

## `static_transform_publisher`

### Одно ребро — одна команда

```bash
ros2 run tf2_ros static_transform_publisher \
  --x 1.0 --y 2.0 --z 0.0 \
  --yaw 0.0 --pitch 0.0 --roll 0.0 \
  --frame-id world --child-frame-id base_link
```

<div class="pipeline">
<div class="step">parent<small>world</small></div>
<div class="arrow">→</div>
<div class="step">x, y, z, rpy<small>смещение</small></div>
<div class="arrow">→</div>
<div class="step">child<small>base_link</small></div>
</div>

<div class="warn bottom">Перепутанные parent и child меняют направление преобразования.</div>

---

## Listener: `Buffer` и `TransformListener`

```python
from tf2_ros import Buffer, TransformListener
from rclpy.time import Time

self.buffer = Buffer()
self.listener = TransformListener(self.buffer, self)
transform = self.buffer.lookup_transform(
    'world', 'lidar_link', Time())
```

<div class="columns2">
<div class="card"><h3>Buffer</h3><p>Хранит известные transforms и ищет путь между frame-ами.</p></div>
<div class="card"><h3>Listener</h3><p>Подписывается на обновления и наполняет buffer.</p></div>
</div>

<div class="callout bottom">Listener не знает цепочку заранее: он задаёт вопрос «как перейти из A в B».</div>

---

## `tf2_echo` и `view_frames`

<div class="columns2">
<div class="card"><h3><code>tf2_echo</code></h3><p>Печатает преобразование между двумя frame-ами.</p></div>
<div class="card"><h3><code>view_frames</code></h3><p>Создаёт PDF со всем деревом.</p></div>
</div>

<div class="terminal">
<span class="prompt">$</span> ros2 run tf2_ros tf2_echo world lidar_link
<br><span class="key">translation:</span> x=1.20, y=2.00, z=0.10
<br><span class="ok">rotation:</span> кватернион
<br><span class="prompt">$</span> ros2 run tf2_tools view_frames
<br><span class="ok">frames.pdf создан</span>
</div>

<div class="callout bottom">Сначала смотрите дерево, затем проверяйте конкретную связь.</div>

---

## Сложение transforms

<div class="split">
<div class="figure">
<img src="assets/tf2-sum.svg" alt="Сложение world → base_link и base_link → lidar">
<div class="caption">Смещения складываются по цепочке</div>
</div>
<div>

### Почему это важно

<ul>
<li>Ошибка в креплении лидара смещает все его данные в карте.</li>
<li>Ошибка в 10 см может стать критичной в узком проходе.</li>
<li>Проверяйте каждое ребро отдельно.</li>
</ul>

</div>
</div>

<div class="callout bottom">Не исправляйте конечный frame, не проверив промежуточные.</div>

---

## Ошибки в дереве

<table class="diagnostics">
<tr><th>Симптом</th><th>Причина</th><th>Проверка</th></tr>
<tr><td><code>tf2_echo</code> не находит frame</td><td>Опечатка или узел не запущен</td><td><code>view_frames</code></td></tr>
<tr><td>Дерево неполное</td><td>Нет broadcaster-а</td><td>список узлов</td></tr>
<tr><td>Координаты не те</td><td>Неверные оси или смещение</td><td><code>tf2_echo</code> ребра</td></tr>
<tr><td>Навигация не работает</td><td>Нет <code>map → odom</code></td><td>SLAM / AMCL</td></tr>
<tr><td>Данные «устарели»</td><td>timestamp или <code>use_sim_time</code></td><td>время и частота</td></tr>
</table>

<div class="warn bottom">Не смешивайте ошибку имени, отсутствие broadcaster-а и неверное смещение.</div>

---

## Уровень 3: tf TIAGo

<div class="pipeline">
<div class="step"><code>map</code><small>карта</small></div>
<div class="arrow">→</div>
<div class="step"><code>odom</code><small>одометрия</small></div>
<div class="arrow">→</div>
<div class="step"><code>base_link</code><small>корпус</small></div>
<div class="arrow">→</div>
<div class="step">сенсоры и рука<small><code>lidar</code>, <code>camera</code>, <code>arm_*</code></small></div>
</div>

<div class="columns2">
<div class="card purple"><h3>Что искать</h3><p><code>base_footprint</code>, <code>lidar_link</code>, <code>camera_link</code>, frame-ы руки.</p></div>
<div class="card amber"><h3>Что не делать</h3><p>Не останавливать <code>robot_state_publisher</code> в общей симуляции без инструктора.</p></div>
</div>

<div class="callout bottom">Потеря transform-а ломает навигацию и восприятие. Тесты — только в симуляции.</div>

---

## Практика: дерево модели

<div class="pipeline">
<div class="step">static transforms<small>world → base</small></div>
<div class="arrow">→</div>
<div class="step">launch<small>один запуск</small></div>
<div class="arrow">→</div>
<div class="step"><code>tf2_echo</code><small>проверка</small></div>
<div class="arrow">→</div>
<div class="step"><code>view_frames</code><small>дерево</small></div>
</div>

### Результат

<ul>
<li>Дерево <code>world → base_link → lidar_link</code>.</li>
<li>Listener печатает сумму смещений.</li>
<li>После изменения смещения значение меняется.</li>
<li>После удаления ребра связь теряется.</li>
</ul>

Практика: [`practice-v2_15_tf2_v1.md`](../2_practice/practice-v2_15_tf2_v1.md)

<div class="callout bottom">Критерий: дерево строится, listener считает transform, ребро можно удалить и вернуть.</div>

---

## Проверка и диагностика

<div class="columns2">
<div>

### Команды

```bash
ros2 run tf2_ros tf2_echo world lidar_link
ros2 run tf2_tools view_frames
ros2 topic echo /tf_static --once
```

</div>
<div class="card green">

### Порядок

1. Имена frame-ов.
2. Наличие broadcaster-а.
3. Значения смещений.
4. Время и `use_sim_time`.

</div>
</div>

<div class="warn bottom">Не переименовывайте <code>base_link</code> без обновления всех связей.</div>

---

## Источники

<div class="references">

- [ROS 2 Jazzy: tf2 tutorials](https://docs.ros.org/en/jazzy/Tutorials/Intermediate/Tf2/Tf2-Main.html)
- [tf2_ros static_transform_publisher](https://docs.ros.org/en/jazzy/p/tf2_ros/)
- [Статья курса: tf2.md](../2_knowledge/tf2.md)
- [TIAGo: tf_frames.md](../3_Robot/TIAgo_humble/docs/tf_frames.md)
- [Домашняя работа](../2_homework/homework-v2_15_tf2_v1.md)

</div>
