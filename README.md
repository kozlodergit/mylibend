# VLG 1.6.0

Клиентская UI-библиотека Roblox/Luau с liquid-glass оформлением, вкладками и контролами. Основной модуль `Library.lua` можно использовать отдельно; загрузчик, дополнения и примеры находятся рядом.

Репозиторий: [kozlodergit/mylibend](https://github.com/kozlodergit/mylibend)

## Состав

- `Library.lua` — основная библиотека.
- `Loader.lua` — загрузка библиотеки и дополнений из доверенного источника.
- `addons/ThemeManager.lua` — темы и настройки оформления.
- `addons/SaveManager.lua` — профили через предоставленный storage-адаптер.
- `addons/RemoteData.lua` — загрузка и проверка JSON-данных.
- `Example.lua`, `data/menu.json` и `examples/` — демо и варианты подключения.
- [`docs/API.md`](docs/API.md) — API; [`docs/SETTINGS.md`](docs/SETTINGS.md) — настройки меню.

## Быстрый запуск

В среде, предоставляющей Roblox API, HTTP-запрос и Luau-компилятор:

```lua
local repo = "https://raw.githubusercontent.com/kozlodergit/mylibend/main/"
local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()

local window = Library:CreateWindow({ Title = "Моё меню" })
local group = window:AddTab("Главная"):AddLeftGroupbox("Функции")
group:AddToggle("Enabled", {
    Text = "Включить функцию",
    Default = false,
    Callback = function(enabled) print(enabled) end,
})
```

Готовый пример находится в [`examples/Runtime.lua`](examples/Runtime.lua). Возможности HTTP и компиляции должны быть предоставлены средой; библиотека сама их не устанавливает.

## Roblox Studio

Для Rojo используйте `default.project.json`. При ручной установке поместите `Library.lua`, `Example.lua` и папку `addons` в `ReplicatedStorage.VLGPackage`; пример клиента находится в `examples/Studio.client.luau`.

В обычной игре Roblox HTTP-запросы к внешним источникам выполняйте на сервере через `HttpService`, а клиенту передавайте только проверенные данные. Клиентский код не обращается к DataStore. Для постоянного хранения `SaveManager` требует адаптер хранилища; без него данные доступны только в текущей сессии.

## Лицензия

MIT. См. [`LICENSE`](LICENSE) и [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
