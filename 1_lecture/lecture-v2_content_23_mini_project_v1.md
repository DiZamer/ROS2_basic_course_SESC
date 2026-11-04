# Содержание занятия 23 · lecture-v2

## Паспорт и результат

Занятие 23 собирает изученные механизмы в одну систему: publisher, subscriber, service, action, parameters, launch и graph. Студент запускает мини-проект, проверяет связи и готовится к зачёту 2.

К концу занятия студент:

- объясняет архитектуру мини-проекта;
- запускает систему одной командой;
- проверяет topic, service и action через CLI;
- читает graph и объясняет роли узлов;
- меняет параметр и видит эффект;
- формулирует, как перенести схему на собственную модель.

Формат: уровень 1 — 40 минут; уровень 2 — 40 минут; уровень 3 — 40 минут; затем домашняя работа.

## Сценарий мини-проекта

Система состоит из четырёх узлов:

| Узел | Роль |
| --- | --- |
| `sensor_node` | публикует `/sensor_data` |
| `processor_node` | читает данные, вызывает service и action |
| `alarm_server` | обрабатывает `/alarm` |
| `task_server` | выполняет `/process_task` |

Сценарий: сенсор публикует значение, processor сравнивает его с порогом. Если значение выше порога, вызывается alarm и запускается длительная задача с feedback.

## Почему это мини-проект

Отдельные примеры показывали механизмы по одному. Здесь они работают вместе. Важно увидеть, что topic, service и action не заменяют друг друга, а дополняют.

**Аналогия:** небольшой производственный участок. Датчик измеряет, контроллер принимает решение, сигнализация сообщает, исполнитель выполняет длительную операцию.

## Архитектура

```text
sensor_node
   │ /sensor_data (topic)
   ▼
processor_node ── /alarm (service) ──► alarm_server
   │
   └── /process_task (action) ──────► task_server
```

Processor объединяет три роли: subscriber, service client и action client. Это удобно для демонстрации, но в большой системе роли лучше разделять.

## Параметры

`publish_rate`, `max_value` и `threshold` задаются через YAML. Launch может переопределить threshold. Это позволяет менять поведение без пересборки.

Для демонстрации можно установить `threshold:=0.0`, чтобы каждое значение превышало порог. Но это учебный режим, а не рекомендация для реального робота.

## Запуск

```bash
cd ~/ros2_ws
colcon build --packages-select mini_project
source install/setup.bash
ros2 launch mini_project system.launch.py threshold:=0.0
```

Ожидаемо: все четыре узла запущены, в логах видно данные, alarm и feedback.

## Проверка

```bash
ros2 node list
ros2 topic echo /sensor_data --once
ros2 service call /alarm std_srvs/srv/Trigger "{}"
ros2 action list -t
ros2 action send_goal /process_task example_interfaces/action/Fibonacci "{order: 8}" --feedback
```

Проверьте `/alarm` и `/process_task`. Cancel можно запросить через `Ctrl+C` в CLI.

## Уровень 3: TIAGo

Сопоставьте мини-проект с TIAGo: где sensors, где perception, где navigation, где manipulation. Найдите аналоги topic, service и action в большом графе.

Не изменяйте TIAGo. Задача — увидеть ту же архитектурную идею в крупной системе.

## Типичные ошибки

| Симптом | Причина | Исправление |
| --- | --- | --- |
| Processor ждёт service | alarm_server не запущен | Проверить launch |
| Нет action | task_server не запущен | Проверить launch |
| Нет данных | sensor_node не работает | Проверить topic |
| Threshold не применяется | Ошибка типа/имени | Проверить параметры |
| Graph пуст | Не тот domain/контейнер | Проверить окружение |

## Связи с материалами

- Практика: [`2_practice/practice-v2_23_mini_project_v1.md`](../2_practice/practice-v2_23_mini_project_v1.md).
- Демонстрация: [`1_demo/demo_23_mini_project.md`](../1_demo/demo_23_mini_project.md).
- Домашняя работа: [`2_homework/homework-v2_23_mini_project_v1.md`](../2_homework/homework-v2_23_mini_project_v1.md).
- Пример кода: [`2_code/mini_project/`](../2_code/mini_project/).
- Теория: [`2_knowledge/topics.md`](../2_knowledge/topics.md), [`2_knowledge/services.md`](../2_knowledge/services.md), [`2_knowledge/actions.md`](../2_knowledge/actions.md), [`2_knowledge/parameters.md`](../2_knowledge/parameters.md), [`2_knowledge/launch.md`](../2_knowledge/launch.md).
- Источники: [ROS 2 topics](https://docs.ros.org/en/jazzy/Concepts/Basic/About-Topics.html), [services](https://docs.ros.org/en/jazzy/Concepts/Basic/About-Services.html), [actions](https://docs.ros.org/en/jazzy/Concepts/Basic/About-Actions.html).
