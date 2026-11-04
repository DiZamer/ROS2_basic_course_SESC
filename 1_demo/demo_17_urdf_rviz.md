# Демонстрация: URDF/Xacro и rviz2

## Цель

Показать путь от Xacro до модели в `rviz2`: links, joints, TF и влияние параметров на геометрию. Студент видит, что URDF — контракт для инструментов, а не только картинка.

## Подготовка до занятия

1. Общий Dev Container уровня 2 открыт.
2. Пакет [`../2_code/urdf_demo/`](../2_code/urdf_demo/) собран:

```bash
cd ~/ros2_ws
colcon build --packages-select urdf_demo
source install/setup.bash
```

3. Проверены `xacro`, `robot_state_publisher`, `rviz2`.
4. Для уровня 3 открыт `3_Robot/TIAgo_humble/docs/robot_model.md` или контейнер TIAGo.

## Контейнер

- Уровень 2: общий Dev Container `.devcontainer/` с ROS 2 Jazzy.
- Уровень 3: контейнер `3_Robot/TIAgo_humble/` с ROS 2 Humble.

## Контекст для студентов

> «В CAD мы видели форму. Теперь превратим её в описание, которое понимают ROS 2-инструменты: links, joints, геометрия и инерция».

## Что показать

### 1. Xacro

Откройте `urdf/simple_robot.urdf.xacro`. Покажите `base_link`, макрос `wheel`, `lidar_joint` и `camera_joint`.

**Что сказать:** «Xacro позволяет не дублировать одинаковые колёса. Параметры задают размеры, макрос создаёт links и joints».

### 2. Запуск

```bash
ros2 launch urdf_demo display.launch.py
```

Ожидаемо: открывается `rviz2`, видна модель и TF. В терминале запущены `robot_state_publisher` и `joint_state_publisher`.

**Что сказать:** «`robot_state_publisher` читает `robot_description` и публикует transforms. `rviz2` только отображает то, что пришло».

### 3. TF

Во втором терминале:

```bash
ros2 run tf2_tools view_frames
ros2 run tf2_ros tf2_echo base_link lidar_link
ros2 run tf2_ros tf2_echo base_link left_wheel
```

Покажите дерево и смещения.

**Что сказать:** «Каждый joint стал ребром дерева. Fixed-связи не двигаются, continuous-колёса могут вращаться».

### 4. Изменить параметр

Остановите launch. Измените `wheel_radius` с `0.06` на `0.08`, пересоберите и запустите снова.

```bash
colcon build --packages-select urdf_demo
source install/setup.bash
ros2 launch urdf_demo display.launch.py
```

**Что сказать:** «Один параметр изменил геометрию двух колёс. Это сила Xacro».

### 5. Сломать joint

Замените `type="continuous"` на `type="fixed"` у левого колеса, пересоберите и запустите. В `rviz2` колесо больше не имеет степени свободы.

**Что сказать:** «Ошибка видна в модели и в TF. Если бы это был реальный робот, контроллер не смог бы вращать колесо».

### 6. Уровень 3: TIAGo

Покажите `robot_model.md` и структуру `tiago_description`: отдельные модули для базы, руки, головы. Найдите главный Xacro и одно включение.

**Что сказать:** «Масштаб больше, но принцип тот же: links, joints, Xacro и meshes. Модульность помогает поддерживать модель».

## Ожидаемый результат

- Модель видна в `rviz2`.
- `view_frames` показывает `base_link`, колёса, лидар и камеру.
- `tf2_echo` возвращает смещения.
- Изменение `wheel_radius` заметно в модели.
- После `fixed` колесо теряет подвижность.

## Типичные проблемы

| Симптом | Причина | Исправление |
| --- | --- | --- |
| Модель не видна | Нет `robot_description` | Проверить launch |
| Ошибка xacro | Опечатка в теге | Прочитать сообщение |
| Нет TF | Не запущен `robot_state_publisher` | Запустить узел |
| Старая модель | Пакет не пересобран | `colcon build`, `source` |
| Колёса не вращаются | `fixed` вместо `continuous` | Исправить joint |

## План Б

- Если `rviz2` не запускается, показать `tf2_echo` и `view_frames` без GUI.
- Если xacro не собирается, показать готовый `urdf_demo` и объяснить ошибку.
- Если TIAGo недоступен, разобрать `robot_model.md` статически.
- Если GUI недоступен, использовать `ros2 topic echo /robot_description`.

## Ссылки на материалы курса

- [`../2_knowledge/urdf_xacro.md`](../2_knowledge/urdf_xacro.md)
- [`../2_knowledge/simulation.md`](../2_knowledge/simulation.md)
- [`../2_practice/practice-v2_17_urdf_rviz_v1.md`](../2_practice/practice-v2_17_urdf_rviz_v1.md)
- [`../2_homework/homework-v2_17_urdf_rviz_v1.md`](../2_homework/homework-v2_17_urdf_rviz_v1.md)
- [`../2_code/urdf_demo/`](../2_code/urdf_demo/)

## Связь с роботом

В TIAGo `tiago_description` содержит модель базы, руки, головы и сенсоров. Эта модель используется навигацией, MoveIt2 и симуляцией. Ошибка в URDF проявляется не только в `rviz2`, но и в планировании и управлении.
