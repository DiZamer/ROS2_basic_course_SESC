---
marp: true
theme: course
class: legacy
paginate: true
size: 16:9
title: "Занятие 21: MoveIt2 — lecture-v2"
description: "Планирование движения манипулятора и граница с ros2_control."
footer: 'ROS2 • Занятие 21 • lecture-v2 • лекция 40 мин из 120'
---


<!-- _class: lead -->
<!-- _paginate: false -->

# MoveIt2

## Планирование движения манипулятора

<span class="tag">Лекция · 40 минут</span><span class="tag">Практика · 40 минут</span><span class="tag">TIAGo · 40 минут</span>

**Вопрос:** как рука выбирает путь и почему план не равен движению?

---

## Зачем нужен MoveIt2

<div class="grid"><div class="card"><h3>Много суставов</h3>Нужно учитывать ограничения и столкновения.</div><div class="card"><h3>Цель в пространстве</h3>Нужно перевести позу в конфигурацию.</div></div>

MoveIt2 строит план, контроллеры исполняют.

**Аналогия:** диспетчер движения руки.

---

## Компоненты MoveIt2

| Компонент | Задача |
| --- | --- |
| `move_group` | центральный planning node |
| Planning scene | модель мира и препятствий |
| IK/FK | кинематика |
| Planner | траектория |
| Controllers | исполнение |

MoveIt2 — стек пакетов, а не один узел.

---

## Planning scene

<div class="grid"><div class="card"><h3>Что входит</h3>Модель робота, препятствия, объекты, ограничения.</div><div class="card"><h3>Зачем</h3>Планировщик должен знать мир.</div></div>

Устаревшая сцена → столкновение.

Сцена обновляется из симуляции или сенсоров.

---

## IK и FK

| Задача | Что делает |
| --- | --- |
| FK | по углам суставов → поза схвата |
| IK | по позе схвата → углы суставов |

IK может не иметь решения.

<div class="warn">Недостижимая цель должна отклоняться, а не ломать робота.</div>

---

## Путь от цели к траектории

```text
Goal pose
   │
   ▼
IK / planning
   │
   ▼
Trajectory
   │
   ▼
Controller
   │
   ▼
Приводы
```

Planning и execution — разные этапы.

---

## Action `MoveGroup`

```bash
ros2 interface show moveit_msgs/action/MoveGroup
```

Goal содержит цель и ограничения.

Result содержит траекторию и статус.

Feedback сообщает прогресс.

---

## Планирование и исполнение

<div class="row"><div class="box"><code>move_group</code><br><span class="muted">planning</span></div><div class="arrow">→</div><div class="box">trajectory</div><div class="arrow">→</div><div class="box">controllers<br><span class="muted">execution</span></div></div>

Ошибка плана и ошибка контроллера — разные проблемы.

---

## `ros2_control`

```bash
ros2 control list_controllers
ros2 control list_hardware_interfaces
```

Контроллер исполняет траекторию через hardware interface.

Если контроллер не активен, план не выполнится.

---

## Ошибки MoveIt2

| Симптом | Причина |
| --- | --- |
| План не строится | Цель вне зоны / collision |
| `move_group` нет | MoveIt2 не запущен |
| Траектория не исполняется | Контроллер не активен |
| Робот задевает объект | Сцена устарела |
| Ошибка IK | Недостижимая поза |

---

## Уровень 3: TIAGo

<div class="row"><div class="box"><code>tiago_moveit_config</code></div><div class="arrow">→</div><div class="box"><code>move_group</code></div><div class="arrow">→</div><div class="box">controllers</div></div>

В TIAGo MoveIt2 планирует руку, `ros2_control` исполняет.

Тесты — только в симуляции.

---

## Практика: интерфейсы

<div class="row"><div class="box">пакеты</div><div class="arrow">→</div><div class="box"><code>MoveGroup</code></div><div class="arrow">→</div><div class="box">scene</div><div class="arrow">→</div><div class="box">схема</div></div>

Результат: студент объясняет planning и execution.

Практика: [`practice-v2_21_moveit2_v1.md`](../2_practice/practice-v2_21_moveit2_v1.md)

---

## Безопасность

<div class="warn">Не отправлять движение на реальный робот в учебном упражнении.</div>

Проверяйте цель, сцену, контроллеры и симуляцию.

Cancel ≠ E-stop.

---

## Источники

- [MoveIt2 Documentation](https://moveit.picknik.ai/main/index.html)
- [MoveIt2 Tutorials](https://moveit.picknik.ai/main/doc/tutorials/tutorials.html)
- [Статья курса: moveit2_bridge.md](../2_knowledge/moveit2_bridge.md)
- [Статья курса: ros2_control.md](../2_knowledge/ros2_control.md)
- [Домашняя работа](../2_homework/homework-v2_21_moveit2_v1.md)
