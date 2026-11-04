# Демонстрация: tf2 и дерево координат

## Цель

Показать, как статические transform-ы связывают frame-ы, как читать дерево через `tf2_echo` и `view_frames` и что происходит при удалении промежуточной связи.

## Подготовка до занятия

1. Общий Dev Container уровня 2 открыт.
2. Пакет [`../2_code/tf2_demo/`](../2_code/tf2_demo/) собран:

```bash
cd ~/ros2_ws
colcon build --packages-select tf2_demo
source install/setup.bash
```

3. Проверены `ros2 launch`, `tf2_echo`, `view_frames`.
4. Для уровня 3 открыт TIAGo или подготовлен сохранённый вывод `view_frames` и `docs/tf_frames.md`.

## Контейнер

- Уровень 2: общий Dev Container `.devcontainer/` с ROS 2 Jazzy.
- Уровень 3: контейнер `3_Robot/TIAgo_humble/` с ROS 2 Humble.

## Контекст для студентов

> «Лидар сообщает расстояние, но не говорит, где он стоит на роботе. Сегодня мы свяжем системы координат и увидим, как из двух смещений получается положение датчика в мире».

## Что показать

### 1. Launch с двумя transform-ами

```bash
cd ~/ros2_ws
source install/setup.bash
ros2 launch tf2_demo tf2_demo.launch.py
```

Покажите в файле `launch/tf2_demo.launch.py` два вызова: `world → base_link` и `base_link → lidar_link`.

**Что сказать:** «Каждый static_transform_publisher добавляет одно ребро в дерево. Вместе они образуют цепочку».

### 2. Listener

Listener печатает:

```text
world -> lidar_link: x=1.20, y=2.00, z=0.10
```

**Что сказать:** «Listener не знает, как устроена цепочка. Он просит tf2 найти путь между frame-ами и возвращает результат».

### 3. `tf2_echo`

Во втором терминале:

```bash
ros2 run tf2_ros tf2_echo world lidar_link
ros2 run tf2_ros tf2_echo base_link lidar_link
```

**Что сказать:** «Первая команда показывает положение в world, вторая — относительно корпуса. Это разные вопросы к одному дереву».

### 4. `view_frames`

```bash
ros2 run tf2_tools view_frames
ls -l frames.pdf
```

Откройте PDF, если доступен просмотр. Покажите цепочку `world → base_link → lidar_link`.

**Что сказать:** «Дерево должно быть связным. Если ребра нет, tf2 не сможет вычислить transform».

### 5. Изменить смещение

Остановите launch, измените `base_to_lidar` на `(0.3, 0.0, 0.15)`, пересоберите и запустите снова. `tf2_echo world lidar_link` покажет `x=1.30, z=0.15`.

**Что сказать:** «Смещения складываются. Ошибка в одном ребре смещает все дочерние frame-ы».

### 6. Убрать transform

Закомментируйте `base_to_lidar`, пересоберите и запустите. `tf2_echo world lidar_link` не найдёт путь, listener выдаст предупреждение.

**Что сказать:** «Данные лидара остаются, но их нельзя поместить в world. Именно так ломается навигация при потере tf».

### 7. Уровень 3: TIAGo

Покажите `docs/tf_frames.md` и сохранённый `view_frames`. Найдите `map`, `odom`, `base_link`, `lidar_link`, `camera_link`, frame-ы руки.

**Что сказать:** «В TIAGo дерево больше, но принцип тот же: цепочка parent-child и стабильные имена».

## Ожидаемый результат

- Listener печатает сумму смещений.
- `tf2_echo` отвечает на разные вопросы о дереве.
- `view_frames` показывает связную цепочку.
- После удаления ребра transform не находится.
- Студент объясняет, почему навигация зависит от tf.

## Типичные проблемы

| Симптом | Причина | Исправление |
| --- | --- | --- |
| `tf2_echo` не находит frame | Опечатка или узел не запущен | Проверить `view_frames` |
| Listener молчит | Transform ещё не опубликован | Подождать или проверить launch |
| `frames.pdf` не создан | Нет `tf2_tools` или прав | Проверить пакет и каталог |
| Координаты не те | Перепутаны оси | Сверить аргументы |
| После правки нет эффекта | Пакет не пересобран | `colcon build`, `source` |

## План Б

- Если `view_frames` не работает, показать `tf2_echo` и текстовую схему дерева.
- Если GUI недоступен, PDF можно не открывать: достаточно списка frame-ов.
- Если TIAGo не запущен, разобрать `tf_frames.md` статически.
- Если launch не стартует, запустить `static_transform_publisher` вручную из CLI.

## Ссылки на материалы курса

- [`../2_knowledge/tf2.md`](../2_knowledge/tf2.md)
- [`../2_practice/practice-v2_15_tf2_v1.md`](../2_practice/practice-v2_15_tf2_v1.md)
- [`../2_homework/homework-v2_15_tf2_v1.md`](../2_homework/homework-v2_15_tf2_v1.md)
- [`../2_code/tf2_demo/`](../2_code/tf2_demo/)
- [ROS 2 Jazzy: tf2 tutorials](https://docs.ros.org/en/jazzy/Tutorials/Intermediate/Tf2/Tf2-Main.html)

## Связь с роботом

В TIAGo навигация использует `map → odom → base_link`, а сенсоры и рука крепятся к базе. Потеря одного transform-а ломает не только визуализацию, но и планирование. Студент видит, что дерево координат — инфраструктура, от которой зависит поведение робота.
