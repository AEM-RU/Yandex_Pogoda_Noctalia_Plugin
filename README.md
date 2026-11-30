# Yandex Pogoda — виджет для Noctalia

Погодный виджет для рабочего стола Noctalia. Показывает:

- текущую погоду: температура, состояние, «ощущается как», влажность, ветер, восход и закат;
- ближайшие 7 часов: время, иконка, температура;
- прогноз на 7 дней: день недели, дата, иконка, температура днём и ночью.

Данные берутся с сайта «Яндекс.Погода». Официальный API Яндекса требует ключ, поэтому плагин читает страницу погоды — ключ не нужен. По умолчанию стоит Москва, обновление раз в 15 минут. Локацию и интервал можно поменять в настройках плагина.

ID плагина: `<username>/yandex-pogoda`. Здесь `<username>` — автор плагина; фактический ID показывает `noctalia msg plugins list`.

Фон, цвета и шрифт виджет берёт из темы Noctalia, поэтому он выглядит как остальные виджеты рабочего стола.

## Что нужно

- Noctalia 5.x с поддержкой plugin API 51 (актуальные версии поддерживают).
- Python 3 — он уже есть в системе.
- Интернет.

## Установка

### 1. Скопировать плагин в локальные плагины Noctalia

```bash
git clone https://github.com/AEM-RU/Yandex_Pogoda_Noctalia_Plugin.git \
  ~/.local/share/noctalia/plugins/yandex-pogoda
```

Если папка уже существует, обнови её: `git -C ~/.local/share/noctalia/plugins/yandex-pogoda pull`.

Noctalia сама находит локальные плагины в `~/.local/share/noctalia/plugins/`. Папка может называться как угодно — важен файл `plugin.toml` внутри.

Проверить, что плагин виден:

```bash
noctalia msg plugins list | grep weather
```

Должна появиться строка `<username>/yandex-pogoda [local] …` (сначала в статусе `disabled` — это нормально).

### 2. Включить плагин

Через интерфейс: **Settings → Plugins → Weather (Yandex)** → включить переключатель.

Или командой:

```bash
noctalia msg plugins enable <username>/yandex-pogoda
```

### 3. Добавить виджет на рабочий стол

1. Открыть редактор виджетов:

   ```bash
   noctalia msg desktop-widgets-edit
   ```

2. Нажать добавление виджета и выбрать **Weather (Yandex)**.
3. Поставить виджет в нужное место и при необходимости изменить размер.
4. Выйти из редактора:

   ```bash
   noctalia msg desktop-widgets-exit
   ```

Виджет можно поставить рядом с календарём, над ним или в любое другое место — положение и размер задаются в редакторе.

## Настройка

Все настройки плагина находятся в одном месте:

**Settings → Plugins → Weather (Yandex)** → шестерёнка.

| Настройка | Что задаёт | По умолчанию |
|---|---|---|
| `city_url` | Ссылка на страницу города на Яндекс.Погоде | `https://yandex.ru/pogoda/ru/moscow` |
| `city_name` | Подпись на карточке | `Москва` |
| `refresh_minutes` | Как часто запрашивать погоду, минут (5–120) | `15` |

Настройки сохраняются в `settings.toml` Noctalia; плагин перезагружается и применяет их.

### Как сменить город

1. Открой нужный город на [Яндекс.Погоде](https://yandex.ru/pogoda/).
2. Скопируй адрес страницы из браузера.
3. Вставь его в `city_url`, а в `city_name` напиши название города.

Примеры:

```text
https://yandex.ru/pogoda/ru/moscow
https://yandex.ru/pogoda/ru/saint-petersburg
```

Если у города нет отдельной страницы, можно использовать координаты:

```text
https://yandex.ru/pogoda/ru?lat=55.7558&lon=37.6173
```

Для ссылки с координатами плагин сам добавит путь к прогнозу на 7 дней. Для обычной ссылки на город он тоже подставит нужный раздел автоматически.

### Интервал обновления

`refresh_minutes` — целое число от 5 до 120. По умолчанию 15 минут. При каждом обновлении плагин скачивает текущую страницу и страницу прогноза на 7 дней.

## Источник данных

Плагин разбирает HTML страницы Яндекс.Погоды. Это не официальный API: если Яндекс изменит разметку, разбор может сломаться. Проверить данные без виджета можно так:

```bash
python3 ~/.local/share/noctalia/plugins/yandex-pogoda/fetch.py
```

Команда печатает JSON с текущей погодой, 7 часами и 7 днями. Если она падает с ошибкой разбора, нужно поправить регулярные выражения в `fetch.py` под новую разметку.

Плагин не связан с Яндексом. Данные принадлежат Яндексу.

## Обновление

```bash
git -C ~/.local/share/noctalia/plugins/yandex-pogoda pull
noctalia msg plugins disable <username>/yandex-pogoda
noctalia msg plugins enable <username>/yandex-pogoda
```

После обновления проверь настройки города: если ты менял город, он сохранится в настройках плагина.

## Удаление

1. Отключить плагин:

   ```bash
   noctalia msg plugins disable <username>/yandex-pogoda
   ```

2. Удалить виджет с рабочего стола через редактор (`noctalia msg desktop-widgets-edit`).
3. Удалить папку:

   ```bash
   rm -rf ~/.local/share/noctalia/plugins/yandex-pogoda
   ```

## Если что-то не так

- **Плагина нет в списке.** Проверь, что папка лежит в `~/.local/share/noctalia/plugins/` и внутри есть `plugin.toml`. Затем `noctalia msg plugins list | grep weather`.
- **Плагин включён, но карточки нет.** Открой редактор виджетов и проверь, что **Weather (Yandex)** добавлен и не скрыт. На niri можно посмотреть слои: `niri msg layers | grep weather` — должна быть строка с `noctalia-desktop-widget-<username>/yandex-pogoda:desktop` в слое `Bottom`.
- **Пишет «нет связи».** Проверь интернет и запусти `fetch.py` вручную. Если Яндекс отвечает, но разбор падает — изменилась разметка страницы.
- **Ошибка в скрипте.** Запусти:

  ```bash
  noctalia plugins lint ~/.local/share/noctalia/plugins/yandex-pogoda
  ```

  и посмотри лог `~/.cache/noctalia/noctalia.log` (искать `weather`).

## Файлы

```text
plugin.toml        — манифест плагина и настройки
weather.luau       — интерфейс виджета
fetch.py           — загрузка и разбор Яндекс.Погоды
translations/      — подписи настроек (ru/en)
```

## Лицензия

MIT. См. [LICENSE](LICENSE).
