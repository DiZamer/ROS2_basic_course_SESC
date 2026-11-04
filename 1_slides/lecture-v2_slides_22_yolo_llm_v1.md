---
marp: true
theme: course
class: legacy
paginate: true
size: 16:9
title: "Занятие 22: YOLO и LLM bridge — lecture-v2"
description: "Восприятие, policy и safety между фактами и действиями."
footer: 'ROS2 • Занятие 22 • lecture-v2 • лекция 40 мин из 120'
---


<!-- _class: lead -->
<!-- _paginate: false -->

# YOLO и LLM bridge

## Восприятие, policy и safety между фактами и действиями

<span class="tag">Лекция · 40 минут</span><span class="tag">Практика · 40 минут</span><span class="tag">TIAGo · 40 минут</span>

**Вопрос:** как AI-компоненты подключаются к роботу, не управляя моторами напрямую?

---

## Восприятие: от кадра к факту

```text
camera_node
   │ /camera/image_raw
   ▼
yolo_node
   │ /detections
   ▼
consumer
```

Detection содержит метку, confidence и координаты.

Это факт, а не команда.

---

## Граница perception/control

<div class="grid"><div class="card"><h3>Perception</h3>Что видно?</div><div class="card"><h3>Control</h3>Что делать?</div></div>

<div class="warn">Ошибка модели не должна напрямую менять движение.</div>

Решение принимает planner или safety.

---

## Confidence и метки

<div class="row"><div class="box">label</div><div class="box">confidence</div><div class="box">position</div></div>

Низкий confidence → не доверять.

Неизвестная метка → блокировать.

Порог зависит от задачи и риска.

---

## LLM bridge

```text
voice/text → LLM → task planner → policy → safety → Nav2/MoveIt2
```

LLM понимает язык, но не знает состояние робота.

Он формирует задачу, а не `/cmd_vel`.

---

## Policy layer

| Проверка | Пример |
| --- | --- |
| Команда известна? | navigate/stop/look |
| Разрешена сейчас? | режим, зона |
| Поля корректны? | frame, цель |

Неизвестная команда блокируется.

Policy отвечает за смысл.

---

## Safety layer

- E-stop;
- препятствие слишком близко;
- батарея;
- связь;
- watchdog.

Safety отвечает за физическое состояние.

Policy и safety дополняют друг друга.

---

## Схема решения

```text
Факт/команда
     │
     ▼
policy ── BLOCK
     │ ALLOW
     ▼
safety ── BLOCK
     │ ALLOW
     ▼
planner / action
```

Решение принимается до движения.

---

## Ошибки восприятия

| Симптом | Причина |
| --- | --- |
| `/detections` пуст | Нет изображения |
| Низкая точность | Порог/модель |
| Ложная метка | Ограничение модели |
| Нет реакции | Нет потребителя |
| Камера заглушена | Нет входного потока |

---

## Ошибки LLM

| Симптом | Причина |
| --- | --- |
| Неизвестная команда | Нет policy |
| Команда без проверки | Нет safety |
| Нет ответа | Нет модели/сервиса |
| Неверный frame | Нет валидации |
| Опасное действие | Нет границы |

---

## Уровень 3: TIAGo

<div class="row"><div class="box">камера</div><div class="arrow">→</div><div class="box">perception</div><div class="arrow">→</div><div class="box">policy</div><div class="arrow">→</div><div class="box">Nav2/MoveIt2</div></div>

В TIAGo perception и LLM bridge — отдельные слои.

Прямого доступа к моторам нет.

---

## Практика: gate

<div class="row"><div class="box">факт</div><div class="arrow">→</div><div class="box">gate</div><div class="arrow">→</div><div class="box">ALLOW/BLOCK</div></div>

Результат: валидный факт проходит, низкий confidence и неизвестная метка блокируются.

Практика: [`practice-v2_22_yolo_llm_v1.md`](../2_practice/practice-v2_22_yolo_llm_v1.md)

---

## Безопасность

<div class="warn">YOLO и LLM не управляют приводами напрямую. Решение проходит через policy и safety.</div>

Тесты — только в симуляции.

Не отправляйте голосовые команды реальному роботу.

---

## Источники

- [vision_msgs](https://github.com/ros-perception/vision_msgs)
- [cv_bridge](https://github.com/ros-perception/vision_opencv)
- [Nav2 Behavior Trees](https://docs.nav2.org/behavior_trees/index.html)
- [Статья курса: yolo_bridge.md](../2_knowledge/yolo_bridge.md)
- [Статья курса: llm_bridge.md](../2_knowledge/llm_bridge.md)
- [Статья курса: safety.md](../2_knowledge/safety.md)
- [Домашняя работа](../2_homework/homework-v2_22_yolo_llm_v1.md)
