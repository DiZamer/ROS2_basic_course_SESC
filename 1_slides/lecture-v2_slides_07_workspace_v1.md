---
marp: true
theme: course
class: legacy
paginate: true
size: 16:9
title: "Занятие 7: workspace, package и colcon — lecture-v2"
description: "От пустой папки к собранному ROS 2-пакету в контейнере курса."
footer: 'ROS2 • Занятие 7 • lecture-v2 • лекция 40 мин из 120'
---


<!-- _class: lead -->
<!-- _paginate: false -->

# Workspace, package и colcon

## Где живут исходники и как они становятся запускаемыми

<span class="tag">Лекция · 40 минут</span><span class="tag">Практика · 40 минут</span><span class="tag">TIAGo · 40 минут</span>

---

## Workspace — мастерская проекта

<div class="row"><div class="box">Workspace<br><span class="muted">вся рабочая область</span></div><div class="arrow">содержит →</div><div class="box">Package<br><span class="muted">отдельный модуль</span></div><div class="arrow">содержит →</div><div class="box">Nodes / config</div></div>

Один workspace может содержать много пакетов.

---

## Четыре каталога — четыре роли

<div class="grid"><div class="card"><h3><code>src/</code></h3>Исходный код — правит разработчик.</div><div class="card"><h3><code>build/</code></h3>Промежуточные результаты сборки.</div><div class="card"><h3><code>install/</code></h3>Установленные файлы и setup-скрипты.</div><div class="card"><h3><code>log/</code></h3>Отчёты <code>colcon</code>.</div></div>

`build`, `install` и `log` создаются инструментами; вручную их обычно не редактируют.

---

## Путь исходника до запуска

<div class="row"><div class="box"><code>src/my_pkg</code><br><span class="muted">исходники</span></div><div class="arrow">→</div><div class="box"><code>colcon build</code><br><span class="muted">сборка workspace</span></div><div class="arrow">→</div><div class="box"><code>install/</code><br><span class="muted">готовые файлы</span></div><div class="arrow">→</div><div class="box"><code>source setup.bash</code><br><span class="muted">подключить</span></div></div>

---

## Underlay и overlay

<div class="grid"><div class="card"><h3>Underlay</h3>Базовая установка ROS 2 в контейнере, например <code>/opt/ros/jazzy</code>.</div><div class="card"><h3>Overlay</h3>Собственные пакеты workspace, подключённые поверх underlay.</div></div>

Открыли новый терминал? Убедись, что overlay подключён в этой сессии.

---

## Package — не просто папка

<div class="row"><div class="box"><code>package.xml</code><br><span class="muted">имя + зависимости</span></div><div class="box"><code>setup.py</code> /<br><code>CMakeLists.txt</code></div><div class="box">исходники<br>и ресурсы</div></div>

Build type отвечает за сборку; роль `description`, `bringup` или `node` отвечает за архитектурное назначение.

---

## Пусть skeleton создаст ROS 2 CLI

```bash
cd ~/ros2_ws/src
ros2 pkg create --build-type ament_python ros2_basics \
  --dependencies rclpy
```

Официальный генератор создаёт структуру и metadata. Разработчик добавляет свою логику.

---

## Сборка из корня workspace

```bash
cd ~/ros2_ws
colcon build --symlink-install
source install/setup.bash
ros2 pkg prefix ros2_basics
```

`colcon` упорядочивает сборку по зависимостям; `source` добавляет overlay в окружение терминала.

---

## Что не делать с build output

<div class="grid"><div class="card"><h3>Редактировать</h3><code>src/</code>, конфигурацию, исходные файлы.</div><div class="card"><h3>Не править вручную</h3><code>build/</code>, <code>install/</code>, <code>log/</code>.</div></div>

Исключи эти каталоги из Git через `.gitignore`.

---

## От пустого workspace к TIAGo

<div class="row"><div class="box">Тренировка<br>1 package</div><div class="arrow">→</div><div class="box">TIAGo<br>десятки packages</div><div class="arrow">→</div><div class="box">colcon собирает<br>по зависимостям</div></div>

Задача уровня 3 — распознать тип пакета и понять структуру, а не пересобрать весь робот на занятии.

---

## На что смотреть в TIAgo workspace?

- `tiago_description` — модель и meshes.
- `tiago_bringup` — файлы запуска и конфигурация.
- Пакеты `*_msgs` — типы интерфейсов.
- `build/install/log` — результат сборки.
- `tiago.repos` — описание внешних исходных репозиториев.

---

<!-- _class: lead -->
<!-- _paginate: false -->

# Создать → собрать → подключить

Сегодня: package в Dev Container Jazzy.

ДЗ: первый package собственной модели.

---

## Источники

- [ROS 2: creating a workspace](https://docs.ros.org/en/jazzy/Tutorials/Beginner-Client-Libraries/Creating-A-Workspace/Creating-A-Workspace.html)
- [ROS 2: creating a package](https://docs.ros.org/en/jazzy/Tutorials/Beginner-Client-Libraries/Creating-Your-First-ROS2-Package.html)
- [ROS 2: colcon tutorial](https://docs.ros.org/en/jazzy/Tutorials/Beginner-Client-Libraries/Colcon-Tutorial.html)
- [Практика](../2_practice/practice-v2_07_workspace_v1.md)
