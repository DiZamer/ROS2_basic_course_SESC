# Практика-v2 21: интерфейсы MoveIt2

## Цель

Прочитать action `MoveGroup`, найти компоненты MoveIt2 и объяснить путь от цели манипулятора до траектории и исполнения.

## Предварительные требования

- Открыт общий Dev Container Jazzy с `ros-jazzy-moveit` (пересоберите контейнер после обновления Dockerfile).
- Доступны `moveit_msgs`, `ros2 action`, `ros2 interface`.
- Для уровня 3 открыт TIAGo Humble или подготовлен `manipulation.md`.

## Что получится

- понимание структуры `MoveGroup`;
- список MoveIt2-пакетов;
- схема `goal → planning → trajectory → controller`;
- объяснение, где planning, а где execution.

## Шаг 1. Проверить пакеты (5 минут)

```bash
ros2 pkg list | grep moveit
ros2 pkg list | grep moveit_msgs
```

Ожидаемо: пакеты MoveIt2 и сообщений доступны. Если их нет, пересоберите контейнер.

## Шаг 2. Прочитать action (10 минут)

```bash
ros2 interface show moveit_msgs/action/MoveGroup
```

Найдите goal, result и feedback. Обратите внимание, что goal содержит planning options и ограничения, а result — trajectory и статус.

Запишите в дневник:

- какие поля goal задают цель;
- какие поля result возвращают план;
- где находится status.

## Шаг 3. Найти компоненты (8 минут)

```bash
ros2 pkg list | grep moveit
ros2 node list | grep move_group
```

Если `move_group` не запущен, это нормально для статического анализа. В TIAGo он появляется после launch.

## Шаг 4. Разобрать planning scene (10 минут)

Прочитайте [`2_knowledge/moveit2_bridge.md`](../2_knowledge/moveit2_bridge.md). Запишите, что входит в planning scene:

- модель робота;
- препятствия;
- присоединённые объекты;
- ограничения.

Объясните, почему устаревшая сцена может привести к столкновению.

## Шаг 5. Связать с `ros2_control` (7 минут)

Прочитайте [`2_knowledge/ros2_control.md`](../2_knowledge/ros2_control.md). Заполните таблицу:

| Вопрос | MoveIt2 | ros2_control |
| --- | --- | --- |
| Кто строит план? | | |
| Кто исполняет? | | |
| Что нужно для работы? | | |

## Шаг 6. TIAGo (если доступен, 10 минут)

```bash
ros2 action list -t | grep -i move
ros2 node list | grep move_group
ros2 control list_controllers
```

Не отправляйте goal на реальный робот. В симуляции можно только читать интерфейсы, если нет отдельной инструкции.

## Проверка результата

- `MoveGroup` прочитан, goal/result объяснены.
- Пакеты MoveIt2 найдены.
- Planning scene описана.
- Различие planning/execution сформулировано.
- Нет команд движения на реальный робот.

## Вопросы студентам

1. Чем planning отличается от execution?
2. Зачем нужна planning scene?
3. Почему цель может быть недостижима?
4. Что произойдёт, если контроллер не активен?

## Типичные ошибки

| Симптом | Причина | Исправление |
| --- | --- | --- |
| `moveit_msgs` не найден | Пакет не установлен | Пересобрать контейнер |
| `MoveGroup` не найден | Другой тип action | Проверить `ros2 interface list` |
| `move_group` нет | MoveIt2 не запущен | Это нормально для анализа |
| План не строится | Цель вне зоны | Изменить цель |
| Траектория не исполняется | Контроллер не активен | Проверить `ros2 control` |

## Дополнительное задание

Найдите в `moveit_msgs` тип `PlanningScene` и перечислите его основные поля. Не отправляйте команды роботу.

## Ссылки

- [`2_knowledge/moveit2_bridge.md`](../2_knowledge/moveit2_bridge.md)
- [`2_knowledge/ros2_control.md`](../2_knowledge/ros2_control.md)
- [`3_Robot/TIAgo_humble/docs/manipulation.md`](../3_Robot/TIAgo_humble/docs/manipulation.md)
- [MoveIt2 Documentation](https://moveit.picknik.ai/main/index.html)
- [MoveGroup action](https://moveit.picknik.ai/main/doc/concepts/planning_scene_monitor.html)
