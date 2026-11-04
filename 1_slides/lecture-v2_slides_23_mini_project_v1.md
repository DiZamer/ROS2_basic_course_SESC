---
marp: true
theme: course
paginate: true
size: 16:9
title: "Занятие 23: мини-проект — lecture-v2"
description: "Интеграция topic, service, action, parameters и launch."
footer: 'ROS2 • Занятие 23 • lecture-v2 • лекция 40 мин из 120'
---

<!-- _class: lead -->
<!-- _paginate: false -->

# Мини-проект

## Как связать topic, service, action и launch

<span class="tag">Лекция · 40 минут</span><span class="tag">Практика · 40 минут</span><span class="tag">TIAGo · 40 минут</span>

**Вопрос:** как отдельные механизмы становятся системой?

---

## Зачем связывать механизмы

<div class="columns3">
<div class="card"><h3>Отдельные примеры</h3><p>Показывают механизм по одному: topic, service, action.</p></div>
<div class="card green"><h3>Система</h3><p>Показывает, как механизмы работают вместе в одном приложении.</p></div>
<div class="card amber"><h3>Единый запуск</h3><p>Launch связывает узлы, параметры и интерфейсы.</p></div>
</div>

<div class="summary">
<div class="big">Один узел может быть subscriber, service client и action client.</div>
<div class="next">Мини-проект делает эту связку наблюдаемой.</div>
</div>

<div class="callout bottom">Мини-проект показывает, как интерфейсы складываются в систему.</div>

---

## Архитектура системы

<div class="split-wide">
<div class="figure">
<img src="assets/mini-project-graph.svg" alt="Граф мини-проекта из четырёх узлов">
<div class="caption">Четыре узла, три механизма связи</div>
</div>
<div>

### Роли

<ul>
<li><code>sensor_node</code> — источник данных.</li>
<li><code>processor_node</code> — логика.</li>
<li><code>alarm_server</code> — короткий ответ.</li>
<li><code>task_server</code> — длительная задача.</li>
</ul>

</div>
</div>

<div class="callout bottom">Topic — поток, service — ответ, action — прогресс и отмена.</div>

---

## `sensor_node` и topic

<div class="split">
<div>

### Поток измерений

<div class="card"><h3><code>/sensor_data</code></h3><p>Тип <code>Float32</code>, публикуется с заданной частотой.</p></div>

<table>
<tr><th>Параметр</th><th>Смысл</th></tr>
<tr><td><code>publish_rate</code></td><td>частота публикации</td></tr>
<tr><td><code>max_value</code></td><td>диапазон значений</td></tr>
</table>

</div>
<div class="pipeline" style="flex-direction:column; gap:6px; margin:0;">
<div class="step">sensor_node<small>publisher</small></div>
<div class="arrow">↓</div>
<div class="step">/sensor_data<small>Float32</small></div>
<div class="arrow">↓</div>
<div class="step">processor<small>subscriber</small></div>
</div>
</div>

<div class="callout bottom">Publisher и subscriber связываются именем topic и типом сообщения.</div>

---

## `processor_node`

<div class="columns3">
<div class="card"><h3>Subscriber</h3><p>Читает <code>/sensor_data</code>.</p></div>
<div class="card green"><h3>Service client</h3><p>Вызывает <code>/alarm</code>.</p></div>
<div class="card purple"><h3>Action client</h3><p>Запускает <code>/process_task</code>.</p></div>
</div>

<div class="pipeline">
<div class="step">значение<small>из topic</small></div>
<div class="arrow">→</div>
<div class="step">сравнение с <code>threshold</code><small>решение</small></div>
<div class="arrow">→</div>
<div class="step">alarm + task<small>реакция</small></div>
</div>

<div class="warn bottom">Processor ждёт доступности service и action. Без серверов он не завершит запуск.</div>

---

## `alarm_server` и service

<div class="split">
<div>

### Короткий запрос-ответ

<div class="card green"><h3><code>/alarm</code></h3><p>Тип <code>std_srvs/srv/Trigger</code>. Возвращает <code>success</code> и сообщение.</p></div>

</div>
<div class="terminal">
<span class="prompt">$</span> ros2 service call /alarm \
<br>&nbsp;&nbsp;std_srvs/srv/Trigger "{}"
<br><span class="ok">success=True</span>
<br><span class="key">message='Alarm #1 confirmed'</span>
</div>
</div>

<div class="callout bottom">Service подходит для короткой команды с подтверждением.</div>

---

## `task_server` и action

<div class="split">
<div>

### Длительная задача

<div class="card purple"><h3><code>/process_task</code></h3><p>Fibonacci: goal, feedback, result, cancel.</p></div>

<ul>
<li>Goal задаёт <code>order</code>.</li>
<li>Feedback показывает прогресс.</li>
<li>Cancel запрашивает остановку.</li>
</ul>

</div>
<div class="terminal">
<span class="prompt">$</span> ros2 action send_goal \
<br>&nbsp;&nbsp;/process_task \
<br>&nbsp;&nbsp;example_interfaces/action/Fibonacci \
<br>&nbsp;&nbsp;"{order: 8}" --feedback
<br><span class="key">feedback:</span> [0, 1, 1, 2, ...]
<br><span class="ok">result: sequence</span>
</div>
</div>

---

## Параметры и launch

<div class="columns2">
<div>

### YAML

```yaml
sensor_node:
  ros__parameters:
    publish_rate: 1.0
    max_value: 10.0

processor_node:
  ros__parameters:
    threshold: 7.0
```

</div>
<div>

### Launch

```bash
ros2 launch mini_project \
  system.launch.py threshold:=0.0
```

</div>
</div>

<div class="callout bottom">Одна команда запускает четыре узла и передаёт параметр.</div>

---

## Запуск системы

```bash
cd ~/ros2_ws
colcon build --packages-select mini_project
source install/setup.bash
ros2 launch mini_project system.launch.py threshold:=0.0
```

<div class="columns3">
<div class="card"><h3>Sensor</h3><p>Данные идут.</p></div>
<div class="card green"><h3>Alarm</h3><p>Service отвечает.</p></div>
<div class="card purple"><h3>Task</h3><p>Feedback виден.</p></div>
</div>

<div class="warn bottom"><code>threshold:=0.0</code> — только учебный режим для демонстрации.</div>

---

## Проверка graph

<div class="terminal">
<span class="prompt">$</span> ros2 node list
<br>sensor_node processor_node alarm_server task_server
<br><span class="prompt">$</span> ros2 topic list -t
<br><span class="ok">/sensor_data</span> [std_msgs/msg/Float32]
<br><span class="prompt">$</span> ros2 service list -t
<br><span class="ok">/alarm</span> [std_srvs/srv/Trigger]
<br><span class="prompt">$</span> ros2 action list -t
<br><span class="ok">/process_task</span> [example_interfaces/action/Fibonacci]
</div>

<div class="callout bottom">Graph показывает связи, а не файлы проекта.</div>

---

## Ошибки интеграции

<table class="diagnostics">
<tr><th>Симптом</th><th>Причина</th><th>Проверка</th></tr>
<tr><td>Processor ждёт service</td><td>alarm_server не запущен</td><td>лог launch</td></tr>
<tr><td>Нет action</td><td>task_server не запущен</td><td><code>action list</code></td></tr>
<tr><td>Нет данных</td><td>sensor_node не работает</td><td><code>topic echo</code></td></tr>
<tr><td>Threshold не применяется</td><td>Ошибка типа/имени</td><td><code>param get</code></td></tr>
<tr><td>Graph пуст</td><td>Не тот domain</td><td><code>node list</code></td></tr>
</table>

<div class="warn bottom">Проверяйте систему по слоям: процесс, topic, service, action.</div>

---

## Уровень 3: TIAGo

<div class="pipeline">
<div class="step">Sensors<small>/scan, /camera</small></div>
<div class="arrow">→</div>
<div class="step">Perception</div>
<div class="arrow">→</div>
<div class="step">Navigation</div>
<div class="arrow">→</div>
<div class="step">Base<small>/cmd_vel</small></div>
</div>

<div class="columns2">
<div class="card"><h3>Та же идея</h3><p>Независимые компоненты и явные интерфейсы.</p></div>
<div class="card purple"><h3>Больше масштаб</h3><p>Topics, services и actions связывают подсистемы.</p></div>
</div>

<div class="callout bottom">На зачёте 2 студент показывает свою систему и объясняет связи.</div>

---

## Практика: проверить систему

<div class="pipeline">
<div class="step">launch<small>четыре узла</small></div>
<div class="arrow">→</div>
<div class="step">graph<small>связи</small></div>
<div class="arrow">→</div>
<div class="step">service<small>ответ</small></div>
<div class="arrow">→</div>
<div class="step">action<small>feedback</small></div>
</div>

### Результат

<ul>
<li>Система запущена одной командой.</li>
<li>Механизмы проверены через CLI.</li>
<li>Параметр меняет поведение.</li>
</ul>

Практика: [`practice-v2_23_mini_project_v1.md`](../2_practice/practice-v2_23_mini_project_v1.md)

---

## Источники

<div class="references">

- [ROS 2 topics](https://docs.ros.org/en/jazzy/Concepts/Basic/About-Topics.html)
- [ROS 2 services](https://docs.ros.org/en/jazzy/Concepts/Basic/About-Services.html)
- [ROS 2 actions](https://docs.ros.org/en/jazzy/Concepts/Basic/About-Actions.html)
- [Пример: mini_project](../2_code/mini_project/)
- [Домашняя работа](../2_homework/homework-v2_23_mini_project_v1.md)

</div>
