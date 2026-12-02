# VLG API 1.6.0

## Library и окно

- `Library:CreateWindow({ Id?, Title?, Name?, Theme?, Size?, Opacity?, Parent?, ToggleKeybind?, Animations?, ReducedMotion? })`
- `Library:Toggle(visible?)`, `Library:Unload()`, `Library:OnUnload(callback)`
- `Library:Notify("Текст", seconds)` либо `Library:Notify({ Title, Description, Type, Time })`
- `Library:AddTooltip(controlOrGuiObject, text, window?)` → handle с `Show`, `Hide`, `Destroy`
- `Library:SetHttpTransport(function(url) return responseText end)` — ошибки передавай через `error()`.
- `Library:SetRuntime({ Compiler?, HttpGet? })` — задаёт функции среды вызывающего скрипта. Компилятор принимает `(source, chunkName)` и возвращает функцию либо `nil, error`; HTTP принимает URL и возвращает текст. Пропущенные поля сбрасывают соответствующий адаптер на стандартное поведение. `SetRuntime()` сбрасывает оба адаптера и HTTP-кэш.
- `Library:LoadModule(httpsUrl, { Force?, ChunkName? })` → `ok, moduleOrError`: скачивает, компилирует и выполняет модуль, который должен вернуть таблицу. Отдельно сообщает ошибки HTTP, HTML-ответа, компиляции и выполнения. Каждый вызов выполняет модуль заново; кэшируется только HTTP-текст, `Force = true` обновляет его.
- `Library:FetchUrl(httpsUrl, force?)` → `ok, textOrError`; кэш успешных текстовых ответов текущей сессии, лимит 2 MB.
- `Library:LoadData(httpsUrl, { Force?, Validate? })` → `ok, tableOrError`.
- `Library:GetCapabilities()` — версия, Studio/Client, наличие компилятора (`Compiler`), явно заданного компилятора (`CustomCompiler`) и HTTP-адаптера (`CustomHttpTransport`).
- `Library:LoadString(source, chunkName?)` возвращает скомпилированную функцию либо `nil, error`. Не запускает её. Не включает компиляцию там, где runtime её не предоставляет.
- `Library:SetTheme`, `SetAccent`, `SetDPIScale`, `SetToggleKeybind`, `SetShowCustomCursor`, `ChangeCursorIconSize`.

Окно: `AddTab`, `SelectTab`, `SetTheme("Dark"|"Light")`, `SetAccent(Color3)`, `SetPalette(colors)`, `SetOpacity`, `SetSize`, `SetVisible`, `Toggle`, `Show`, `Hide`, `SetReducedMotion`, `SetCustomCursor`, `Destroy`, `ExportConfig`, `ImportConfig`.

Настройки: `window:AddSettingsTab({ ThemeManager?, SaveManager?, Id?, Name? })` создаёт вкладку с представлениями Menu, Themes и Configs. Также доступны `window:SetFont(Enum.Font|string)`, `window:SetNotifySide("Left"|"Right"|"Bottom")`, `window:SetKeybindMenuVisible(bool)` и соответствующие библиотечные `SetFont`, `SetNotifySide`.

`Library:SetDPIScale(100)` принимает проценты как Obsidian; диапазон `.5`–`2` остаётся совместимым с прежними множителями Exora. `Window:SetDPIScale()` принимает множитель. При большом масштабе окно подгоняется под доступный viewport.

2D/3D: `Pin({ Mode = "FacePlayer"|"Follow"|"Camera"|"Fixed" })`, `Unpin`, `SetPinMode`, `SetDistance`, `SetTilt`, `AttachToWall`, `BeginWallPlacement`, `SetClickthroughIdle`.

Поиск: `SetSearchText`, `SetGlobalSearch`, `SetFuzzySearch`, `SetSearchValues`, `ResetSearch`.

## Вкладки и группы

```lua
local tab = window:AddTab("Главная")
-- или window:AddTab({ Id = "Main", Name = "Главная", Icon = "overview" })
local left = tab:AddLeftGroupbox("Слева")
local right = tab:AddRightGroupbox("Справа")
local tabbox = tab:AddLeftTabbox("Подвкладки")
local general = tabbox:AddTab("Общее")
local advanced = tabbox:AddTab("Дополнительно")
tabbox:SelectTab("Дополнительно")
```

У tabbox одновременно видима одна панель. `tab:AddSection(title, "left"|"right")` и `tab:AddView(id, name)` также сохранены.

## Контролы

Обе формы поддерживаются: `group:AddToggle("Id", config)` и `group:AddToggle({ Id = "Id", ... })`. Используй явные уникальные `Id`, если значения будут сохраняться.

| Метод | Основные параметры |
|---|---|
| `AddToggle` / `AddCheckbox` | `Text`, `Default`, `Callback`, `Tooltip` |
| `AddSlider` | `Text`, `Min`, `Max`, `Default`, `Step` или `Rounding`, `Prefix`, `Suffix`, `Callback` |
| `AddDropdown` | `Text`, `Values` или `Options`, `Default`, `Multi`, `Callback` |
| `AddInput` / `AddTextbox` | `Text`, `Default`, `Placeholder`, `Numeric`, `AllowEmpty`, `Finished`, `Callback` |
| `AddButton` | `Text`, `Func` или `Callback` |
| `AddColorPicker` | `Text`, `Default = Color3`, `Callback` |
| `AddKeyPicker` / `AddKeybind` | `Text`, `Default = "F6"` или Enum.KeyCode, `Mode`, `Callback`, `ChangedCallback` |
| `AddLabel` | строка или `{ Text }`; возвращает label-обёртку с `SetText` |
| `AddParagraph` | заголовок, текст |

Контролы: `Value`, `GetValue`, `SetValue(value, silent?)`, `OnChanged(fn)`, `SetDisabled`, `SetVisible`, `SetText`, `SetDependencies`, `AddTooltip`, `Destroy`. Списки: `SetValues(array)`, `SetOpen(bool)`. Переключатели регистрируются в `Library.Toggles`, остальные значения — в `Library.Options`.

Dropdown принимает числовой индекс в `Default`, но возвращает строку. `Multi = true` хранит **массив строк**, а не словарь `{ [name] = true }`. `SetValues({})` создаёт пустое отключённое состояние; повторное заполнение включает список, если он не отключён явно.

Input по умолчанию допускает пустую строку; `AllowEmpty = false` запрещает её. `Finished = true` вызывает callback после завершения ввода, иначе — при валидном изменении текста. `Finished = function(...)` сохраняет старую форму Exora: отдельный обработчик завершения.

KeyPicker поддерживает клавиши `Enum.KeyCode` и режимы `Press`, `Toggle`, `Hold`. В `Press` callback получает клавишу, в `Toggle`/`Hold` — boolean. `ChangedCallback` относится к переназначению клавиши. Комбинации мыши вроде `MB1`, режим `Always`, полная модель key picker Obsidian не реализованы.

`toggle:AddKeyPicker(...)`, `toggle:AddColorPicker(...)` и `label:AddColorPicker(...)` создают дополнительные строки в той же группе. Они не рисуют встроенные в label мини-кнопки Obsidian. `SyncToggleState = true` связывает состояние Toggle/Hold с переключателем.

## Дополнения

### ThemeManager

`SetLibrary`, `SetWindow`, `SetFolder`, `SetStorage`, `RegisterTheme`, `ApplyTheme`, `SetDefaultTheme`, `LoadDefault`, `GetThemes`, `ExportTheme`, `ImportTheme`, `GetCustomTheme`, `SaveCustomTheme`, `ReloadCustomThemes`, `Delete`, `SaveDefault`, `ResetDefault`, `ApplyToTab`, `ApplyToGroupbox`.

Кастомная тема: `{ Base = "Dark", Colors = { Accent = "46AEFF", Text = "F2F4F7" }, Font = "Gotham" }`. Допустимые токены: `Background`, `Surface`, `Input`, `Border`, `Text`, `Muted`, `Accent`, `OnAccent`. Пять основных цветов выведены в UI. Дополнительно сохранены Dark и Light, а 18 пресетов Obsidian можно выбрать по имени. Значения палитр использованы с MIT-уведомлением в `THIRD_PARTY_NOTICES.md`.

Темы сохраняются в `<Folder>/themes/<name>.json`, выбор темы по умолчанию — в `themes/default.txt`. `SetStorage(adapter)` использует тот же контракт, что SaveManager; без адаптера — память сессии. В демо оба менеджера разделяют адаптер SaveManager, который использует предоставленные средой файловые функции при наличии. `GetCustomTheme(name)` возвращает таблицу либо `nil, error`; операции записи/удаления — `ok, error`. `SetDefaultTheme` принимает имя зарегистрированной темы или таблицу пяти цветов Obsidian с необязательным `FontFace`.

### SaveManager

`SetLibrary`, `SetWindow`, `SetFolder`, `SetSubFolder`, `SetIgnoreIndexes`, `IgnoreThemeSettings`, `SetStorage`, `GetStorageKind`, `Save`, `Load`, `Delete`, `RefreshConfigList`, `SetAutoload`, `SaveAutoloadConfig`, `GetAutoloadConfig`, `DeleteAutoLoadConfig`, `LoadAutoloadConfig`, `BuildConfigSection`.

Операции сохранения/загрузки возвращают `ok, resultOrError`. Имена профилей: латинские буквы, цифры, `_`, `-`, до 64 символов. Конфиг хранит значения контролов, базовую тему, прозрачность и акцент. Произвольные callback-функции, привязанные действия и позиция 3D-панели не сериализуются. Полная кастомная палитра экспортируется через ThemeManager отдельно.

`IgnoreThemeSettings()` сохраняет всю текущую палитру при загрузке профиля. Контролы с `Config.IgnoreConfig = true` исключаются из сохранения и загрузки; редактор тем и MenuKeybind отмечаются автоматически. Настройки курсора, DPI и уведомлений сохраняются в профиле. `GetAutoloadConfig()` возвращает имя либо `"none"`; удаление автозагружаемого профиля сбрасывает его выбор. `_autoload` — зарезервированное имя. Формат JSON VLG отличается от `objects` в присланном SaveManager Obsidian. Папка `ExoraConfigs` и внутренние идентификаторы настроек сохранены для обратной совместимости с профилями до переименования.

Адаптер имеет методы `adapter:Read(path) -> text?`, `Write(path,text) -> true/false,error?`, `List(folder) -> {paths}`, `Delete(path) -> true/false,error?`. Для ошибки чтения/списка нужно бросить `error()`. Поле `Kind` можно задать для отображения типа хранения. Серверные права не передаются клиенту автоматически.

### RemoteData

`SetLibrary`, `SetRepository(rawBaseUrl)`, `Get(relativeJsonPath, { Force?, Validate? })`, `ValidateMenu(data)`.

Схема `data/menu.json`: `SchemaVersion = 1`, `Title`, `Message`, шестизначный `Accent`, непустой массив уникальных строк `Choices`.

## Совместимость и ресурсы

- VLG сохраняет собственный дизайн. Присутствие похожих имён методов не означает взаимозаменяемость с каждым скриптом Obsidian.
- `ReplicatedStorage.Exora`, `ExoraPackage` и внутренние идентификаторы/папка `ExoraConfigs` оставлены как legacy-совместимость после переименования; новые подключения используют `VLG` и `VLGPackage`.
- Старые `gethui`, `GetHiddenUI`, `protectgui`, `ProtectGui` оставлены как явно ограниченные legacy-алиасы: `PlayerGui` и возврат переданного объекта. Они не скрывают и не защищают GUI. `GetCoreGui` не используется для родителя окна.
- Фоны и иконки отображаются по Roblox asset ID. Скачивание SVG/PNG по URL само по себе не превращает его в доступное `ImageLabel.Image` изображение. Автоматического импортера внешних изображений нет.
- Диалоги, контекстные меню, все методы сторонних менеджеров, все варианты executor API и все форки Obsidian не покрыты этой версией.
- В Roblox GUI стекло имитируется прозрачностью, градиентами и бликами; полноценного размытия содержимого за каждой панелью здесь нет.
