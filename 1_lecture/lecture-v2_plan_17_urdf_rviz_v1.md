# Занятие 17 — план lecture-v2: URDF/Xacro и rviz2

Содержание: [`lecture-v2_content_17_urdf_rviz_v1.md`](lecture-v2_content_17_urdf_rviz_v1.md). Слайды: [`../1_slides/lecture-v2_slides_17_urdf_rviz_v1.md`](../1_slides/lecture-v2_slides_17_urdf_rviz_v1.md).

## Цель занятия

Студент описывает модель через URDF/Xacro, запускает `robot_state_publisher` и `rviz2`, проверяет links, joints и TF.

## Подготовка

- Общий Dev Container Jazzy открыт; доступны `robot_state_publisher`, `joint_state_publisher`, `rviz2`, `xacro`.
- Пакет [`../2_code/urdf_demo/`](../2_code/urdf_demo/) доступен или собран.
- Проверены команды `ros2 launch`, `ros2 run tf2_tools view_frames`.
- Для уровня 3 открыт TIAGo Humble или подготовлен `robot_model.md`.

## Тайминг 40+40+40

| Время | Уровень | Итог |
| --- | --- | --- |
| 0–40 | Лекция | Студент читает link/joint и понимает simulation-first. |
| 40–80 | Практика | Модель собрана и видна в rviz2. |
| 80–120 | TIAGo | Студент находит модули `tiago_description`. |

## Уровень 1: лекция (0–40)

| Минуты | Блок | Содержание | Проверка |
| --- | --- | --- | --- |
| 0–5 | Simulation-first | Проверка до реального робота | Зачем симулятор |
| 5–12 | Link | Жёсткая часть и её frame | Назвать link колёс |
| 12–19 | Joint | Parent/child, тип, ось | Выбрать тип для колеса |
| 19–26 | Геометрия | visual, collision, inertial | Различить три блока |
| 26–33 | Xacro | Параметры и макросы | Найти дублирование |
| 33–40 | Запуск | robot_state_publisher, rviz2 | Понять поток данных |

Ключевой акцент: URDF — контракт для инструментов, а не только для визуализации.

## Уровень 2: практика (40–80)

Инструкция: [`../2_practice/practice-v2_17_urdf_rviz_v1.md`](../2_practice/practice-v2_17_urdf_rviz_v1.md).

| Время | Действие | Проверка |
| --- | --- | --- |
| 40–45 | Скопировать `urdf_demo` | Пакет в workspace |
| 45–52 | Изучить xacro | Найдены links и joints |
| 52–60 | Собрать и запустить | Модель видна |
| 60–68 | Проверить TF | `view_frames` |
| 68–75 | Изменить размер колеса | Модель обновилась |
| 75–80 | Сломать joint | Ошибка видна и объяснена |

## Уровень 3: TIAGo (80–120)

| Время | Действие | Проверяемая идея |
| --- | --- | --- |
| 80–88 | Открыть `tiago_description` | Модульность описания |
| 88–98 | Найти главный xacro | Включение подмодулей |
| 98–106 | Проследить один link | Связь с meshes |
| 106–114 | Сравнить с учебной моделью | Те же понятия, больше масштаб |
| 114–120 | Сформулировать вывод | Модель — вход для симуляции |

Не пересобирать TIAGo и не изменять исходники PAL.

## План Б

- Если rviz2 не запускается, проверить GUI и использовать `view_frames`.
- Если xacro не собирается, прочитать сообщение и показать готовый `urdf_demo`.
- Если TIAGo недоступен, разобрать `robot_model.md` статически.

## Домашняя работа

[`../2_homework/homework-v2_17_urdf_rviz_v1.md`](../2_homework/homework-v2_17_urdf_rviz_v1.md): студент переносит модель из RobotCAD в URDF/Xacro, запускает её в rviz2 и проверяет TF.

Материалы: [`../1_demo/demo_17_urdf_rviz.md`](../1_demo/demo_17_urdf_rviz.md), [`../2_knowledge/urdf_xacro.md`](../2_knowledge/urdf_xacro.md), [`../2_code/urdf_demo/`](../2_code/urdf_demo/), [`../3_Robot/TIAgo_humble/docs/robot_model.md`](../3_Robot/TIAgo_humble/docs/robot_model.md).
