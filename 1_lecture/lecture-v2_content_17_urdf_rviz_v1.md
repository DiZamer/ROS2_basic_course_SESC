# Содержание занятия 17 · lecture-v2

## Паспорт и результат

Занятие 17 переводит геометрию робота в URDF/Xacro и показывает модель в `rviz2`. Студент понимает, как links и joints описывают тело, как `robot_state_publisher` публикует transforms и зачем нужен simulation-first.

К концу занятия студент:

- объясняет разницу между CAD-моделью и URDF/Xacro;
- описывает links, joints, visual, collision и inertial;
- запускает `robot_state_publisher` и `joint_state_publisher`;
- открывает модель в `rviz2` и проверяет TF;
- объясняет, что даёт simulation-first до реального робота;
- находит типичные ошибки в описании модели.

Формат: уровень 1 — 40 минут; уровень 2 — 40 минут; уровень 3 — 40 минут; затем домашняя работа.

## Зачем нужен URDF

CAD показывает форму, но ROS 2-инструментам нужна структура: какие части жёсткие, как они соединены, где оси вращения и какие физические свойства. URDF описывает links и joints в XML. Xacro добавляет параметры и макросы, чтобы не дублировать одинаковые колёса и сенсоры.

**Аналогия:** авиасимулятор перед полётом. Пилот проверяет процедуры и приборы в безопасной среде, прежде чем работать с реальной машиной. Simulation-first не гарантирует, что реальный робот поведёт себя так же, но позволяет раньше найти ошибки модели и логики.

URDF — не «картинка». Это контракт для `robot_state_publisher`, `rviz2`, Gazebo, MoveIt2 и `ros2_control`. Если имена links и joints неверны, инструменты не смогут связать данные.

## Link и joint

Link — жёсткая часть модели с собственной системой координат. Joint — связь между parent и child с типом движения. Для колёс используют `continuous`, для крепления сенсора — `fixed`, для ограниченного вращения — `revolute`.

```xml
<link name="base_link">
  <visual>
    <geometry><box size="0.4 0.3 0.12"/></geometry>
  </visual>
  <collision>
    <geometry><box size="0.4 0.3 0.12"/></geometry>
  </collision>
  <inertial>
    <mass value="5.0"/>
    <inertia ixx="0.05" ixy="0" ixz="0"
             iyy="0.08" iyz="0" izz="0.10"/>
  </inertial>
</link>
```

`visual` отвечает за отображение, `collision` — за контакты, `inertial` — за массу и инерцию. Эти блоки могут отличаться по сложности.

## Xacro

Xacro позволяет задавать параметры и макросы. Вместо трёх почти одинаковых колёс описывается один макрос с параметрами. Это уменьшает дублирование и упрощает изменение размеров.

```xml
<xacro:property name="wheel_radius" value="0.06"/>
<xacro:macro name="wheel" params="name y_offset">
  <link name="${name}">...</link>
  <joint name="${name}_joint" type="continuous">
    <parent link="base_link"/>
    <child link="${name}"/>
    <origin xyz="0 ${y_offset} 0"/>
    <axis xyz="0 1 0"/>
  </joint>
</xacro:macro>
```

После изменения Xacro модель нужно пересобрать или перезапустить launch, чтобы `robot_state_publisher` получил новый XML.

## Запуск в rviz2

```bash
ros2 launch urdf_demo display.launch.py
```

Launch запускает `robot_state_publisher`, `joint_state_publisher` и `rviz2`. `robot_state_publisher` читает `robot_description` и публикует transforms. `joint_state_publisher` публикует положения суставов. `rviz2` показывает модель и TF.

Если модель не видна, проверьте `robot_description`, имена frame-ов и наличие `robot_state_publisher`. Если видны только оси, возможно, не загружена геометрия.

## Уровень 3: TIAGo

В TIAGo описание разделено на модули: база, рука, голова, туловище. Xacro включает подописания, а meshes хранятся отдельно. Студент находит главный файл, прослеживает включение одного модуля и объясняет, зачем нужна модульность.

Мы не изменяем исходники PAL и не пересобираем workspace. Если симуляция недоступна, используем `tiago_description` и `robot_model.md` как статический кейс.

## Типичные ошибки

| Симптом | Причина | Исправление |
| --- | --- | --- |
| Модель не видна | Не загружен `robot_description` | Проверить launch и xacro |
| Нет TF | Не запущен `robot_state_publisher` | Запустить узел |
| Колёса не вращаются | Неверный joint или axis | Проверить тип и ось |
| Модель «проваливается» | Нет collision или mass | Добавить геометрию и инерцию |
| Ошибка xacro | Опечатка в макросе или параметре | Прочитать сообщение |

## Связи с материалами

- Теория: [`2_knowledge/urdf_xacro.md`](../2_knowledge/urdf_xacro.md), [`2_knowledge/simulation.md`](../2_knowledge/simulation.md).
- Практика: [`2_practice/practice-v2_17_urdf_rviz_v1.md`](../2_practice/practice-v2_17_urdf_rviz_v1.md).
- Демонстрация: [`1_demo/demo_17_urdf_rviz.md`](../1_demo/demo_17_urdf_rviz.md).
- Домашняя работа: [`2_homework/homework-v2_17_urdf_rviz_v1.md`](../2_homework/homework-v2_17_urdf_rviz_v1.md).
- Пример кода: [`2_code/urdf_demo/`](../2_code/urdf_demo/).
- Документация TIAGo: [`3_Robot/TIAgo_humble/docs/robot_model.md`](../3_Robot/TIAgo_humble/docs/robot_model.md).
- Источники: [URDF tutorials](https://docs.ros.org/en/jazzy/Tutorials/Intermediate/URDF/URDF-Main.html), [Xacro](https://docs.ros.org/en/jazzy/Tutorials/Intermediate/URDF/Using-Xacro-to-Clean-Up-a-URDF-File.html).
