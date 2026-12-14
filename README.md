# Полевая помощь — iOS и PWA

Самостоятельное учебное приложение по первой помощи в полевых условиях: короткие уроки, интерактивный алгоритм «КУЛАК» и «БАРИН», проверка знаний и рабочие инструменты (таймер жгута, карточка MIST, чек-лист аптечки, шпаргалки). Полностью офлайн.

Две реализации из одного контента:

- **нативная** — SwiftUI-проект для iPhone и iPad (`PolevayaPomosch/`);
- **веб-версия (PWA)** — ставится на iPhone из Safari, работает без Mac и App Store (`web/`).

**Живая версия:** <https://fedenchukvitek-a11y.github.io/polevaya-pomosch/>

[![Deploy PWA](https://github.com/fedenchukvitek-a11y/polevaya-pomosch/actions/workflows/web-pages.yml/badge.svg)](https://github.com/fedenchukvitek-a11y/polevaya-pomosch/actions/workflows/web-pages.yml)
[![iOS build](https://github.com/fedenchukvitek-a11y/polevaya-pomosch/actions/workflows/ios-build.yml/badge.svg)](https://github.com/fedenchukvitek-a11y/polevaya-pomosch/actions/workflows/ios-build.yml)

Это самостоятельный проект. Тексты, структура и иллюстрации написаны с нуля и обобщают открытые рекомендации по первой помощи. Перед публикацией контент должен проверить квалифицированный инструктор.

## Требования

- **Нативная версия:** macOS с Xcode 16 или новее (проект использует синхронизированные папки Xcode 16), iOS 17.0+ (`@Observable`, `NavigationStack`, `ContentUnavailableView`). Для запуска на устройстве — Apple ID / команда разработчика для подписи.
- **PWA:** любой браузер; для установки на iPhone — Safari. Mac и Apple ID не нужны.

## Быстрый старт

1. Откройте `PolevayaPomosch.xcodeproj` в Xcode.
2. Выберите схему `PolevayaPomosch` и любой симулятор iPhone.
3. `Cmd+R`.

> Проект компилируется в GitHub Actions на macOS-раннере (Xcode 16.4, `** BUILD SUCCEEDED **`). Локально на Windows сборка невозможна — проверяйте через workflow «iOS build».

Если Xcode попросит подпись: таргет → Signing & Capabilities → выберите свою Team, при необходимости замените bundle identifier `org.example.PolevayaPomosch` на свой.

### Если проект не открывается

Xcode 15 и старше не понимают `objectVersion = 77`. Два запасных пути:

- **XcodeGen:** установите (`brew install xcodegen`) и выполните `xcodegen generate` в корне — появится свежий `.xcodeproj`.
- **Вручную:** создайте в Xcode новый App-проект (SwiftUI, имя `PolevayaPomosch`, iOS 17), удалите сгенерированные `ContentView.swift` и `PolevayaPomoschApp.swift`, перетащите папку `PolevayaPomosch/` в навигатор (Add Folder References → Create groups) и запустите. Файл `Resources/content.json` должен попасть в Copy Bundle Resources.

## Веб-версия (PWA) — работает без Mac

Каталог `web/` — самостоятельное приложение на HTML/CSS/JS с тем же контентом. Оно не требует сборки, работает офлайн после первого открытия и ставится на iPhone как обычное приложение.

### Локальная проверка на Windows

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools\serve.ps1
```

Откройте `http://localhost:8080`. Service worker включается только на `https://` или `localhost` — поэтому открывать файл `index.html` напрямую с диска нельзя.

Чтобы проверить установку именно на iPhone до публикации, нужен HTTPS: подойдёт GitHub Pages или временный туннель (`cloudflared tunnel --url http://localhost:8080`). По локальной сети через HTTP service worker не включится, и офлайн-режим работать не будет.

### Публикация на GitHub Pages

Два пути:

- **Без git и установки программ** — соберите готовый пакет и загрузите его через сайт GitHub:

  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -File tools\make-pwa-package.ps1
  ```

  Появятся папка `publish/` и архив `dist/polevaya-pomosch-pwa.zip`. Загрузите содержимое `publish/` в публичный репозиторий, затем Settings → Pages → Source: **Deploy from a branch**, ветка `main`, папка `/ (root)`. Пошагово: [`docs/PWA-UPLOAD.md`](docs/PWA-UPLOAD.md).
- **Через GitHub Actions** — если в репозитории лежит весь проект: Settings → Pages → Source: **GitHub Actions**. Workflow `Deploy PWA to GitHub Pages` сам скопирует актуальный `content.json` и опубликует `web/`.

Ссылка вида `https://<логин>.github.io/<репозиторий>/` откроется на iPhone.

> Для приватных репозиториев GitHub Pages требует платный план GitHub Pro; публичный репозиторий — бесплатно.

### Установка на iPhone

Safari → «Поделиться» → «На экран "Домой"». Приложение откроется на весь экран, с иконкой и офлайн-режимом.

### Обновления

Версия кэша service worker подставляется автоматически: в CI — из SHA коммита, в `tools\make-pwa-package.ps1` — из хэша файлов. Вручную править `sw.js` не нужно.

Когда выходит новая версия, приложение само находит её при запуске и возврате на экран, показывает плашку «Доступна новая версия» с кнопкой «Обновить». Проверить вручную можно в настройках — «Проверить обновления».

### Публичные страницы

Для App Store Connect и просто для пользователей в `web/` есть две отдельные страницы:

- `privacy.html` — политика конфиденциальности (данные не собираются);
- `support.html` — установка, обновления, потеря прогресса, контакты.

Они публикуются вместе с приложением и попадают в офлайн-кэш.

## Сборка нативного проекта в облаке

Workflow **iOS build** (`.github/workflows/ios-build.yml`) собирает SwiftUI-проект на macOS-раннере GitHub Actions под симулятор без подписи. Это проверка компиляции без Mac: каждый push и pull request показывает ошибки сборки в логе.

Workflow **iOS release** (`.github/workflows/ios-release.yml`) собирает архив для TestFlight: без секретов — неподписанный (проверка конфигурации), с секретами — подписанный `.ipa` и загрузка в TestFlight.

Для TestFlight и App Store нужен Apple Developer Program ($99/год) и настроенная подпись. Пошагово: [`docs/CI.md`](docs/CI.md) — секреты и workflow, [`docs/appstore/README.md`](docs/appstore/README.md) — публикация, [`docs/appstore/ru.md`](docs/appstore/ru.md) — готовые тексты карточки.

## Структура

```
PolevayaPomosch/
  PolevayaPomoschApp.swift        точка входа, внедрение AppStore
  AppStore.swift                  контейнер сервисов
  Models/
    ContentModels.swift           модели модулей, уроков, блоков, вопросов
    ContentStore.swift            загрузка content.json, поиск по контенту
    ProgressStore.swift           прогресс, закладки, размер текста (файл в Application Support)
    TourniquetStore.swift         состояние таймера жгута (UserDefaults)
    AlgorithmContent.swift        сценарий интерактивных «КУЛАК» и «БАРИН»
  Support/
    Theme.swift                   палитра, цвета
    Components.swift              карточки, выноски, пилюли, поиск, дисклеймер
  Views/
    RootTabView.swift             4 вкладки + масштаб текста
    Learn/                        список модулей, модуль, урок, рендер блоков, иллюстрации
    Algorithm/AlgorithmView.swift интерактивный разбор шагов «КУЛАК» и «БАРИН»
    Quiz/QuizView.swift           проверка знаний с разбором ответов
    Tools/                        таймер, MIST, аптечка, шпаргалки
    Settings/                     настройки и «О приложении»
  Resources/
    content.json                  весь учебный контент
  Assets.xcassets/               иконка, акцентный цвет

web/
  index.html, styles.css, app.js  PWA: экраны, логика, офлайн-кэш
  content.json                    копия контента для веба (синхронизируется из Resources)
  manifest.webmanifest, sw.js     установка на iPhone и офлайн-режим
  privacy.html, support.html      политика конфиденциальности и поддержка
  icons/                          иконки 192, 512 и 180 px

tools/serve.ps1                   локальный сервер для проверки PWA на Windows
tools/make-pwa-package.ps1        сборка пакета publish/ и zip для загрузки
.github/workflows/                CI: сборка iOS, релиз в TestFlight, публикация PWA
docs/CI.md                        подпись, TestFlight и App Store из GitHub Actions
docs/appstore/                    тексты карточки App Store и чек-лист публикации
```

## Контент

Все уроки и вопросы лежат в `PolevayaPomosch/Resources/content.json`. Приложение читает его при старте, пересборка для правок текста не нужна — достаточно изменить JSON. Веб-версия использует копию `web/content.json`; `tools/serve.ps1` и workflow публикации синхронизируют её из основного файла автоматически.

Схема:

```json
{
  "modules": [
    {
      "id": "bleeding",
      "title": "Кровотечения",
      "subtitle": "Жгут, тампонада, давление",
      "symbol": "drop.fill",
      "accent": "red",
      "lessons": [
        {
          "id": "bleeding-tourniquet",
          "title": "Жгут",
          "summary": "Когда накладывать и как не навредить",
          "minutes": 6,
          "blocks": [
            { "kind": "paragraph", "text": "..." },
            { "kind": "heading", "text": "..." },
            { "kind": "bullets", "items": ["...", "..."] },
            { "kind": "numbered", "items": ["...", "..."] },
            { "kind": "warning", "text": "..." },
            { "kind": "note", "text": "..." },
            { "kind": "checklist", "items": ["...", "..."] },
            { "kind": "illustration", "illustration": "tourniquet", "caption": "..." }
          ]
        }
      ]
    }
  ],
  "quiz": [
    {
      "id": "q1",
      "question": "...",
      "options": ["...", "...", "..."],
      "correct": 0,
      "explanation": "..."
    }
  ]
}
```

- `accent`: `red`, `orange`, `blue`, `green`, `purple` или любой другой — тогда используется основной цвет.
- `symbol`: имя SF Symbol, например `drop.fill`, `lungs.fill`, `cross.case.fill`.
- `correct`: индекс правильного ответа в исходном массиве `options`. PWA перемешивает варианты при загрузке и пересчитывает индекс; в iOS-версии порядок берётся из файла.
- `illustration`: `zones`, `kulak`, `tourniquet`, `recovery`, `triage`, `hypothermia`, `chestseal`. Иллюстрации нарисованы кодом в `IllustrationView.swift` — их можно заменить изображениями из ассетов.
- Неизвестный `kind` безопасно превращается в обычный абзац.

## Что уже работает

- Поиск по модулям и урокам, закладки, отметки «изучено», общий прогресс.
- Прогресс и настройки сохраняются между запусками (JSON в Application Support).
- Интерактивный алгоритм «КУЛАК» и «БАРИН»: выбор действия, разбор ошибки, финальная памятка.
- Тест с объяснением каждого ответа и сохранением лучшего результата.
- Таймер жгута переживает закрытие приложения: время хранится в UserDefaults.
- MIST-карточка с шарингом готового текста.
- Тёмная и светлая темы, Dynamic Type с четырьмя размерами текста, VoiceOver-подписи у ключевых элементов.
- Веб-версия повторяет все экраны, хранит прогресс в `localStorage`, перемешивает варианты ответов и работает офлайн через service worker.

## Ограничения и что стоит доделать

- Контент демонстрационный: нужна медицинская рецензия и сверка с действующими протоколами (в т.ч. ведомственными).
- Иллюстрации схематичные; для публикации лучше заказать фото/вектор и добавить видео (AVKit).
- Нет синхронизации между устройствами и аналитики — это осознанно: приложение не собирает данные.
- Для App Store: своя иконка и скриншоты, локализация (файл `Localizable.xcstrings`), политика конфиденциальности («данные не собираются»), в описании — дисклеймер о учебном характере и необходимости очной подготовки. Медицинские приложения проверяются по правилу 1.4.1 App Review Guidelines.
- PWA: нет App Store и push-уведомлений; обновление подхватывается при следующем открытии; при очистке данных Safari прогресс и офлайн-кэш удаляются.

## Лицензия и правовой статус

Код можно использовать как основу для собственного проекта. Учебные тексты и иллюстрации созданы для этого приложения; при публикации укажите автора и проведите медицинскую рецензию. Названия, эмблемы и материалы сторонних приложений не используются.
