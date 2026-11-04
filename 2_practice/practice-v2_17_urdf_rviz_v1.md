# Практика-v2 17: URDF/Xacro и rviz2

## Цель

Собрать пакет с URDF/Xacro, запустить модель в `rviz2`, проверить TF и увидеть, как изменение параметра Xacro меняет геометрию.

## Предварительные требования

- Открыт общий Dev Container уровня 2 с ROS 2 Jazzy.
- Доступны `robot_state_publisher`, `joint_state_publisher`, `rviz2`, `xacro`.
- Workspace `~/ros2_ws` существует.
- Пакет `urdf_demo` не занят.

## Что получится

- собранный пакет `urdf_demo`;
- модель с корпусом, двумя колёсами, лидаром и камерой;
- `rviz2` показывает RobotModel и TF;
- после изменения радиуса колеса модель обновляется.

## Шаг 1. Скопировать пример (3 минуты)

Из корня проекта:

```bash
cd /workspaces/ROS2_basic_course_SESC
cp -r 2_code/urdf_demo ~/ros2_ws/src/
cd ~/ros2_ws
colcon build --packages-select urdf_demo
source install/setup.bash
```

## Шаг 2. Изучить Xacro (8 минут)

Откройте `urdf/simple_robot.urdf.xacro`. Найдите:

- `link name="base_link"`;
- макрос `wheel` и два его вызова;
- `joint name="lidar_joint"` и `joint name="camera_joint"`.

Обратите внимание на `visual`, `collision` и `inertial` внутри link. Это разные представления одной детали.

## Шаг 3. Запустить модель (7 минут)

```bash
ros2 launch urdf_demo display.launch.py
```

Ожидаемо: открывается `rviz2`, видна модель и оси TF. В терминале нет ошибок xacro.

Если GUI недоступен, проверьте вывод `robot_state_publisher` и выполните:

```bash
ros2 topic echo /robot_description --once | head
```

## Шаг 4. Проверить TF (8 минут)

Во втором терминале:

```bash
cd ~/ros2_ws
source install/setup.bash
ros2 run tf2_tools view_frames
ros2 run tf2_ros tf2_echo base_link lidar_link
ros2 run tf2_ros tf2_echo base_link left_wheel
```

Ожидаемо: дерево содержит `base_link`, `left_wheel`, `right_wheel`, `lidar_link`, `camera_link`.

## Шаг 5. Изменить геометрию (8 минут)

Остановите launch. В Xacro измените:

```xml
<xacro:property name="wheel_radius" value="0.08"/>
```

Пересоберите и запустите снова:

```bash
colcon build --packages-select urdf_demo
source install/setup.bash
ros2 launch urdf_demo display.launch.py
```

Ожидаемо: колёса стали больше. Если модель не изменилась, проверьте, что launch использует установленный xacro, а не старую копию.

## Шаг 6. Сломать joint (6 минут)

Остановите launch. В одном из колёс замените `type="continuous"` на `type="fixed"`. Пересоберите и запустите.

Ожидаемо: колесо больше не имеет степени свободы; в `rviz2` оно не вращается вместе с joint. Верните `continuous`.

## Проверка результата

- `rviz2` показывает модель и TF.
- `view_frames` содержит ожидаемые frame-ы.
- `tf2_echo base_link lidar_link` возвращает смещение.
- Изменение `wheel_radius` видно в модели.
- После `fixed` колесо теряет вращение.

## Вопросы студентам

1. Чем `visual` отличается от `collision`?
2. Почему колесо — отдельный link, а не часть `base_link`?
3. Зачем нужен `robot_state_publisher`?
4. Почему изменение Xacro требует перезапуска launch?

## Типичные ошибки

| Симптом | Причина | Исправление |
| --- | --- | --- |
| Модель не видна | Нет `robot_description` | Проверить launch |
| Нет TF | Не запущен `robot_state_publisher` | Запустить узел |
| Ошибка xacro | Опечатка в макросе | Прочитать сообщение |
| Колёса не вращаются | `fixed` вместо `continuous` | Исправить тип joint |
| Старая геометрия | Не пересобран пакет | `colcon build`, `source` |

## Дополнительное задание

Добавьте в Xacro параметр `camera_height` и используйте его в `origin` камеры. Измените значение и проверьте, что модель обновляется. Не меняйте имена frame-ов без необходимости.

## Ссылки

- [`2_knowledge/urdf_xacro.md`](../2_knowledge/urdf_xacro.md)
- [`2_code/urdf_demo/`](../2_code/urdf_demo/)
- [ROS 2 Jazzy: URDF tutorials](https://docs.ros.org/en/jazzy/Tutorials/Intermediate/URDF/URDF-Main.html)
- [ROS 2 Jazzy: Using Xacro](https://docs.ros.org/en/jazzy/Tutorials/Intermediate/URDF/Using-Xacro-to-Clean-Up-a-URDF-File.html)
