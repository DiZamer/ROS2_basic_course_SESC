---
marp: true
theme: course
class: legacy
paginate: true
size: 16:9
title: "Занятие 10: Service и client — lecture-v2"
description: "Запрос, ответ, короткая операция и ограничения service."
footer: 'ROS2 • Занятие 10 • lecture-v2 • лекция 40 мин из 120'
---


<!-- _class: lead -->
<!-- _paginate: false -->

# Service и client

## Запрос → обработка → ответ

<span class="tag">Лекция · 40 минут</span><span class="tag">Практика · 40 минут</span><span class="tag">TIAGo · 40 минут</span>

---

## Когда потока недостаточно?

<div class="grid"><div class="card"><h3>Topic</h3>«Публикуй измерения постоянно».</div><div class="card"><h3>Service</h3>«Проверь/выполни запрос и верни ответ».</div></div>

Пример: запросить состояние батареи или установить краткую настройку.

---

## Модель service

<div class="row"><div class="box">Client<br>создаёт request</div><div class="arrow">request →</div><div class="box">Service server<br>callback</div><div class="arrow">response →</div><div class="box">Client<br>читает ответ</div></div>

Service — логический запрос-ответ. Ответ не гарантирован, если server недоступен или задача завершилась ошибкой.

---

## Type описывает обе стороны

```text
example_interfaces/srv/AddTwoInts

Request:  a, b
Response: sum
```

Client и server должны использовать один тип service.

---

## Server обрабатывает запрос

```python
def add_two_ints(self, request, response):
    response.sum = request.a + request.b
    return response
```

Callback выполняется, когда server node обслуживает события.

---

## Client ждёт доступность и отправляет запрос

```python
client.wait_for_service(timeout_sec=2.0)
future = client.call_async(request)
```

`call_async()` возвращает Future. Долгий обмен не блокируй внутри callback того же node.

---

## Вызвать service без отдельной программы

```bash
ros2 service list -t
ros2 service type /add_two_ints
ros2 service call /add_two_ints \
  example_interfaces/srv/AddTwoInts "{a: 5, b: 3}"
```

Ожидаемый response: `sum: 8`.

---

## Server не отвечает? Проверь путь

<div class="row"><div class="box">Service name</div><div class="arrow">→</div><div class="box">Server доступен?</div><div class="arrow">→</div><div class="box">Request type</div><div class="arrow">→</div><div class="box">Callback + response</div></div>

Наличие имени в системе не доказывает, что операция завершится успешно.

---

## Topic, service и action — разные задачи

| Topic | Service | Action |
| --- | --- | --- |
| Поток данных | Короткий request/response | Длительная цель, progress, cancel |
| `/scan` | запросить настройку | ехать к цели |

---

## TIAGo: services — только после проверки

<div class="row"><div class="box">ros2 service list -t</div><div class="arrow">→</div><div class="box">Проверить type<br>и назначение</div><div class="arrow">→</div><div class="box">Только затем вызывать</div></div>

E-stop test — только в изолированной симуляции и с инструктором.

---

<!-- _class: lead -->
<!-- _paginate: false -->

# Запрос полезен,
# когда нужен конкретный ответ

---

## Источники

- [ROS 2 services](https://docs.ros.org/en/jazzy/Concepts/Basic/About-Services.html)
- [Python service tutorial](https://docs.ros.org/en/jazzy/Tutorials/Beginner-Client-Libraries/Writing-A-Simple-Py-Service-And-Client.html)
- [Практика](../2_practice/practice-v2_10_service_v1.md) · [ДЗ](../2_homework/homework-v2_10_service_v1.md)
