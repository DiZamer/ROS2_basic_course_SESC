# Демонстрация: MoveIt2

## Цель

Показать, как MoveIt2 описывает цель, строит план и передаёт траекторию контроллерам. Студент видит разницу между planning и execution.

## Подготовка до занятия

1. Общий Dev Container Jazzy открыт; установлен `ros-jazzy-moveit`.
2. Проверены `ros2 interface show moveit_msgs/action/MoveGroup`, `ros2 pkg list | grep moveit`.
3. Для уровня 3 открыт TIAGo Humble или подготовлен `manipulation.md`.
4. Если доступен MoveIt2 demo, проверьте запуск заранее; иначе используйте статический разбор.

## Контейнер

- Уровень 2: общий Dev Container `.devcontainer/` с ROS 2 Jazzy.
- Уровень 3: контейнер `3_Robot/TIAgo_humble/` с MoveIt2 Humble.

## Контекст для студентов

> «Рука имеет несколько суставов и ограничений. MoveIt2 проверяет достижимость и столкновения, а контроллеры исполняют траекторию».

## Что показать

### 1. Пакеты MoveIt2

```bash
ros2 pkg list | grep moveit
```

Покажите `moveit_msgs`, `moveit_core`, `moveit_ros_planning`.

**Что сказать:** «MoveIt2 — не один узел, а стек пакетов».

### 2. Action `MoveGroup`

```bash
ros2 interface show moveit_msgs/action/MoveGroup
```

Покажите goal, result и feedback.

**Что сказать:** «Goal содержит цель и ограничения, result — траекторию и статус. Это контракт между клиентом и `move_group`».

### 3. Planning scene

Откройте `moveit2_bridge.md` и покажите, что входит в сцену: модель, препятствия, объекты, ограничения.

**Что сказать:** «Если сцена устарела, планировщик может не увидеть препятствие».

### 4. Planning и execution

```bash
ros2 node list | grep move_group
ros2 control list_controllers
```

Если `move_group` запущен, покажите его. Если нет, объясните, что это planning node TIAGo.

**Что сказать:** «MoveIt2 строит план. Контроллеры `ros2_control` исполняют его. Ошибка на одном уровне не равна ошибке на другом».

### 5. Цель вне зоны

В TIAGo или MoveIt2 demo задайте недостижимую цель. Планировщик должен отказать, а робот — не двигаться.

**Что сказать:** «Отказ планировщика — правильное поведение. Он не должен ломать робота».

### 6. Контроллер

Если доступен TIAGo, проверьте `ros2 control list_controllers`. Не деактивируйте контроллеры в общей сессии.

**Что сказать:** «Без активного контроллера траектория не исполнится, даже если план построен».

## Ожидаемый результат

- Пакеты MoveIt2 найдены.
- `MoveGroup` разобран.
- Planning scene описана.
- Различие planning/execution объяснено.
- Студент знает, где искать `move_group` и контроллеры.

## Типичные проблемы

| Симптом | Причина | Исправление |
| --- | --- | --- |
| MoveIt2 не найден | Пакет не установлен | Пересобрать контейнер |
| `move_group` нет | MoveIt2 не запущен | Статический разбор |
| План не строится | Цель вне зоны | Изменить цель |
| Нет контроллера | Не активен | Проверить `ros2 control` |
| GUI недоступен | Нет дисплея | CLI и документация |

## План Б

- Если MoveIt2 demo не запускается, показать `MoveGroup` и схему.
- Если TIAGo недоступен, разобрать `manipulation.md`.
- Если GUI недоступен, использовать CLI.

## Ссылки на материалы курса

- [`../2_knowledge/moveit2_bridge.md`](../2_knowledge/moveit2_bridge.md)
- [`../2_knowledge/ros2_control.md`](../2_knowledge/ros2_control.md)
- [`../2_practice/practice-v2_21_moveit2_v1.md`](../2_practice/practice-v2_21_moveit2_v1.md)
- [`../2_homework/homework-v2_21_moveit2_v1.md`](../2_homework/homework-v2_21_moveit2_v1.md)
- [`../3_Robot/TIAgo_humble/docs/manipulation.md`](../3_Robot/TIAgo_humble/docs/manipulation.md)

## Связь с роботом

В TIAGo MoveIt2 планирует движение руки, а `ros2_control` исполняет траекторию. Понимание этой границы помогает не путать ошибку планирования с ошибкой контроллера.
