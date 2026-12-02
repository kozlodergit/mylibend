# VLG 1.6.0

Клиентская UI-библиотека Roblox/Luau с синим liquid glass оформлением, API в стиле Obsidian и режимами 2D/3D. Проект переименован из Exora в VLG. `Library.lua` — самостоятельный главный файл: его импорт не создаёт демо-окно и не требует соседних модулей. Пользователь сам создаёт вкладки и контролы и назначает свои callbacks.

Это самостоятельная реализация VLG. Полная совместимость с каждым методом и форком Obsidian не заявляется.

В 1.6.0 добавлена вкладка **UI Settings → Menu / Themes / Configs** по присланному примеру Obsidian. В ней доступны бинды, курсор, сторона уведомлений, DPI, прозрачность, фон, редактор пяти цветов и шрифта, 18 пресетов Obsidian, свои темы и управление профилями. Синий стиль VLG остаётся исходным. Подробности — в [`docs/SETTINGS.md`](docs/SETTINGS.md).

## Состав репозитория

```text
Library.lua               Основной код библиотеки
Loader.lua                Необязательная загрузка библиотеки и addons с GitHub
Example.lua               Функция построения демо
addons/ThemeManager.lua   Темы, акцент, уменьшение движения, импорт/экспорт темы
addons/SaveManager.lua    Профили, автозагрузка и адаптер хранения
addons/RemoteData.lua     Загрузка и проверка JSON с GitHub
data/menu.json            Данные демонстрационного меню
examples/                 Варианты подключения в Studio
docs/SETTINGS.md          Настройка темы и профилей
docs/API.md               Методы и существенные отличия от Obsidian
default.project.json      Необязательная структура для Rojo
LICENSE                   MIT
```

### Главный файл

Главный файл — **`Library.lua`** в корне репозитория: `https://raw.githubusercontent.com/kozlodergit/mylibend/main/Library.lua`. Рядом находятся `Loader.lua`, `Example.lua`, `addons/` и `data/` для загрузчика, дополнений и JSON с GitHub.

## Репозиторий и обновления

1. Репозиторий: [kozlodergit/mylibend](https://github.com/kozlodergit/mylibend).
2. При обновлении загружай **содержимое этой папки**, чтобы `Library.lua` оставался в корне репозитория. Сохрани вложенные папки `addons` и `data`.
3. Примеры ниже уже используют адрес этого репозитория; для своего форка замени владельца и имя.
4. Проверь, что Raw-адрес `Library.lua` возвращает Lua-код, а `data/menu.json` — JSON, а не HTML-страницу GitHub.
5. Для стабильного релиза вместо `main` можно указать конкретный commit SHA. Ветка `main` удобна, когда при следующем запуске нужны последние изменения.

Токены GitHub в клиентский код не добавляй. Для закрытого репозитория нужен свой сервер доставки; этот пакет использует публичные Raw-файлы.

## Минимальное подключение по URL

В среде, которая уже предоставляет `game:HttpGet` и `loadstring`:

```lua
local repo = "https://raw.githubusercontent.com/kozlodergit/mylibend/main/"
local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()

local window = Library:CreateWindow({ Title = "Моё меню" })
local tab = window:AddTab("Главная")
local group = tab:AddLeftGroupbox("Функции")

group:AddToggle("MyFeature", {
    Text = "Моя функция",
    Default = false,
    Callback = function(enabled)
        print("Состояние:", enabled)
        -- Вызови здесь свою функцию.
    end,
})
```

Библиотека использует предоставленные средой возможности. Она не устанавливает инжектор и не добавляет отсутствующий компилятор или сетевые права. Конкретная внешняя среда запуска в этой сборке не тестировалась; совместимость с любой игрой и любым runtime не обещается.

Готовый отдельный скрипт с переключателем, слайдером и уведомлением: [`examples/Runtime.lua`](examples/Runtime.lua). Адрес репозитория уже указан. Если HTTP и компилятор доступны как локальные функции вызывающего скрипта, передай их явно:

```lua
Library:SetRuntime({ Compiler = loadstring, HttpGet = function(url)
    return game:HttpGet(url, true)
end })
local ok, themes = Library:LoadModule(repo .. "addons/ThemeManager.lua")
assert(ok, themes)
themes:SetLibrary(Library):SetWindow(window)
themes:ApplyToTab(window:AddTab("Темы"))
```

`LoadString` использует заданный компилятор, `FetchUrl` и `LoadModule` — заданный HTTP. `GetCapabilities()` показывает доступные адаптеры; `SetRuntime()` сбрасывает их. `Loader.lua` передаёт свои адаптеры библиотеке автоматически. Исходник рассчитан на **Luau и Roblox API**: стандартный Lua 5.x без поддержки Luau не сможет разобрать его синтаксис.

## Библиотека, дополнения и данные с GitHub

```lua
local repo = "https://raw.githubusercontent.com/kozlodergit/mylibend/main/"
local bootstrap = loadstring(game:HttpGet(repo .. "Loader.lua"))()
local package = bootstrap({ Repository = repo })

local buildDemo = loadstring(game:HttpGet(repo .. "Example.lua"))()
local window = buildDemo(package)
```

`Loader.lua` загружает библиотеку и три дополнения, проверяет ответы и возвращает их в таблице. После этого демо отдельно загружает `data/menu.json`. Там можно менять приветственный текст, акцент и варианты dropdown; кнопка **Reload GitHub data** повторяет запрос. Если файл не загрузился или не прошёл проверку, демо показывает предупреждение и использует свои исходные значения. Валидация ответа и компиляция не делают загружаемый код доверенным: используй собственный репозиторий или источник, которому доверяешь.

Для своего меню демо не требуется:

```lua
local Library = package.Library
local ok, data = package.RemoteData:Get("data/menu.json", {
    Validate = package.RemoteData.ValidateMenu,
})
assert(ok, data)

local window = Library:CreateWindow({ Title = data.Title })
window:SetAccent(Color3.fromHex(data.Accent))
local group = window:AddTab("Главная"):AddLeftGroupbox("Данные")
group:AddLabel(data.Message)
group:AddDropdown("Preset", { Text = "Режим", Values = data.Choices, Default = 1 })
```

JSON считается данными и **не выполняется как Lua**. В нём нельзя передать функцию `Callback`; обработчики остаются в твоём Lua-коде. Изменения данных применяются при новом запуске или явном повторном запросе (`Force = true`); фонового опроса нет. При использовании commit SHA адрес данных тоже закрепляется на этом коммите.

## Установка в Roblox Studio

Можно использовать Rojo с `default.project.json`. Без Rojo:

1. В `ReplicatedStorage` создай Folder `VLGPackage`.
2. Добавь туда ModuleScript `Library` с содержимым `Library.lua`, ModuleScript `Example` с `Example.lua` и Folder `addons` с тремя одноимёнными ModuleScript.
3. Скопируй `examples/Studio.client.luau` в LocalScript в `StarterPlayerScripts`.

Прямое подключение основной библиотеки:

```lua
local Library = require(game.ReplicatedStorage.VLGPackage.Library)
```

В обычной игре Roblox загрузка HTTP-данных делается на сервере через `HttpService`, а клиенту передаётся результат. `examples/GitHubData.server.luau` и `examples/GitHubData.client.luau` показывают такой вариант с фиксированным адресом и серверным кэшем. Они не включены в автоматический демо-запуск: сначала укажи свой Repository и включи HTTP Requests в настройках своей игры. Сервер получает JSON, а не выполняемый код.

В текущем рабочем place основной модуль называется `ReplicatedStorage.VLG`. `VLGPackage.Library`, а также legacy-алиасы `ReplicatedStorage.Exora`, `ExoraPackage.Library` и `ReplicatedStorage.Obsidian` перенаправляют `require()` на него. В чистом репозитории главный файл называется `Library.lua`.

## Темы и конфиги

```lua
package.ThemeManager:SetWindow(window)
package.ThemeManager:ApplyToTab(window:AddTab("Оформление"))

package.SaveManager:SetWindow(window)
package.SaveManager:SetFolder("ExoraConfigs")
package.SaveManager:BuildConfigSection(window:AddTab("Конфиги"))
```

Если среда предоставляет файловые функции, SaveManager сохраняет JSON в legacy-папку `ExoraConfigs`, чтобы не потерять профили, созданные до переименования. Путь можно изменить через `SetFolder("VLGConfigs")`. В Studio без адаптера используется **память текущей сессии**; интерфейс явно показывает тип хранилища. Для своего постоянного хранилища есть `SetStorage(adapter)` с методами `Read`, `Write`, `List`, `Delete`. GitHub используется для доставки файлов и общих данных, а личные конфиги туда не отправляются.

## Движение и 3D

- Вкладки переключаются коротким направленным сдвигом: исходные параметры `.16 s`, `Quad/Out`, `TabSwipeOffset = 60`.
- Повторный выбор отменяет предыдущее движение. Уменьшение движения: `window:SetReducedMotion(true)` или `ReducedMotion = true` при создании окна. При создании также учитывается доступная настройка Reduce Motion Roblox.
- `window:Pin({ Mode = "FacePlayer" })` закрепляет меню в точке и поворачивает к персонажу. `window:Unpin()` возвращает 2D.
- `RightShift` скрывает/показывает окно. После скрытия остаётся кнопка открытия, доступная без клавиатуры.

