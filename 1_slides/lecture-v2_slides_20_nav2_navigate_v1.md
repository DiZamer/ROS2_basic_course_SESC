---
marp: true
theme: course
class: legacy
paginate: true
size: 16:9
title: "Занятие 20: Nav2 и navigate_to_pose — lecture-v2"
description: "Планирование, costmap, controller и отмена навигационной цели."
footer: 'ROS2 • Занятие 20 • lecture-v2 • лекция 40 мин из 120'
---


<!-- _class: lead -->
<!-- _paginate: false -->

# Nav2 и `/navigate_to_pose`

## Планирование, управление и отмена цели

<span class="tag">Лекция · 40 минут</span><span class="tag">Практика · 40 минут</span><span class="tag">TIAGo · 40 минут</span>

**Вопрос:** как робот добирается до цели по карте?

---

## Зачем нужен Nav2

<div class="grid"><div class="card"><h3>Карта и AMCL</h3>Где робот и где стены?</div><div class="card"><h3>Nav2</h3>Как добраться до цели?</div></div>

SLAM строит карту. Nav2 планирует и ведёт движение.

**Аналогия:** карта, маршрут и водитель.

---

## Компоненты Nav2

| Компонент | Задача |
| --- | --- |
| Map server | карта |
| AMCL | локализация |
| Planner | глобальный путь |
| Controller | локальное движение |
| BT navigator | сценарий |

Nav2 — система компонентов, а не один узел.

---

## Costmap: стоимость проезда

<div class="grid"><div class="card"><h3>Global</h3>Для планирования маршрута.</div><div class="card"><h3>Local</h3>Для объезда препятствий.</div></div>

Слои: карта, `/scan`, inflation.

Высокая стоимость — нежелательная клетка.

---

## Planner и controller

<div class="row"><div class="box">Goal</div><div class="arrow">→</div><div class="box">Planner</div><div class="arrow">→</div><div class="box">Path</div><div class="arrow">→</div><div class="box">Controller</div><div class="arrow">→</div><div class="box"><code>/cmd_vel</code></div></div>

Planner строит путь. Controller ведёт по нему.

Если путь заблокирован, behavior server выполняет восстановление.

---

## Action `NavigateToPose`

```text
Goal: pose в map
Feedback: прогресс
Result: успех / отмена / ошибка
Cancel: запрос остановки
```

Тип: `nav2_msgs/action/NavigateToPose`.

Это тот же action-контракт, что в занятии 11.

---

## Запуск Nav2 с картой

```bash
ros2 launch gazebo_demo gazebo.launch.py
ros2 launch nav2_bringup bringup_launch.py \
  map:=$HOME/my_map.yaml use_sim_time:=true
```

`bringup_launch.py` запускает локализацию, planner, controller и BT navigator.

Карта должна быть сохранена заранее.

---

## Начальная поза

В RViz: `2D Pose Estimate`.

Затем проверьте:

```bash
ros2 run tf2_ros tf2_echo map base_link
```

Без начальной позы AMCL не знает, где робот на карте.

---

## Goal и feedback

```bash
ros2 action send_goal /navigate_to_pose \
  nav2_msgs/action/NavigateToPose \
  "{pose: {header: {frame_id: map}, pose: {position: {x: 1.0, y: 0.0, z: 0.0}, orientation: {w: 1.0}}}}" \
  --feedback
```

Feedback показывает прогресс, result — итог.

---

## Cancel и безопасность

<div class="warn">Cancel — запрос серверу, не E-stop. Робот не обязан остановиться мгновенно.</div>

Перед goal проверьте карту, frame, начальную позу и процедуру остановки.

На реальный робот goal не отправляем.

---

## Ошибки навигации

| Симптом | Причина |
| --- | --- |
| Goal отклонён | Нет карты или локализации |
| Робот не едет | Нет controller |
| Путь не строится | Goal вне карты |
| Робот застревает | Узкий проход |
| Cancel не работает | Server занят |

---

## Уровень 3: Nav2 TIAGo

<div class="row"><div class="box"><code>/navigate_to_pose</code></div><div class="arrow">→</div><div class="box">Nav2</div><div class="arrow">→</div><div class="box"><code>/cmd_vel</code></div></div>

В TIAGo Nav2 управляет мобильной базой.

Тесты с goal — только в изолированной симуляции и с инструктором.

---

## Практика: маршрут в симуляции

<div class="row"><div class="box">карта</div><div class="arrow">→</div><div class="box">поза</div><div class="arrow">→</div><div class="box">goal</div><div class="arrow">→</div><div class="box">feedback</div></div>

Результат: робот доезжает до цели, cancel проверен.

Практика: [`practice-v2_20_nav2_navigate_v1.md`](../2_practice/practice-v2_20_nav2_navigate_v1.md)

---

## Источники

- [Nav2 documentation](https://docs.nav2.org/)
- [NavigateToPose](https://docs.nav2.org/commander_server/index.html)
- [Статья курса: nav2_bridge.md](../2_knowledge/nav2_bridge.md)
- [Статья курса: actions.md](../2_knowledge/actions.md)
- [Домашняя работа](../2_homework/homework-v2_20_nav2_navigate_v1.md)
