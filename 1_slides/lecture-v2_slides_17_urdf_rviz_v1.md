---
marp: true
theme: course
class: legacy
paginate: true
size: 16:9
title: "Занятие 17: URDF/Xacro и rviz2 — lecture-v2"
description: "Модель робота как контракт для ROS 2-инструментов."
footer: 'ROS2 • Занятие 17 • lecture-v2 • лекция 40 мин из 120'
---


<!-- _class: lead -->
<!-- _paginate: false -->

# URDF/Xacro и rviz2

## Модель робота как контракт для инструментов

<span class="tag">Лекция · 40 минут</span><span class="tag">Практика · 40 минут</span><span class="tag">TIAGo · 40 минут</span>

**Вопрос:** как превратить геометрию в описание, которое понимает ROS 2?

---

## Simulation-first

<div class="grid"><div class="card"><h3>Сначала симуляция</h3>Проверить модель, TF и логику без риска для железа.</div><div class="card"><h3>Потом реальный робот</h3>Перенести проверенную конфигурацию на платформу.</div></div>

**Аналогия:** авиасимулятор перед полётом.

Симуляция не гарантирует идентичность, но ловит ошибки раньше.

---

## От CAD к структуре

<div class="row"><div class="box">CAD-детали</div><div class="arrow">→</div><div class="box">Links / joints</div><div class="arrow">→</div><div class="box">URDF/Xacro</div><div class="arrow">→</div><div class="box">ROS 2</div></div>

CAD показывает форму. URDF описывает структуру и движение.

<div class="call">Модель — вход для <code>rviz2</code>, Gazebo, MoveIt2 и <code>ros2_control</code>.</div>

---

## Link: жёсткая часть

<div class="row"><div class="box"><code>base_link</code><br><span class="muted">корпус</span></div><div class="box"><code>left_wheel</code><br><span class="muted">колесо</span></div><div class="box"><code>lidar_link</code><br><span class="muted">сенсор</span></div></div>

Каждый link имеет свою систему координат и геометрию.

Колесо — отдельный link, потому что вращается относительно корпуса.

---

## Joint: связь и движение

| Тип | Смысл |
| --- | --- |
| `fixed` | детали не двигаются |
| `continuous` | вращение без предела |
| `revolute` | вращение с пределами |

```xml
<joint name="left_wheel_joint" type="continuous">
  <parent link="base_link"/>
  <child link="left_wheel"/>
  <axis xyz="0 1 0"/>
</joint>
```

Ось должна совпадать с реальным валом.

---

## visual, collision, inertial

<div class="grid"><div class="card"><h3>Visual</h3>Как деталь выглядит в <code>rviz2</code>.</div><div class="card"><h3>Collision</h3>Как участвует в контактах.</div><div class="card"><h3>Inertial</h3>Масса и инерция.</div><div class="card"><h3>Разная сложность</h3>Collision может быть проще visual.</div></div>

---

## Xacro: параметры и макросы

```xml
<xacro:property name="wheel_radius" value="0.06"/>

<xacro:macro name="wheel" params="name y_offset">
  <link name="${name}">...</link>
  <joint name="${name}_joint" type="continuous">
    <parent link="base_link"/>
    <child link="${name}"/>
    <origin xyz="0 ${y_offset} 0"/>
    <axis xyz="0 1 0"/>
  </joint>
</xacro:macro>
```

Один макрос — два колеса без дублирования.

---

## `robot_state_publisher`

<div class="row"><div class="box"><code>robot_description</code></div><div class="arrow">→</div><div class="box"><code>robot_state_publisher</code></div><div class="arrow">→</div><div class="box">TF</div></div>

Узел читает URDF и публикует transforms между links.

`joint_state_publisher` добавляет положения подвижных суставов.

Без них модель может быть видна, но TF будет неполным.

---

## Запуск display.launch.py

```bash
ros2 launch urdf_demo display.launch.py
```

<div class="row"><div class="box"><code>robot_state_publisher</code></div><div class="box"><code>joint_state_publisher</code></div><div class="box"><code>rviz2</code></div></div>

Если модель не видна, проверьте `robot_description` и имена frame-ов.

---

## Проверка TF

```bash
ros2 run tf2_tools view_frames
ros2 run tf2_ros tf2_echo base_link lidar_link
ros2 run tf2_ros tf2_echo base_link left_wheel
```

Ожидаемо: дерево содержит корпус, колёса, лидар и камеру.

Неверный joint или axis виден как неправильное движение.

---

## Ошибки модели

| Симптом | Причина |
| --- | --- |
| Модель не видна | Нет `robot_description` |
| Нет TF | Не запущен `robot_state_publisher` |
| Колёса не вращаются | `fixed` вместо `continuous` |
| Модель «проваливается» | Нет collision или mass |
| Ошибка xacro | Опечатка в макросе |

---

## Уровень 3: tiago_description

<div class="row"><div class="box">base</div><div class="arrow">→</div><div class="box">arm / head / torso</div><div class="arrow">→</div><div class="box">Xacro + meshes</div></div>

В TIAGo описание разбито на модули. Главный Xacro включает подописания.

Не изменяем исходники PAL; читаем структуру и связи.

---

## Практика: модель в rviz2

<div class="row"><div class="box">Xacro</div><div class="arrow">→</div><div class="box"><code>colcon build</code></div><div class="arrow">→</div><div class="box"><code>rviz2</code></div><div class="arrow">→</div><div class="box">TF</div></div>

Результат: модель видна, TF проверен, параметр меняет геометрию.

Практика: [`practice-v2_17_urdf_rviz_v1.md`](../2_practice/practice-v2_17_urdf_rviz_v1.md)

---

## Источники

- [ROS 2 Jazzy: URDF tutorials](https://docs.ros.org/en/jazzy/Tutorials/Intermediate/URDF/URDF-Main.html)
- [ROS 2 Jazzy: Using Xacro](https://docs.ros.org/en/jazzy/Tutorials/Intermediate/URDF/Using-Xacro-to-Clean-Up-a-URDF-File.html)
- [Статья курса: urdf_xacro.md](../2_knowledge/urdf_xacro.md)
- [TIAGo: robot_model.md](../3_Robot/TIAgo_humble/docs/robot_model.md)
- [Домашняя работа](../2_homework/homework-v2_17_urdf_rviz_v1.md)
