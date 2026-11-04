# Архитектура ROS2

## Коротко

ROS2 — среда, в которой отдельные программы робота обмениваются сообщениями. Без ROS2 каждый раз пишем свой протокол, сериализацию и обнаружение узлов. С ROS2 — только бизнес-логику робота.

> *Официальное определение*: «ROS (Robot Operating System) — это набор программных библиотек и инструментов для создания робототехнических приложений.» — [ROS](https://docs.ros.org/en/jazzy/)

## Что такое ROS2

ROS2 — это middleware (промежуточный слой) для робототехнических приложений.

ROS 2 — не библиотека вроде OpenCV и не операционная система. В связке с выбранным middleware он предоставляет стандартные механизмы обмена и инструменты построения приложений:
- ROS API для публикации/подписки и вызова service/action;
- использование RMW и DDS/RTPS для discovery и доставки сообщений;
- настройки QoS для обмена.

`tf2` (координатные преобразования) и `launch` (запуск компонентов) — отдельные части экосистемы ROS 2, а не функции DDS/RMW.

## Зачем нужно

Робот — это десятки независимых программ: драйвер камеры, лидара, моторов, навигация, детектор объектов, планировщик движений руки. Без middleware нужно каждый раз писать:
- свой протокол передачи данных;
- свой механизм обнаружения (кто в сети?);
- свою сериализацию структур данных;
- свое логирование и мониторинг.

ROS2 дает готовые решения для всего этого.

## Аналогия

ROS2 — **городская инфраструктура**: дороги, почта, адреса, светофоры. Программы робота — жители города. Жители пользуются готовой инфраструктурой, а не строят дороги и почту заново для каждой поездки.

- Дороги = DDS (транспорт сообщений)
- Почта = RMW (адаптер к конкретной службе доставки)
- Адреса = Topics (именованные каналы)
- Светофоры = QoS (правила движения)

## Как устроен ROS2: ROS Graph

### Node — программа робота

Node — выполняемый компонент, который решает одну задачу. Примеры:
- `camera_node` — читает камеру и публикует изображения;
- `motor_controller` — принимает команды скорости и управляет моторами;
- `navigator` — строит маршрут и едет к цели.

### ROS Graph — карта связей

Во время работы ROS2-системы узлы и связи между ними образуют **ROS Graph** — динамическую карту: кто с кем общается, через какие каналы, с какими типами данных.

```mermaid
flowchart LR
    A[Node: camera_node] -->|publishes Image| T((/camera/image_raw))
    T -->|subscribes Image| B[Node: detector_node]
    B -->|publishes Detection2DArray| D((/detections))
    D -->|subscribes| P[Node: planner_node]
    P -->|publishes Twist| V((/cmd_vel))
    V -->|subscribes| M[Node: motor_controller]
```

Граф можно увидеть глазами: `rqt_graph` рисует узлы и связи, `ros2 node list` — список узлов, `ros2 topic list` — список каналов.

### Executor — кто вызывает callbacks

Node сам не «крутит» бесконечный цикл. Вызовом обработчиков управляет **Executor** — компонент, который решает, какой callback вызвать и когда.

- **Callback** — функция, которую ROS2 вызывает при событии: пришло сообщение, сработал таймер, вернулся ответ сервиса.
- **Executor** опрашивает очереди событий узла и по очереди вызывает нужные callbacks.

Студент пишет только бизнес-логику в callbacks, а порядок их вызова берёт на себя Executor. Подробно Executor разбирается в занятии 8 — [`nodes.md`](nodes.md).

### Три способа связи

| Механизм    | Когда использовать                       | Аналогия            | Пример в роботе                          |
| ----------- | ---------------------------------------- | ------------------- | ---------------------------------------- |
| **Topic**   | Поток данных, много получателей          | Telegram-канал      | `/scan`, `/cmd_vel`, `/camera/image_raw` |
| **Service** | Короткий запрос-ответ, точка-точка       | Звонок в справочную | `/emergency_stop`, запрос статуса        |
| **Action**  | Длительная задача с прогрессом и отменой | Доставка пиццы      | `/navigate_to_pose`, движение руки       |

## Middleware: как сообщение доходит до адресата

Когда вы пишете `publisher.publish(msg)`, ROS2 не отправляет данные напрямую. Работает цепочка middleware:

```mermaid
flowchart LR
    subgraph NodeA["Узел A (Publisher)"]
        P[publisher.publish]
    end
    subgraph ROS2["ROS2 API"]
        RMW[RMW: rmw_fastrtps_cpp]
    end
    subgraph DDS["DDS (Fast DDS / Cyclone DDS)"]
        SER[сериализация]
        DIS[discovery]
        QOS[QoS-контроль]
    end
    subgraph NET["Сеть"]
        UDP[UDP multicast / unicast]
    end
    subgraph DDS2["DDS (Fast DDS / Cyclone DDS)"]
        DES[десериализация]
        DQ2[QoS-проверка]
    end
    subgraph ROS2b["ROS2 API"]
        RMW2[RMW]
    end
    subgraph NodeB["Узел B (Subscriber)"]
        CB[callback срабатывает]
    end
    P --> RMW
    RMW --> SER
    SER --> QOS
    QOS --> UDP
    UDP --> DES
    DES --> DQ2
    DQ2 --> RMW2
    RMW2 --> CB
```

По шагам:

1. **Вы вызываете** `publisher.publish(msg)`.
2. **RMW** (ROS Middleware Wrapper) — тонкий слой, который переводит ROS2-команды в вызовы конкретного DDS. Это адаптер: `rmw_fastrtps_cpp` для Fast DDS, `rmw_cyclonedds_cpp` для Cyclone DDS.
3. **DDS** (Data Distribution Service) — протокол, который реально передает данные по сети: сериализует сообщение, проверяет QoS, отправляет через UDP.
4. **Сеть** — сообщение идет по UDP (multicast для обнаружения, unicast для данных).
5. **На стороне получателя** DDS десериализует сообщение, RMW передает его в ROS2 API, и срабатывает ваш callback.

### DDS — служба доставки

DDS берет на себя:
- **сериализацию** — превращает структуру в последовательность байт;
- **QoS** — надежная или быстрая доставка, хранение истории;
- **discovery** — автоматическое обнаружение узлов в сети.

Подробнее: [DDS: протокол, транспорт и выбор реализации](dds_protocol.md) — таблица сравнения Fast DDS, Cyclone DDS, Connext DDS, GurumDDS, Zenoh.

### RMW — выбор службы доставки

RMW позволяет сменить реализацию DDS без изменения кода узлов. Достаточно установить переменную окружения:

```bash
export RMW_IMPLEMENTATION=rmw_cyclonedds_cpp
```

**Важно**: ROS2 Jazzy по умолчанию использует Fast DDS (`rmw_fastrtps_cpp`). Этого достаточно для учебных задач.

Подробнее: [RMW: ROS Middleware Wrapper](rmw.md).

### Discovery — автоматическое знакомство

Когда вы запускаете `ros2 run my_pkg my_node`, новый узел через DDS объявляет о себе в сети. Все остальные узлы узнают:
- имя узла;
- какие topics он публикует и на какие подписан;
- какие services и actions предоставляет.

Discovery работает автоматически — никакой ручной настройки сети не требуется.

Подробнее: [Discovery: автоматическое обнаружение узлов](discovery.md) — SPDP, EDP, Discovery Server, проблема >100 participants.

Один физический сегмент сети можно разбить на изолированные группы через **`ROS_DOMAIN_ID`** (число 0–101). Узлы из разных доменов не видят друг друга — так несколько роботов не мешают друг другу в одной сети. Подробнее: [Обмен данными между несколькими роботами](robots_communication.md).

## Подсистемы робота

Крупный робот (как TIAGo) делится на подсистемы — каждая со своей зоной ответственности и четкими интерфейсами:

```mermaid
flowchart TB
    subgraph Sim["Simulation"]
        GZ[Gazebo: мир и физика]
        LIDAR[LiDAR /scan]
        CAM[camera /image_raw]
        IMU[IMU /imu/data]
    end
    subgraph Base["Mobile Base"]
        MOTORS[motor_controller]
        ODOM[/odom/]
        CMD[/cmd_vel/]
    end
    subgraph Nav["Navigation"]
        SLAM[slam_toolbox]
        PLANNER[planner_server]
        CTRL[controller_server]
        N2P[/navigate_to_pose/]
    end
    subgraph Manip["Manipulation"]
        MOVE[move_group]
        ARM[arm_controller]
    end
    subgraph Perc["Perception"]
        YOLO[yolo_node]
        DET[/detections/]
    end
    subgraph AI["LLM Bridge"]
        LLM[llm_bridge]
        BT[behavior_tree]
    end
    subgraph Safe["Safety"]
        ESTOP[/emergency_stop/]
        WATCH[watchdog]
    end
    GZ --> LIDAR
    GZ --> CAM
    GZ --> IMU
    LIDAR --> SLAM
    ODOM --> SLAM
    CAM --> YOLO
    YOLO --> DET
    DET --> WATCH
    SLAM --> PLANNER
    PLANNER --> CTRL
    CTRL --> CMD
    CMD --> MOTORS
    MOTORS --> ODOM
    LLM --> BT
    BT --> N2P
    BT --> MOVE
    ESTOP -.-> MOTORS
    ESTOP -.-> MOVE
```

### Подсистема — это группа узлов с общими интерфейсами

| Подсистема | Входные данные | Выходные данные | Главный интерфейс |
| --- | --- | --- | --- |
| Simulation | Модель мира (Gazebo) | `/scan`, `/camera/image_raw`, `/imu/data` | Topics |
| Mobile Base | `/cmd_vel` | `/odom` | Topics |
| Navigation | `/scan`, `/odom`, `/tf`, карта | `/cmd_vel` | Action `/navigate_to_pose` |
| Manipulation | Joint states, планирование | Траектория | Action |
| Perception | `/camera/image_raw`, `/scan` | `/detections` | Topic |
| LLM Bridge | Голосовая/текстовая команда | Goal для Nav2/MoveIt2 | Action |
| Safety | `/battery_state`, `/detections` | `/emergency_stop` | Service |

**Ключевая идея**: подсистемы общаются через стандартные ROS2-интерфейсы. Внутренности подсистемы можно менять независимо, если интерфейс не меняется.

Подробнее: [Архитектурные подсистемы робота](subsystem.md) — как проектировать границы, namespace и lifecycle подсистем.

## Команды

Минимальный набор для проверки архитектуры (выполняется в контейнере уровня 2):

```bash
ros2 doctor --report          # полный отчёт: RMW, discovery, сеть, часы
printenv RMW_IMPLEMENTATION   # какой RMW выбран (пусто = Fast DDS по умолчанию)
ros2 run demo_nodes_cpp talker &   # поднять узел-источник сообщений
ros2 node list                # список узлов в текущем домене
ros2 topic list               # список тем
rqt_graph                     # визуальный граф связей (нужен графический интерфейс)
export ROS_DOMAIN_ID=1        # перейти в другой домен (изоляция графа)
```

Полный разбор команд с ожидаемым результатом — в практике [`../2_practice/06_ros_architecture.md`](../2_practice/06_ros_architecture.md).

## Среда запуска

ROS2 не устанавливается на хост. Вся работа — внутри контейнера с ROS2 Jazzy и Ubuntu 24.04. Это гарантирует одинаковое окружение у всех студентов: в компьютерном классе и дома (Dev Container уровня 2).

## Привязка к трем уровням

- **Уровень 1 (лекция)**: преподаватель показывает схему ROS Graph и путь сообщения через middleware, объясняет разницу topic/service/action.
- **Уровень 2 (практика)**: [`../2_practice/06_ros_architecture.md`](../2_practice/06_ros_architecture.md) — проверить `ros2 doctor --report`, `printenv RMW_IMPLEMENTATION`, `rqt_graph`, `ros2 node list` и изоляцию графа через `ROS_DOMAIN_ID`.
- **Уровень 3 (робот TIAGo)**: в `3_Robot/TIAgo_humble/` все подсистемы реализованы как ROS2-узлы. Используется CycloneDDS. Таблица подсистем — в `3_Robot/TIAgo_humble/AGENTS.md`.
- **Домашнее задание**: [`../2_homework/hw_06_ros_architecture.md`](../2_homework/hw_06_ros_architecture.md) — зафиксировать идею модели и перечень узлов с интерфейсами.

## Типичные ошибки

| Ошибка | Симптом | Исправление |
| --- | --- | --- |
| Путаница ROS2 с библиотекой | Студент ищет `#include <ros2.h>` или `import ros2` | ROS2 — middleware. Вы подключаете конкретный API: `rclpy` или `rclcpp`. |
| Ожидание, что ROS2 сам передает данные без DDS | Непонимание, почему работает discovery и multicast | ROS2 использует DDS как транспорт. RMW — адаптер к конкретному DDS. |
| Непонимание разницы topic/service/action | Студент использует topic там, где нужен service | См. [Связанные темы](#связанные-темы) — статьи про topics, services, actions. |

### Пример в реальном роботе

TIAGo — полный пример архитектуры ROS2: 5 подсистем (планирование, восприятие, координация, сенсоры, пользователь),
многослойная архитектура с чётким разделением high-level planning и low-level control.
В [`3_Robot/TIAgo_humble/docs/tiago_architecture.md`](../3_Robot/TIAgo_humble/docs/tiago_architecture.md)
показана карта подсистем, путеводитель по архитектуре (10 шагов) и расширяющий материал.

## Связанные темы

- [Workspace и окружение](workspace.md) — как запустить ROS2 в контейнере
- [Пакеты](packages.md) — как организовать код
- [Nodes](nodes.md) — как написать первый узел
- [Topics](topics.md) — обмен сообщениями через topic
- [Services](services.md) — запрос-ответ
- [Actions](actions.md) — длительные задачи
- [DDS: протокол, транспорт и выбор реализации](dds_protocol.md) — детально про DDS, RTPS, сравнение реализаций
- [RMW: ROS Middleware Wrapper](rmw.md) — слой адаптации между ROS2 и DDS
- [Discovery: автоматическое обнаружение узлов](discovery.md) — SPDP, EDP, Discovery Server
- [Архитектурные подсистемы робота](subsystem.md) — границы подсистем, namespace, lifecycle
- [Управление флотом: ROS_DOMAIN_ID](robots_communication.md) — multi-robot, изоляция, firewall

## Источники

- [ROS2 Concepts](https://docs.ros.org/en/jazzy/Concepts.html)
- [Why ROS2 (Design)](https://design.ros2.org/)
- [About DDS and RMW vendors](https://docs.ros.org/en/jazzy/Concepts/Intermediate/About-Different-Middleware-Vendors.html)
- [About Discovery](https://docs.ros.org/en/jazzy/Concepts/Intermediate/About-Discovery.html)
- Вариант материалов lecture-v2 занятия 6 — [`../1_lecture/lecture-v2_content_06_ros_architecture_v1.md`](../1_lecture/lecture-v2_content_06_ros_architecture_v1.md).

## Далее рекомендуется

- [`subsystem.md`](subsystem.md) — деление робота на подсистемы.
- [`nodes.md`](nodes.md) — работающий узел и его интерфейсы.
- [`dds_protocol.md`](dds_protocol.md) — путь данных ниже ROS API.
