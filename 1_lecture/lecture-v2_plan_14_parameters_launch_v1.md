# Занятие 14 — план lecture-v2: Parameters и launch

Содержание: [`lecture-v2_content_14_parameters_launch_v1.md`](lecture-v2_content_14_parameters_launch_v1.md). Слайды: [`../1_slides/lecture-v2_slides_14_parameters_launch_v1.md`](../1_slides/lecture-v2_slides_14_parameters_launch_v1.md).

## Цель занятия

Студент объявляет параметры узла, передаёт их через YAML и CLI, создаёт launch-файл с аргументом и запускает несколько компонентов одной командой.

## Подготовка

- Общий Dev Container Jazzy открыт, workspace `~/ros2_ws` собран.
- Пакет [`../2_code/params_launch_demo/`](../2_code/params_launch_demo/) доступен или заранее собран.
- Проверены команды `ros2 param`, `ros2 launch`, `ros2 topic echo`.
- Для уровня 3 открыт контейнер TIAGo Humble либо подготовлен сохранённый вывод `ros2 param list` и launch-файлы.

## Тайминг 40+40+40

| Время | Уровень | Итог |
| --- | --- | --- |
| 0–40 | Лекция | Студент различает parameter и launch argument. |
| 40–80 | Практика | Talker запущен с YAML и аргументом запуска. |
| 80–120 | TIAGo | Студент читает параметры и launch подсистемы. |

## Уровень 1: лекция (0–40)

| Минуты | Блок | Содержание | Проверка |
| --- | --- | --- | --- |
| 0–5 | Проблема | Менять поведение без пересборки | Назвать настройку своей модели |
| 5–12 | Parameter | declare/get, тип, значение по умолчанию | Объяснить, почему параметр не виден |
| 12–19 | YAML | Секция `ros__parameters`, имя узла | Сопоставить ключ и node name |
| 19–26 | CLI | list/get/set/dump, динамическое изменение | Предсказать эффект `param set` |
| 26–34 | Launch | `Node`, `LaunchDescription`, аргументы | Показать путь запуска |
| 34–40 | Связка | YAML + launch + CLI, `--show-args` | Объяснить приоритет значений |

Ключевой акцент: parameter меняет значение, launch описывает состав и порядок запуска. Это разные уровни конфигурации.

## Уровень 2: практика (40–80)

Инструкция: [`../2_practice/practice-v2_14_parameters_launch_v1.md`](../2_practice/practice-v2_14_parameters_launch_v1.md).

| Время | Действие | Проверка |
| --- | --- | --- |
| 40–45 | Создать `param_demo_pkg` генератором | Пакет в `src/` |
| 45–55 | Добавить узел с `publish_rate` и `message_prefix` | Параметры объявлены |
| 55–62 | Создать YAML и launch-файл | Файлы лежат в `config/` и `launch/` |
| 62–69 | Собрать и подключить overlay | `colcon build` успешен |
| 69–75 | Запустить с аргументом и проверить `param` | Значения видны в CLI |
| 75–80 | Изменить параметр на лету | `topic echo` показывает эффект |

## Уровень 3: TIAGo (80–120)

| Время | Действие | Проверяемая идея |
| --- | --- | --- |
| 80–88 | Найти параметры работающего узла | `ros2 param list` и `get` |
| 88–98 | Сопоставить параметр с YAML-конфигом | Конфигурация отделена от кода |
| 98–106 | Показать launch-файл `tiago_bringup` | Один launch поднимает подсистемы |
| 106–114 | Обсудить аргументы `navigation:=True`, `moveit:=True` | Флаги меняют состав запуска |
| 114–120 | Сформулировать безопасный тест | Изменять только параметр в симуляции |

Не менять параметры навигации на реальном роботе. Не запускать повторную сборку TIAGo в рамках занятия.

## План Б

- Если `ros2 launch` не находит пакет, проверить `source` и `data_files` в `setup.py`.
- Если параметр не применяется, проверить имя узла и тип значения.
- Если TIAGo недоступен, разобрать YAML и launch-файлы статически.

## Домашняя работа

[`../2_homework/homework-v2_14_parameters_launch_v1.md`](../2_homework/homework-v2_14_parameters_launch_v1.md): студент добавляет параметры и launch в `my_robot_core`, запускает два узла и проверяет значения через CLI.

Материалы: [`../1_demo/demo_14_parameters_launch.md`](../1_demo/demo_14_parameters_launch.md), [`../2_knowledge/parameters.md`](../2_knowledge/parameters.md), [`../2_knowledge/launch.md`](../2_knowledge/launch.md), [`../2_code/params_launch_demo/`](../2_code/params_launch_demo/).
