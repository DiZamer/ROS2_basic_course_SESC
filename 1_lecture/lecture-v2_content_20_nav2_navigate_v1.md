# Содержание занятия 20 · lecture-v2

## Паспорт и результат

Занятие 20 показывает, как Nav2 планирует путь и ведёт робота к цели. Студент запускает навигацию с готовой картой, отправляет goal через action `/navigate_to_pose`, наблюдает feedback и выполняет отмену.

К концу занятия студент:

- объясняет роль costmap, planner и controller;
- различает глобальный и локальный costmap;
- запускает Nav2 с картой и `use_sim_time`;
- задаёт начальную позу и отправляет goal;
- читает feedback и status;
- отменяет goal и понимает, что cancel не заменяет E-stop.

Формат: уровень 1 — 40 минут; уровень 2 — 40 минут; уровень 3 — 40 минут; затем домашняя работа.

## Зачем нужен Nav2

Карта и локализация отвечают на вопрос «где я и где стены». Nav2 отвечает на вопрос «как добраться до цели». Он строит маршрут, учитывает препятствия, управляет скоростью и сообщает прогресс.

Nav2 — не один узел, а набор компонентов: map server, AMCL, planner, controller, behavior server, BT navigator. Они обмениваются topics, services и actions.

**Аналогия:** поездка по городу. Карта показывает улицы, планировщик выбирает маршрут, водитель объезжает препятствия, а навигатор сообщает прогресс.

## Компоненты Nav2

| Компонент | Задача |
| --- | --- |
| Map server | отдаёт карту |
| AMCL | локализация на карте |
| Planner | глобальный путь |
| Controller | локальное движение |
| Behavior server | восстановление |
| BT navigator | сценарий поведения |

`/navigate_to_pose` — action, который принимает цель и возвращает feedback/result. Внутри BT navigator запускает planner и controller.

## Costmap

Costmap — сетка стоимости проезда. Глобальный costmap используется для планирования маршрута, локальный — для объезда препятствий. Слои добавляют препятствия из `/scan`, карты и других источников.

Высокая стоимость означает нежелательную клетку, низкая — свободную. Настройки inflation radius и robot radius влияют на то, насколько близко робот подходит к стене.

## Планирование и управление

Planner строит путь по глобальному costmap. Controller ведёт робота по этому пути, публикуя `/cmd_vel`. Если путь заблокирован, behavior server может выполнить восстановление.

Параметры controller влияют на скорость и плавность. Не меняйте их на реальном роботе без понимания. В симуляции можно экспериментировать.

## Запуск Nav2

```bash
ros2 launch gazebo_demo gazebo.launch.py
ros2 launch nav2_bringup bringup_launch.py \
  map:=$HOME/my_map.yaml use_sim_time:=true
```

`bringup_launch.py` запускает локализацию, planner, controller и BT navigator. Карта должна быть сохранена заранее.

## Начальная поза и goal

В RViz используйте `2D Pose Estimate`, чтобы задать начальное положение. Затем `Nav2 Goal` или CLI:

```bash
ros2 action send_goal /navigate_to_pose \
  nav2_msgs/action/NavigateToPose \
  "{pose: {header: {frame_id: map}, pose: {position: {x: 1.0, y: 0.0, z: 0.0}, orientation: {w: 1.0}}}}" \
  --feedback
```

Feedback показывает прогресс. `Ctrl+C` в CLI запрашивает cancel.

## Cancel и безопасность

Cancel — запрос серверу, а не мгновенная остановка привода. Server должен обработать отмену и вернуть статус. E-stop — отдельный механизм безопасности.

Не отправляйте goal реальному роботу в учебном упражнении. В симуляции проверьте карту, frame, начальную позу и процедуру остановки.

## Уровень 3: TIAGo

В TIAGo `/navigate_to_pose` используется Nav2. Студент находит action, проверяет тип и объясняет, какие компоненты участвуют в выполнении. Goal отправляется только в изолированной симуляции с инструктором.

## Типичные ошибки

| Симптом | Причина | Исправление |
| --- | --- | --- |
| Goal отклонён | Нет карты или локализации | Проверить `/map` и `map→odom` |
| Робот не едет | Нет controller или cmd_vel | Проверить Nav2 и topics |
| Путь не строится | Costmap пуст или goal вне карты | Проверить карту и цель |
| Робот «застревает» | Узкий проход или radius | Настроить costmap |
| Cancel не работает | Server не обрабатывает | Проверить реализацию |

## Связи с материалами

- Теория: [`2_knowledge/nav2_bridge.md`](../2_knowledge/nav2_bridge.md), [`2_knowledge/actions.md`](../2_knowledge/actions.md).
- Практика: [`2_practice/practice-v2_20_nav2_navigate_v1.md`](../2_practice/practice-v2_20_nav2_navigate_v1.md).
- Демонстрация: [`1_demo/demo_20_nav2_navigate.md`](../1_demo/demo_20_nav2_navigate.md).
- Домашняя работа: [`2_homework/homework-v2_20_nav2_navigate_v1.md`](../2_homework/homework-v2_20_nav2_navigate_v1.md).
- Пример симуляции: [`2_code/gazebo_demo/`](../2_code/gazebo_demo/).
- Документация TIAGo: [`3_Robot/TIAgo_humble/docs/navigation.md`](../3_Robot/TIAgo_humble/docs/navigation.md).
- Источники: [Nav2](https://docs.nav2.org/), [NavigateToPose](https://docs.nav2.org/commander_server/index.html).
