---
marp: true
theme: course
class: legacy
paginate: true
size: 16:9
title: "Занятие 11: Action server и client — lecture-v2"
description: "Жизненный цикл ROS 2 Action: goal, feedback, result, cancel."
footer: 'ROS2 • Занятие 11 • lecture-v2 • лекция 40 мин из 120'
---


<!-- _class: lead -->
<!-- _paginate: false -->

# Action: длительная задача

## Цель, прогресс, итог и отмена

<span class="tag">Лекция · 40 минут</span><span class="tag">Практика · 40 минут</span><span class="tag">TIAGo · 40 минут</span>

---

## Когда задача длится дольше запроса?

<div class="grid"><div class="card"><h3>Service</h3>Короткий запрос, ждём один ответ.</div><div class="card"><h3>Action</h3>Задача выполняется долго; нужен прогресс и отмена.</div></div>

---

## Четыре части Action

<div class="row"><div class="box">Goal<br><span class="muted">что сделать?</span></div><div class="arrow">→</div><div class="box">Feedback<br><span class="muted">как продвигается?</span></div><div class="arrow">→</div><div class="box">Result<br><span class="muted">чем закончилось?</span></div></div>

Отдельная дорожка: client может запросить **Cancel** пока задача активна.

---

## Lifecycle: client просит, server решает и выполняет

<div class="row"><div class="box">Отправить goal</div><div class="arrow">→</div><div class="box">Accept / reject</div><div class="arrow">→</div><div class="box">Выполнить + feedback</div><div class="arrow">→</div><div class="box">Success / canceled / aborted</div></div>

Cancel — запрос серверу, не мгновенная остановка привода.

---

## Учебный Action: Fibonacci

```text
Goal: order = 8
Feedback: [0, 1, 1, 2, ...]
Result: итоговая последовательность
```

Задача специально безопасна: нет движения робота, легко увидеть шаги прогресса.

---

## CLI как Action Client

```bash
ros2 action list -t
ros2 action info /fibonacci
ros2 action send_goal /fibonacci \
  example_interfaces/action/Fibonacci "{order: 30}" --feedback
```

`Ctrl+C` в Jazzy CLI запрашивает cancel активной goal.

---

## Server должен обработать отмену

```python
if goal_handle.is_cancel_requested:
    goal_handle.canceled()
    return result
```

Server проверяет cancel во время выполнения и корректно завершает goal.

---

## Как устроены роли

<div class="row"><div class="box">Action Client<br><span class="muted">goal / feedback / result</span></div><div class="arrow">⇄</div><div class="box">Action Server<br><span class="muted">accept / execute / cancel</span></div></div>

Внутри протокол сочетает feedback/status topics и goal/result/cancel services; приложению обычно удобен единый Action API.

---

## Какой интерфейс выбрать?

| Задача | Механизм |
| --- | --- |
| Поток LiDAR | Topic |
| Короткий запрос состояния | Service |
| Поехать к координате с прогрессом | Action |

---

## TIAGo: `/navigate_to_pose`

<div class="row"><div class="box">Goal<br><span class="muted">pose в map</span></div><div class="arrow">→</div><div class="box">Nav2 планирует</div><div class="arrow">→</div><div class="box">Feedback</div><div class="arrow">→</div><div class="box">Result / cancel</div></div>

На занятии читаем interface. Отправляем goal только в изолированной симуляции с инструктором.

---

## Безопасная граница

<div class="warn">Action cancel не заменяет E-stop. Не отправляй навигационную goal физическому роботу для учебного теста.</div>

Сначала проверь server, type, frame, map и среду выполнения.

---

## Переход к зачёту 1

Topic = поток · Service = короткий ответ · Action = длительная цель.

Следом: зачёт по архитектуре и механизмам связи занятий 6–11.

---

<!-- _class: lead -->
<!-- _paginate: false -->

# Цель → прогресс → результат

…и корректная обработка отмены.

---

## Источники

- [ROS 2 Jazzy: actions](https://docs.ros.org/en/jazzy/Concepts/Basic/About-Actions.html)
- [Python action server/client](https://docs.ros.org/en/jazzy/Tutorials/Intermediate/Writing-an-Action-Server-Client/Py.html)
- [ROS 2 examples action server](https://github.com/ros2/examples/tree/jazzy/rclpy/actions/minimal_action_server)
- [Практика](../2_practice/practice-v2_11_action_v1.md) · [ДЗ](../2_homework/homework-v2_11_action_v1.md)
