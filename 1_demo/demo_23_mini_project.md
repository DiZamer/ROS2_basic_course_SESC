# Демонстрация: мини-проект

## Цель

Показать систему из четырёх узлов, где topic, service, action и parameters работают вместе. Студент видит, как отдельные механизмы образуют приложение.

## Подготовка до занятия

1. Общий Dev Container Jazzy открыт.
2. Пакет [`../2_code/mini_project/`](../2_code/mini_project/) собран.
3. Проверены `ros2 launch`, `ros2 service call`, `ros2 action send_goal`.
4. Для уровня 3 подготовлен граф TIAGo или `tiago_architecture.md`.

## Контейнер

- Уровень 2: общий Dev Container `.devcontainer/`.
- Уровень 3: контейнер `3_Robot/TIAgo_humble/`.

## Контекст для студентов

> «Мы изучили topic, service и action по отдельности. Сегодня они работают в одной системе: датчик, обработчик, сигнализация и длительная задача».

## Что показать

### 1. Архитектура

```text
sensor_node → /sensor_data → processor_node
processor_node → /alarm → alarm_server
processor_node → /process_task → task_server
```

**Что сказать:** «Processor объединяет subscriber, service client и action client. Это удобно для демонстрации, но в большой системе роли разделяют».

### 2. Запуск

```bash
ros2 launch mini_project system.launch.py threshold:=0.0
```

Порог `0.0` используется только для демонстрации, чтобы alarm и task срабатывали.

**Что сказать:** «Одна команда запускает четыре узла и передаёт параметр».

### 3. Graph

```bash
ros2 node list
ros2 topic list -t
ros2 service list -t
ros2 action list -t
```

Покажите связи. Найдите `/sensor_data`, `/alarm`, `/process_task`.

**Что сказать:** «Graph показывает, кто с кем связан. Это карта системы, а не список файлов».

### 4. Service

```bash
ros2 service call /alarm std_srvs/srv/Trigger "{}"
```

Ожидаемо: `success: true`, сообщение о счётчике.

**Что сказать:** «Service возвращает короткий ответ. Это не поток данных».

### 5. Action

```bash
ros2 action send_goal /process_task \
  example_interfaces/action/Fibonacci "{order: 8}" --feedback
```

Покажите feedback и result. `Ctrl+C` запрашивает cancel.

**Что сказать:** «Action нужен для длительной задачи с прогрессом и отменой».

### 6. Параметр

Остановите launch и запустите с `threshold:=9.0`. Покажите, что alarm срабатывает реже.

**Что сказать:** «Параметр меняет поведение без пересборки кода».

### 7. Уровень 3: TIAGo

Покажите карту подсистем TIAGo: sensors, perception, navigation, mobile base. Сопоставьте topic/service/action.

**Что сказать:** «В большом роботе та же идея: независимые компоненты и явные интерфейсы».

## Ожидаемый результат

- Четыре узла запущены.
- Graph показывает связи.
- Service отвечает, action даёт feedback.
- Параметр меняет поведение.
- Студент объясняет роль каждого механизма.

## Типичные проблемы

| Симптом | Причина | Исправление |
| --- | --- | --- |
| Processor ждёт service | alarm_server не запущен | Проверить launch |
| Нет action | task_server не запущен | Проверить launch |
| Нет данных | sensor_node не работает | Проверить topic |
| Threshold не применяется | Ошибка типа/имени | Проверить параметры |
| Graph пуст | Не тот domain/контейнер | Проверить окружение |

## План Б

- Если launch не работает, запустить узлы по отдельности.
- Если graph пуст, проверить domain и контейнер.
- Если action не отвечает, проверить task_server.
- Если TIAGo недоступен, использовать схему и документацию.

## Ссылки на материалы курса

- [`../2_code/mini_project/`](../2_code/mini_project/)
- [`../2_practice/practice-v2_23_mini_project_v1.md`](../2_practice/practice-v2_23_mini_project_v1.md)
- [`../2_homework/homework-v2_23_mini_project_v1.md`](../2_homework/homework-v2_23_mini_project_v1.md)
- [`../2_knowledge/topics.md`](../2_knowledge/topics.md)
- [`../2_knowledge/services.md`](../2_knowledge/services.md)
- [`../2_knowledge/actions.md`](../2_knowledge/actions.md)

## Связь с роботом

Мини-проект показывает ту же архитектурную идею, что в TIAGo: независимые компоненты обмениваются данными через явные интерфейсы. На зачёте 2 студент демонстрирует свою систему и объясняет связи.
