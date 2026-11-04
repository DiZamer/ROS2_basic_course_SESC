# Практика-v2 15: tf2 и дерево координат

## Цель

Запустить статические transform-ы `world → base_link → lidar_link`, прочитать дерево через `tf2_echo` и `view_frames`, изменить смещение лидара и увидеть обновлённое преобразование.

## Предварительные требования

- Открыт общий Dev Container уровня 2 с ROS 2 Jazzy.
- Доступны `tf2_ros`, `tf2_tools`, `colcon`.
- Workspace `~/ros2_ws` существует.
- Пакет `tf2_demo` не занят в `~/ros2_ws/src`.

## Что получится

- собранный пакет `tf2_demo`;
- дерево из трёх frame-ов: `world`, `base_link`, `lidar_link`;
- listener печатает координаты лидара в world;
- после изменения смещения `tf2_echo` показывает новое значение.

## Шаг 1. Скопировать пример (3 минуты)

Из корня проекта:

```bash
cd /workspaces/ROS2_basic_course_SESC
cp -r 2_code/tf2_demo ~/ros2_ws/src/
cd ~/ros2_ws/src/tf2_demo
find . -maxdepth 2 -type f | sort
```

Если путь проекта другой, используйте фактический корень, где лежит `2_code/`.

## Шаг 2. Изучить launch и listener (7 минут)

Откройте `launch/tf2_demo.launch.py`. Найдите два вызова `static_transform_publisher`:

- `world → base_link`, смещение `(1.0, 2.0, 0.0)`;
- `base_link → lidar_link`, смещение `(0.2, 0.0, 0.1)`.

Откройте `tf2_demo/frame_listener.py`. Listener создаёт `Buffer` и `TransformListener`, затем раз в секунду вызывает `lookup_transform('world', 'lidar_link')`.

## Шаг 3. Собрать (5 минут)

```bash
cd ~/ros2_ws
colcon build --packages-select tf2_demo
source install/setup.bash
```

## Шаг 4. Запустить (5 минут)

Терминал 1:

```bash
cd ~/ros2_ws
source install/setup.bash
ros2 launch tf2_demo tf2_demo.launch.py
```

Ожидаемый результат: listener печатает `world -> lidar_link: x=1.20, y=2.00, z=0.10`. Это сумма двух transforms.

## Шаг 5. Проверить дерево (8 минут)

Терминал 2:

```bash
cd ~/ros2_ws
source install/setup.bash
ros2 run tf2_ros tf2_echo world lidar_link
ros2 run tf2_ros tf2_echo base_link lidar_link
ros2 run tf2_tools view_frames
```

`tf2_echo` печатает translation и rotation. `view_frames` создаёт `frames.pdf` в текущем каталоге; откройте его, если доступен просмотр PDF.

Остановите `tf2_echo` через `Ctrl+C`, когда увидите несколько обновлений.

## Шаг 6. Изменить смещение (8 минут)

Остановите launch (`Ctrl+C`). В `launch/tf2_demo.launch.py` измените смещение лидара:

```python
_static_transform('base_to_lidar', 0.3, 0.0, 0.15,
                  'base_link', 'lidar_link'),
```

Пересоберите и запустите снова:

```bash
cd ~/ros2_ws
colcon build --packages-select tf2_demo
source install/setup.bash
ros2 launch tf2_demo tf2_demo.launch.py
```

Во втором терминале:

```bash
ros2 run tf2_ros tf2_echo world lidar_link
```

Ожидаемо: `x=1.30`, `y=2.00`, `z=0.15`. Смещения складываются по цепочке.

## Шаг 7. Убрать transform (4 минуты)

Остановите launch. Закомментируйте второй `_static_transform` и запустите снова. Выполните:

```bash
ros2 run tf2_ros tf2_echo world lidar_link
```

Ожидаемо: transform не найден, listener предупреждает об отсутствии связи. Верните строку обратно.

## Проверка результата

- `tf2_echo world lidar_link` показывает сумму смещений.
- `view_frames` содержит цепочку `world → base_link → lidar_link`.
- После изменения смещения значение меняется.
- После удаления промежуточного transform-а связь теряется.

## Вопросы студентам

1. Чем frame отличается от transform?
2. Почему смещения складываются, а не заменяют друг друга?
3. Что произойдёт, если переименовать `base_link` только в одном месте?
4. Почему для крепления лидара достаточно static transform?

## Типичные ошибки

| Симптом | Причина | Исправление |
| --- | --- | --- |
| `tf2_echo` не находит frame | Опечатка или узел не запущен | Проверить `view_frames` |
| Координаты не те | Неверные оси или смещение | Сверить аргументы transform |
| `frames.pdf` не создан | Нет прав или `tf2_tools` | Запустить из доступного каталога |
| Listener молчит | Transform ещё не опубликован | Подождать и проверить launch |
| После правки ничего не изменилось | Пакет не пересобран | `colcon build`, `source` |

## Дополнительное задание

Добавьте `base_link → camera_link` со смещением `(0.1, 0.0, 0.2)`. Проверьте `tf2_echo world camera_link`. Не меняйте имена существующих frame-ов без необходимости.

## Ссылки

- [`2_knowledge/tf2.md`](../2_knowledge/tf2.md)
- [`2_code/tf2_demo/`](../2_code/tf2_demo/)
- [ROS 2 Jazzy: tf2 tutorials](https://docs.ros.org/en/jazzy/Tutorials/Intermediate/Tf2/Tf2-Main.html)
- [tf2_ros static_transform_publisher](https://docs.ros.org/en/jazzy/p/tf2_ros/)
