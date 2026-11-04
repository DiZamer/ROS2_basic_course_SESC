# Демонстрация: параметры и launch

## Цель

Показать, как параметры меняют поведение узла без пересборки, а launch-файл запускает систему с YAML-конфигурацией и аргументом. Студент видит связь между кодом, конфигурацией и командой запуска.

## Подготовка до занятия

1. Общий Dev Container уровня 2 открыт.
2. Пакет [`../2_code/params_launch_demo/`](../2_code/params_launch_demo/) доступен в workspace и собран:

```bash
cd ~/ros2_ws
colcon build --packages-select params_launch_demo
source install/setup.bash
```

3. Проверены команды `ros2 launch`, `ros2 param`, `ros2 topic echo`.
4. Для уровня 3 открыт контейнер TIAGo или подготовлен сохранённый вывод `ros2 param list`.

## Контейнер

- Уровень 2: общий Dev Container `.devcontainer/` с ROS 2 Jazzy.
- Уровень 3: контейнер `3_Robot/TIAgo_humble/` с ROS 2 Humble.

## Контекст для студентов

> «Узел уже умеет публиковать сообщения. Сегодня мы не меняем код, чтобы изменить частоту или префикс. Мы вынесем настройки наружу и научимся запускать узел сценарием».

## Что показать

### 1. Код параметров

Откройте `params_launch_demo/params_launch_demo/timed_talker.py`:

```python
self.declare_parameter('publish_rate', 1.0)
self.declare_parameter('message_prefix', 'Msg')
```

**Что сказать:** «Параметр объявлен с типом через значение по умолчанию. Без объявления он не появится в CLI».

### 2. YAML

Откройте `config/params.yaml`:

```yaml
timed_talker:
  ros__parameters:
    publish_rate: 2.0
    message_prefix: "Tick"
```

**Что сказать:** «Ключ `timed_talker` должен совпадать с именем node. Иначе узел не найдёт свои параметры».

### 3. Launch и аргумент

```bash
ros2 launch params_launch_demo demo.launch.py --show-args
ros2 launch params_launch_demo demo.launch.py message_prefix:=Hello
```

**Что сказать:** «Launch собирает описание: какой пакет, какой executable, какие параметры. Аргумент `message_prefix` переопределяет YAML».

### 4. Проверка параметров

Во втором терминале:

```bash
cd ~/ros2_ws
source install/setup.bash
ros2 param list
ros2 param get /timed_talker publish_rate
ros2 param get /timed_talker message_prefix
```

**Что сказать:** «CLI видит значения работающего узла. Это не файл YAML, а фактическое состояние процесса».

### 5. Изменение на лету

```bash
ros2 param set /timed_talker publish_rate 1.0
ros2 param get /timed_talker publish_rate
ros2 topic echo /chatter
```

**Что сказать:** «Код читает `publish_rate` в каждом тике, поэтому частота меняется без перезапуска. Если параметр читается только при старте, эффекта не будет».

### 6. Уровень 3: параметры TIAGo

```bash
ros2 param list
ros2 param get /controller_manager update_rate
```

Покажите YAML-конфигурацию контроллера или Nav2 из `3_Robot/TIAgo_humble/docs/launch_params.md`. Не меняйте параметры навигации в общей симуляции.

**Что сказать:** «В большом роботе параметры задают поведение контроллеров и планировщиков. Ошибка в значении может изменить движение, поэтому такие тесты выполняются только в изолированной среде».

## Ожидаемый результат

- `--show-args` показывает `message_prefix`.
- `param get` возвращает значения из YAML и launch.
- `param set` меняет частоту, видимую через `topic echo`.
- Студент объясняет, где значение задано и кто его применяет.

## Типичные проблемы

| Симптом | Причина | Исправление |
| --- | --- | --- |
| Launch не находит пакет | Overlay не подключён | `source install/setup.bash` |
| YAML не применяется | Имя узла не совпадает | Сверить `name` и ключ YAML |
| Ошибка типа | Строка вместо double | `ParameterValue` или число |
| `param set` не меняет поведение | Код читает параметр только при старте | Объяснить ограничение |
| Файл launch не найден | Нет `data_files` в `setup.py` | Добавить `launch` и пересобрать |

## План Б

- Если launch не работает, запустить executable напрямую: `ros2 run params_launch_demo timed_talker --ros-args -p message_prefix:=Direct`.
- Если GUI недоступен, все проверки выполняются через CLI.
- Если TIAGo не запущен, показать YAML и launch-файлы статически.
- Если `param set` не даёт видимого эффекта, разобрать разницу между значением параметра и его использованием в коде.

## Ссылки на материалы курса

- [`../2_knowledge/parameters.md`](../2_knowledge/parameters.md)
- [`../2_knowledge/launch.md`](../2_knowledge/launch.md)
- [`../2_practice/practice-v2_14_parameters_launch_v1.md`](../2_practice/practice-v2_14_parameters_launch_v1.md)
- [`../2_homework/homework-v2_14_parameters_launch_v1.md`](../2_homework/homework-v2_14_parameters_launch_v1.md)

## Связь с роботом

В TIAGo launch-файлы `tiago_bringup` собирают симуляцию, контроллеры, навигацию и манипуляцию. Параметры в YAML задают поведение подсистем. Студент видит, что управление сложным роботом начинается с понятной конфигурации, а не с ручного запуска десятков узлов.
