---
marp: true
theme: course
class: legacy
paginate: true
size: 16:9
title: "Занятие 19: Nav2, карта и SLAM — lecture-v2"
description: "Построение карты, локализация и frame-ы навигации."
footer: 'ROS2 • Занятие 19 • lecture-v2 • лекция 40 мин из 120'
---


<!-- _class: lead -->
<!-- _paginate: false -->

# Nav2, карта и SLAM

## Как робот строит карту и находит себя на ней

<span class="tag">Лекция · 40 минут</span><span class="tag">Практика · 40 минут</span><span class="tag">TIAGo · 40 минут</span>

**Вопрос:** откуда навигация знает, где стены и где робот?

---

## Зачем нужна карта

<div class="grid"><div class="card"><h3>Без карты</h3>Локальный объезд, нет глобального плана.</div><div class="card"><h3>С картой</h3>Маршрут, цели и препятствия в общем плане.</div></div>

**Аналогия:** план здания и отметка «вы здесь».

Карта без локализации бесполезна; локализация без карты не задаёт маршрут.

---

## Сетка занятости

| Значение | Смысл |
| --- | --- |
| free | проходимо |
| occupied | препятствие |
| unknown | неизвестно |

Карта — изображение с разрешением и origin.

Клетка может быть больше или меньше реального препятствия.

---

## SLAM: карта и положение

<div class="row"><div class="box"><code>/scan</code></div><div class="arrow">→</div><div class="box"><code>slam_toolbox</code></div><div class="arrow">→</div><div class="box"><code>/map</code></div></div>

SLAM одновременно строит карту и оценивает положение.

Входы: `/scan`, `/odom`, TF.

Выход: карта и `map → odom`.

---

## Локализация на готовой карте

<div class="grid"><div class="card"><h3>SLAM</h3>Карты ещё нет; строим и оцениваем.</div><div class="card"><h3>AMCL</h3>Карта есть; оцениваем положение.</div></div>

Локализация публикует `map → odom`, используя карту и текущий скан.

Не путайте режимы: SLAM строит, AMCL использует.

---

## Frame-ы навигации

```text
map
└── odom
    └── base_link
        ├── lidar_link
        └── camera_link
```

- `map → odom` — SLAM или AMCL;
- `odom → base_link` — одометрия;
- `base_link → сенсоры` — URDF.

Разрыв в цепочке ломает навигацию.

---

## Запуск `slam_toolbox`

```bash
ros2 launch gazebo_demo gazebo.launch.py
ros2 launch slam_toolbox online_async_launch.py \
  use_sim_time:=true
```

В RViz добавьте `Map` с topic `/map` и fixed frame `map`.

`use_sim_time` обязателен для симуляции.

---

## Движение и рост карты

```bash
ros2 topic pub --rate 5 /cmd_vel \
  geometry_msgs/msg/Twist \
  "{linear: {x: 0.15}, angular: {z: 0.0}}"
```

Двигайтесь медленно. Быстрый поворот ухудшает сопоставление.

Карта растёт там, куда попадает лидар.

---

## Проверка TF

```bash
ros2 run tf2_ros tf2_echo map base_link
ros2 run tf2_tools view_frames
```

Ожидаемо: `map → odom → base_link`.

Если `map → odom` нет, проверьте SLAM/AMCL.

Если `odom → base_link` нет, проверьте одометрию.

---

## Сохранение карты

```bash
ros2 run nav2_map_server map_saver_cli -f ~/my_map
ls -l ~/my_map.pgm ~/my_map.yaml
```

YAML содержит `resolution`, `origin`, `image`.

Эти файлы нужны для локализации и Nav2.

---

## Ошибки SLAM

| Симптом | Причина |
| --- | --- |
| Карта не растёт | Нет `/scan`/`/odom` |
| Карта пустая | Робот не двигался |
| `map → odom` нет | SLAM не запущен |
| Карта «плывёт» | Быстрое движение |
| Сохранение не работает | Нет `nav2_map_server` |

---

## Уровень 3: SLAM TIAGo

<div class="row"><div class="box"><code>/scan</code></div><div class="arrow">→</div><div class="box">SLAM</div><div class="arrow">→</div><div class="box"><code>/map</code></div><div class="arrow">→</div><div class="box">Nav2</div></div>

В TIAGo используются `slam_toolbox`, `amcl`, `pmb2_navigation`, `pal_maps`.

Тесты с остановкой SLAM — только в симуляции.

---

## Практика: построить карту

<div class="row"><div class="box">Gazebo</div><div class="arrow">→</div><div class="box">SLAM</div><div class="arrow">→</div><div class="box">движение</div><div class="arrow">→</div><div class="box"><code>map_saver</code></div></div>

Результат: карта построена, TF проверен, файлы сохранены.

Практика: [`practice-v2_19_nav2_slam_v1.md`](../2_practice/practice-v2_19_nav2_slam_v1.md)

---

## Источники

- [Nav2 SLAM tutorial](https://docs.nav2.org/tutorials/docs/navigation2_with_slam.html)
- [slam_toolbox](https://github.com/SteveMacenski/slam_toolbox)
- [AMCL](https://docs.nav2.org/configuration/packages/configuring-amcl.html)
- [Статья курса: nav2_bridge.md](../2_knowledge/nav2_bridge.md)
- [Статья курса: tf2.md](../2_knowledge/tf2.md)
- [Домашняя работа](../2_homework/homework-v2_19_nav2_slam_v1.md)
