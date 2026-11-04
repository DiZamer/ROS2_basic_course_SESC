---
marp: true
theme: course
paginate: true
size: 16:9
title: "Занятие 18: Gazebo и ros2_control — lecture-v2"
description: "Симуляция, bridge и путь команды скорости до приводов."
footer: 'ROS2 • Занятие 18 • lecture-v2 • лекция 40 мин из 120'
---

<!-- _class: lead -->
<!-- _paginate: false -->

# Gazebo и ros2_control

## Симуляция, bridge и путь команды до приводов

<span class="tag">Лекция · 40 минут</span><span class="tag">Практика · 40 минут</span><span class="tag">TIAGo · 40 минут</span>

**Вопрос:** как команда из ROS 2 двигает робота в симуляции?

---

## Зачем нужен симулятор

<div class="columns3">
<div class="card green"><h3>Физика</h3><p>Гравитация, контакты, трение, сенсоры.</p></div>
<div class="card"><h3>Безопасность</h3><p>Ошибки видны до реального робота.</p></div>
<div class="card amber"><h3>Повторяемость</h3><p>Один сценарий работает на разных машинах.</p></div>
</div>

<div class="summary">
<div class="big">Симулятор — лётный тренажёр для робота.</div>
<div class="next">Он не заменяет железо, но ловит ошибки модели и логики.</div>
</div>

<div class="callout bottom">Сначала проверяем в симуляции, затем повторяем на роботе.</div>

---

## Gazebo: физика и сенсоры

<div class="split">
<div class="figure">
<img src="assets/gazebo-layers.svg" alt="Слои Gazebo: world, model, plugins, sensors">
<div class="caption">World задаёт условия, model — тело робота</div>
</div>
<div>

### Что считает Gazebo

<ul>
<li>Гравитацию и контакты.</li>
<li>Поведение приводов через plugins.</li>
<li>Данные лидара, камеры и одометрии.</li>
</ul>

</div>
</div>

<div class="callout bottom">URDF задаёт модель, world — условия симуляции.</div>

---

## Bridge: Gazebo ↔ ROS 2

<div class="split">
<div class="figure">
<img src="assets/gazebo-bridge.svg" alt="Gazebo, ros_gz_bridge и ROS 2">
<div class="caption">Bridge переводит типы сообщений</div>
</div>
<div>

### Зачем нужен bridge

<table>
<tr><th>Gazebo</th><th>ROS 2</th></tr>
<tr><td><code>/cmd_vel</code></td><td><code>geometry_msgs/Twist</code></td></tr>
<tr><td><code>/odom</code></td><td><code>nav_msgs/Odometry</code></td></tr>
<tr><td><code>/scan</code></td><td><code>sensor_msgs/LaserScan</code></td></tr>
</table>

</div>
</div>

<div class="warn bottom">Без bridge ROS 2-узлы не увидят сенсоры и команды.</div>

---

## Путь команды скорости

<div class="split-wide">
<div class="figure">
<img src="assets/cmdvel-path.svg" alt="Путь /cmd_vel через bridge и Gazebo plugin к колёсам">
<div class="caption">От publisher до колёс</div>
</div>
<div>

### Слои пути

<ul>
<li>ROS 2 publisher формирует <code>Twist</code>.</li>
<li><code>ros_gz_bridge</code> переводит сообщение.</li>
<li>Gazebo plugin вычисляет движение колёс.</li>
</ul>

</div>
</div>

<div class="callout bottom">В полной системе между bridge и колёсами может находиться <code>ros2_control</code>.</div>

---

## Plugin или ros2_control

<div class="split">
<div class="figure">
<img src="assets/plugin-vs-control.svg" alt="Сравнение Gazebo plugin и ros2_control">
<div class="caption">Два разных уровня управления</div>
</div>
<div>

### Не путайте пути

<div class="card amber"><h3>Plugin</h3><p>Быстрый учебный пример. Не переносится на реальные приводы.</p></div>
<div class="card purple"><h3><code>ros2_control</code></h3><p>Контроллеры и hardware interface. Стандартный путь для платформы.</p></div>

</div>
</div>

---

## `controller_manager`

<div class="pipeline">
<div class="step"><code>/cmd_vel</code><small>команда</small></div>
<div class="arrow">→</div>
<div class="step">controller<small>преобразование</small></div>
<div class="arrow">→</div>
<div class="step">hardware interface<small>приводы</small></div>
</div>

```bash
ros2 control list_controllers
ros2 control list_hardware_interfaces
```

<div class="warn bottom">Контроллеры имеют состояния. Не переключайте их на реальном роботе без разрешения.</div>

---

## Запуск gazebo_demo

```bash
cd ~/ros2_ws
colcon build --packages-select gazebo_demo
source install/setup.bash
ros2 launch gazebo_demo gazebo.launch.py
```

<div class="columns3">
<div class="card"><h3>Gazebo</h3><p>Мир и физика.</p></div>
<div class="card"><h3>Bridge</h3><p>Типы и topics.</p></div>
<div class="card"><h3>RViz2</h3><p>TF и модель.</p></div>
</div>

<div class="callout bottom">Одна команда запускает полный полигон.</div>

---

## Проверка topics

<div class="terminal">
<span class="prompt">$</span> ros2 topic list -t
<br><span class="ok">/cmd_vel</span> [geometry_msgs/msg/Twist]
<br><span class="ok">/odom</span> [nav_msgs/msg/Odometry]
<br><span class="ok">/scan</span> [sensor_msgs/msg/LaserScan]
<br><span class="prompt">$</span> ros2 topic hz /scan
<br><span class="key">average rate:</span> 10.0
</div>

<div class="columns2">
<div class="card"><h3>Topic есть</h3><p>Проверьте тип и данные.</p></div>
<div class="card amber"><h3>Данных нет</h3><p>Проверьте plugin и bridge.</p></div>
</div>

---

## Движение в симуляции

```bash
ros2 topic pub --once /cmd_vel geometry_msgs/msg/Twist \
  "{linear: {x: 0.0}, angular: {z: 0.0}}"

ros2 topic pub --rate 5 /cmd_vel geometry_msgs/msg/Twist \
  "{linear: {x: 0.2}, angular: {z: 0.0}}"
```

<div class="pipeline">
<div class="step">нулевая скорость<small>проверка канала</small></div>
<div class="arrow">→</div>
<div class="step">малая скорость<small>движение</small></div>
<div class="arrow">→</div>
<div class="step">нулевая<small>остановка</small></div>
</div>

<div class="danger bottom">Только изолированная симуляция. На реальный робот — нельзя.</div>

---

## Ошибки симуляции

<table class="diagnostics">
<tr><th>Симптом</th><th>Причина</th><th>Проверка</th></tr>
<tr><td>Модель не видна</td><td>Ошибка spawn/xacro</td><td>лог launch</td></tr>
<tr><td>Нет <code>/cmd_vel</code></td><td>Нет bridge/plugin</td><td><code>topic list</code></td></tr>
<tr><td>Робот не едет</td><td>Нулевая скорость</td><td>команда</td></tr>
<tr><td><code>/scan</code> пуст</td><td>Нет сенсора</td><td>URDF</td></tr>
<tr><td>Робот «улетает»</td><td>Масса/инерция</td><td>URDF</td></tr>
</table>

<div class="warn bottom">Сначала лог launch, затем topics, затем движение.</div>

---

## Уровень 3: TIAGo

<div class="pipeline">
<div class="step">Gazebo Classic<small>симуляция</small></div>
<div class="arrow">→</div>
<div class="step"><code>controller_manager</code><small>контроллеры</small></div>
<div class="arrow">→</div>
<div class="step"><code>ros2_control</code><small>hardware interface</small></div>
<div class="arrow">→</div>
<div class="step">приводы<small>движение</small></div>
</div>

<div class="columns2">
<div class="card purple"><h3>Что проверить</h3><p>Состояние контроллеров и hardware interfaces.</p></div>
<div class="card amber"><h3>Чего не делать</h3><p>Не переключать контроллеры на реальном роботе.</p></div>
</div>

---

## Практика: запуск и проверка

<div class="pipeline">
<div class="step">Gazebo<small>модель</small></div>
<div class="arrow">→</div>
<div class="step">topics<small>типы</small></div>
<div class="arrow">→</div>
<div class="step"><code>/cmd_vel</code><small>команда</small></div>
<div class="arrow">→</div>
<div class="step"><code>/odom</code><small>результат</small></div>
</div>

### Результат

<ul>
<li>Модель едет в симуляции.</li>
<li>Данные обновляются.</li>
<li>Студент объясняет путь команды.</li>
</ul>

Практика: [`practice-v2_18_gazebo_control_v1.md`](../2_practice/practice-v2_18_gazebo_control_v1.md)

<div class="callout bottom">Критерий: модель едет, topics обновляются, путь команды объяснён.</div>

---

## Источники

<div class="references">

- [Gazebo documentation](https://gazebosim.org/docs)
- [ros_gz bridge](https://github.com/gazebosim/ros_gz)
- [ros2_control documentation](https://control.ros.org/)
- [Статья курса: simulation.md](../2_knowledge/simulation.md)
- [Статья курса: ros2_control.md](../2_knowledge/ros2_control.md)
- [Домашняя работа](../2_homework/homework-v2_18_gazebo_control_v1.md)

</div>
