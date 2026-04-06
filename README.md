# SimbirSoftDiary

Тестовое iOS-приложение в формате ежедневника.

## Что реализовано

- UIKit-приложение без SwiftUI
- экран расписания с календарем и отображением дел по часам
- выбор дня и переключение месяцев
- экран подробного описания дела
- экран создания нового дела
- локальное сохранение задач между запусками приложения
- 2 unit-теста для core-логики хранения данных

## Стек

- Swift
- UIKit
- Auto Layout
- файловое хранение JSON
- Swift Package Manager для запуска unit-тестов core-слоя

## Структура проекта

- `SimbirSoftDiary/SimbirSoftDiary/ViewControllers` - экраны приложения
- `SimbirSoftDiary/SimbirSoftDiary/Views` - кастомные UI-компоненты
- `SimbirSoftDiary/SimbirSoftDiary/Core` - модели, репозиторий и локальное хранение
- `SimbirSoftDiary/DiaryCoreTests` - unit-тесты

## Что покрыто по заданию

- список дел с календарем
- подробное описание дела
- JSON-формат данных
- отображение дел в разрезе часов
- экран создания нового дела
- локальное хранение данных
- unit-тесты

## Осознанные упрощения

- интерфейс реализован программно на UIKit, а не через Storyboard/Xib
- вместо `Realm + CocoaPods` использовано локальное хранение в JSON-файле
- минимальная версия проекта сейчас `iOS 13.0`, а не `iOS 12+`

## Как запустить

1. Открыть проект [SimbirSoftDiary.xcodeproj](/Users/aleksandr/Desktop/iostimeluka/SimbirSoftDiary/SimbirSoftDiary.xcodeproj)
2. Выбрать схему `SimbirSoftDiary`
3. Запустить приложение на устройстве или доступном симуляторе

## Как проверить

Сборка приложения:

```bash
xcodebuild -project SimbirSoftDiary/SimbirSoftDiary.xcodeproj -scheme SimbirSoftDiary -destination 'generic/platform=iOS' -derivedDataPath /tmp/SimbirSoftDiaryDeviceDerivedData CODE_SIGNING_ALLOWED=NO build
```

Unit-тесты:

```bash
swift test
```

## Git-история

Основные этапы разработки оформлены отдельными коммитами:

- `Implement level 1 diary app`
- `Add task creation flow`
- `Persist tasks locally and add core tests`
