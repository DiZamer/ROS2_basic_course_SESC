# 2_homework/

## Назначение папки

Здесь лежат домашние задания к каждому занятию курса «Основы продвинутой робототехники».

Каждое задание — один шаг к собственной виртуальной модели робота: пакет, узел, сенсор, управление, навигация или манипуляция. К концу курса студент собирает собственного робота из этих шагов.

Домашние задания выполняются дома в devcontainer, без преподавателя и без оборудования компьютерного класса.

## Соглашение об именах

Текущее имя файла: `homework-v2_NN_<тема>_v1.md`, где `NN` — номер занятия (двузначный, `01`–`30`).

Примеры:

- `homework-v2_09_topic_v1.md` — ДЗ к занятию 9 «Topic, publisher, subscriber»;
- `homework-v2_17_urdf_rviz_v1.md` — ДЗ к занятию 17 «Simulation-first: URDF/rviz2».

Старые файлы `hw_NN_<тема>.md` для занятий 1–11 остаются архивом. Знания (`2_knowledge/`) остаются тематическими, без номера. Нумеруются только практики (`practice-v2_NN_*.md`), демонстрации (`demo_NN_*.md`) и домашние задания (`homework-v2_NN_*.md`).

## Правила домашних заданий

- Выполняется дома в devcontainer: ROS2 Jazzy для уровня 2, TIAGo в ROS2 Humble для уровня 3. ROS2 не устанавливается на хост.
- Одно задание на одно занятие.
- Задание ссылается на материалы занятия: лекцию, практику и кейс робота.
- В задании есть критерии готовности — по каким признакам оно считается выполненным.
- Задание ведёт к виртуальной модели робота: явно указан элемент модели, который добавляет студент.
- Задание рассчитано на самостоятельное выполнение между занятиями.

Структура одного задания — раздел «Шаблон домашнего задания» в [`CONTENT_TEMPLATES.md`](../CONTENT_TEMPLATES.md).

## Карта ДЗ на 30 занятий

| Занятие | Тема | Файл ДЗ | Что ДЗ добавляет в модель робота |
| --- | --- | --- | --- |
| 1 | Ubuntu и командная строка | [homework-v2_01](homework-v2_01_ubuntu_v1.md) | Подготовка окружения: терминал, навигация, SSH-ключи (основа, ещё не элемент модели) |
| 2 | Контейнеризация и Git: Docker, Dev Container, версионирование | [homework-v2_02](homework-v2_02_container_git_v1.md) | Рабочий devcontainer дома — среда, в которой дальше строится модель |
| 3 | Агентная инженерия с opencode | [homework-v2_03](homework-v2_03_opencode_v1.md) | Инструмент-ускоритель для работы над моделью (первый запрос) |
| 4 | Проект робота и URDF в RobotCAD | [homework-v2_04](homework-v2_04_robotcad_v1.md) | Первый набросок модели: платформа + колёса |
| 5 | Датчики: виртуальные и реальные сенсоры | [homework-v2_05](homework-v2_05_sensors_v1.md) | Список сенсоров модели: данные и частота |
| 6 | Что такое ROS2: архитектура, ROS Graph, middleware | [homework-v2_06](homework-v2_06_ros_architecture_v1.md) | Идея модели и перечень узлов с интерфейсами |
| 7 | Workspace, package и сборка через `colcon` | [homework-v2_07](homework-v2_07_workspace_v1.md) | Workspace и первый пакет модели |
| 8 | Node, Executor и callbacks | [homework-v2_08](homework-v2_08_node_v1.md) | Первый узел модели |
| 9 | Topic, publisher, subscriber и message types | [homework-v2_09](homework-v2_09_topic_v1.md) | Обмен данными: publisher/subscriber модели |
| 10 | Service и client | [homework-v2_10](homework-v2_10_service_v1.md) | Service-интерфейс модели |
| 11 | Action server и action client | [homework-v2_11](homework-v2_11_action_v1.md) | Action-интерфейс модели |
| 12 | Зачёт 1 (этап 1) | — | Зачётных ДЗ нет: подготовка и сдача наработок |
| 13 | Собственные интерфейсы: `.msg`, `.srv`, `.action` | [homework-v2_13](homework-v2_13_interfaces_v1.md) | Собственные `.msg`/`.srv`/`.action` модели |
| 14 | Parameters и launch | [homework-v2_14](homework-v2_14_parameters_launch_v1.md) | Параметры и launch-файл модели |
| 15 | tf2 и дерево координат | [homework-v2_15](homework-v2_15_tf2_v1.md) | tf-дерево модели |
| 16 | QoS и Lifecycle | [homework-v2_16](homework-v2_16_qos_lifecycle_v1.md) | QoS-настройки сенсоров модели |
| 17 | Simulation-first: URDF/Xacro и `rviz2` | [homework-v2_17](homework-v2_17_urdf_rviz_v1.md) | URDF/Xacro модели в `rviz2` |
| 18 | Simulation-first: Gazebo/Ignition и `ros2_control` | [homework-v2_18](homework-v2_18_gazebo_control_v1.md) | Симуляция модели и управление приводами |
| 19 | Мост к Nav2: карта, SLAM, локализация | [homework-v2_19](homework-v2_19_nav2_slam_v1.md) | Карта и SLAM для модели |
| 20 | Мост к Nav2: costmaps, planner, controller | [homework-v2_20](homework-v2_20_nav2_navigate_v1.md) | Навигация Nav2 для модели |
| 21 | Мост к MoveIt2 | [homework-v2_21](homework-v2_21_moveit2_v1.md) | Манипуляция модели через MoveIt2 |
| 22 | Восприятие и поведение: YOLO и LLM bridge | [homework-v2_22](homework-v2_22_yolo_llm_v1.md) | Восприятие и поведение модели |
| 23 | Мини-проект: связать узлы в систему | [homework-v2_23](homework-v2_23_mini_project_v1.md) | Сборка модели в единую систему |
| 24 | Зачёт 2 (этап 2) | [exam_02](../1_lecture/exam_02.md) | Зачётных ДЗ нет: демонстрация собственной модели |
| 25 | MentorPi M1: архитектура ровера | планируется: `homework-v2_25_mentorpi_architecture_v1.md` | Схема связи ровера с ROS2-средой |
| 26 | MentorPi M1: лидар, RGBD-камера, сбор данных | планируется: `homework-v2_26_mentorpi_sensors_v1.md` | Запись и разбор bag с данными ровера |
| 27 | MentorPi M1: навигация на реальном ровере | планируется: `homework-v2_27_mentorpi_navigation_v1.md` | Карта своей комнаты и маршрут |
| 28 | MaxArm: архитектура манипулятора | планируется: `homework-v2_28_maxarm_architecture_v1.md` | Описание интерфейсов управления MaxArm |
| 29 | MaxArm: камера распознавания, работа с объектами | планируется: `homework-v2_29_maxarm_vision_v1.md` | Сценарий «распознать и переместить» |
| 30 | Итоговое занятие: комплексная задача | планируется: `homework-v2_30_final_project_v1.md` | Итоговый отчёт и демонстрация |

Темы и порядок занятий — источник истины [`1_lecture/lectures_content.md`](../1_lecture/lectures_content.md). Строки «планируется» — целевые имена будущих файлов, а не ссылки: материалов занятий 24–30 пока нет. ДЗ занятий 25–30 относятся к предварительному плану этапа 3; имена могут уточняться при подготовке `3_Robot/MentorPi_M1/` и `3_Robot/MaxArm/`.

## Расширенные комплекты lecture-v2

Для занятий 1–11 и 13–23 подготовлен текущий комплект `homework-v2_NN_<тема>_v1.md`. Файлы `hw_01_*.md`–`hw_11_*.md` сохранены как архив прежней версии. Новые комплекты должны следовать схеме `homework-v2_NN_<тема>_v1.md`, пока в документации не зафиксировано иное.

| Занятие | Комплект lecture-v2 |
| --- | --- |
| 1 · Ubuntu и командная строка | [Домашняя работа](homework-v2_01_ubuntu_v1.md) |
| 2 · Контейнеризация и Git | [Домашняя работа](homework-v2_02_container_git_v1.md) |
| 3 · Агентная инженерия с OpenCode | [Домашняя работа](homework-v2_03_opencode_v1.md) |
| 4 · RobotCAD | [Домашняя работа](homework-v2_04_robotcad_v1.md) |
| 5 · Сенсоры | [Домашняя работа](homework-v2_05_sensors_v1.md) |
| 6 · Архитектура ROS 2 | [Домашняя работа](homework-v2_06_ros_architecture_v1.md) |
| 7 · Workspace и package | [Домашняя работа](homework-v2_07_workspace_v1.md) |
| 8 · Node и callbacks | [Домашняя работа](homework-v2_08_node_v1.md) |
| 9 · Topic и сообщения | [Домашняя работа](homework-v2_09_topic_v1.md) |
| 10 · Service | [Домашняя работа](homework-v2_10_service_v1.md) |
| 11 · Action | [Домашняя работа](homework-v2_11_action_v1.md) |
| 13 · Собственные интерфейсы | [Домашняя работа](homework-v2_13_interfaces_v1.md) |
| 14 · Parameters и launch | [Домашняя работа](homework-v2_14_parameters_launch_v1.md) |
| 15 · tf2 | [Домашняя работа](homework-v2_15_tf2_v1.md) |
| 16 · QoS и Lifecycle | [Домашняя работа](homework-v2_16_qos_lifecycle_v1.md) |
| 17 · URDF/Xacro и rviz2 | [Домашняя работа](homework-v2_17_urdf_rviz_v1.md) |
| 18 · Gazebo и ros2_control | [Домашняя работа](homework-v2_18_gazebo_control_v1.md) |
| 19 · Карта и SLAM | [Домашняя работа](homework-v2_19_nav2_slam_v1.md) |
| 20 · Nav2 и навигация | [Домашняя работа](homework-v2_20_nav2_navigate_v1.md) |
| 21 · MoveIt2 | [Домашняя работа](homework-v2_21_moveit2_v1.md) |
| 22 · YOLO и LLM bridge | [Домашняя работа](homework-v2_22_yolo_llm_v1.md) |
| 23 · Мини-проект | [Домашняя работа](homework-v2_23_mini_project_v1.md) |

## Ссылки

- Инструкция по домашней установке окружения: [`2_knowledge/home_setup.md`](../2_knowledge/home_setup.md).
- Шаблон домашнего задания: [`CONTENT_TEMPLATES.md`](../CONTENT_TEMPLATES.md).
- Календарь и темы курса: [`1_lecture/lectures_content.md`](../1_lecture/lectures_content.md).
