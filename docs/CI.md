# CI: сборка и публикация

В проекте три workflow:

| Файл | Что делает | Что нужно |
| --- | --- | --- |
| `.github/workflows/ios-build.yml` | Собирает SwiftUI-проект под симулятор без подписи на macOS-раннере | Только репозиторий GitHub |
| `.github/workflows/ios-release.yml` | Собирает архив для TestFlight: без секретов — неподписанный, с секретами — подписанный `.ipa` и загрузка | Apple Developer Program и секреты подписи |
| `.github/workflows/web-pages.yml` | Публикует PWA из `web/` на GitHub Pages | Включить Pages (Source: GitHub Actions) |

## Проверка компиляции без Mac

1. Загрузите проект в GitHub (публичный или приватный репозиторий).
2. Вкладка **Actions** → workflow **iOS build** → **Run workflow**.
3. Лог покажет ошибки компиляции, если они есть.

Сборка идёт с `CODE_SIGNING_ALLOWED=NO` и `-destination 'generic/platform=iOS Simulator'` — сертификаты не нужны. Это самый быстрый способ узнать, компилируется ли проект, не имея Mac.

> Для приватных репозиториев macOS-минуты расходуются с множителем ×10 от бесплатного лимита. Для публичных репозиториев минуты бесплатны. Если задача долго висит в очереди и отменяется с сообщением `The job was not acquired by Runner of type hosted`, значит на arm64-раннерах (`macos-15`, `macos-14`) нет свободной ёмкости — используйте Intel-раннер `macos-15-intel` (как в `ios-build.yml`) или повторите запуск позже.

## PWA на GitHub Pages

1. Settings → Pages → Source: **GitHub Actions**.
2. Push в `main` (или ручной запуск workflow).
3. Приложение будет доступно по адресу `https://<логин>.github.io/<репозиторий>/`.

Перед выкладкой workflow копирует `PolevayaPomosch/Resources/content.json` в `web/content.json`, поэтому контент правится в одном месте. Версия кэша service worker подставляется из SHA коммита — установленные приложения сами получат обновление, ничего не нужно менять вручную.

## TestFlight и App Store

Нужен [Apple Developer Program](https://developer.apple.com/programs/) ($99/год). Без него можно собирать только под симулятор.

### Что подготовить

1. **Bundle ID** — создайте в Certificates, Identifiers & Profiles (например, `org.example.PolevayaPomosch`; замените `org.example` на свой домен).
2. **Приложение в App Store Connect** — My Apps → «+» → New App, укажите Bundle ID.
3. **Сертификат распространения** — Apple Distribution (`.cer` → экспорт в `.p12` с паролем).
4. **Provisioning profile** — App Store, привязанный к Bundle ID и сертификату.
5. **Team ID** — в Membership.

### Секреты репозитория

Settings → Secrets and variables → Actions → **Secrets**. Полный список с типами — ниже, в разделе о workflow.
### Workflow архивации

Готовый workflow — `.github/workflows/ios-release.yml` (кнопка **Run workflow**). Он:

1. проверяет наличие секретов подписи;
2. без секретов собирает **неподписанный** архив (проверка конфигурации, ключи не нужны);
3. с секретами импортирует `.p12` и профиль, собирает подписанный архив, экспортирует `.ipa`;
4. загружает `.ipa` в TestFlight через App Store Connect API (`xcrun altool --apiKey/--apiIssuer`);
5. сохраняет `.ipa` артефактом на 90 дней.

Секреты и переменные для этого workflow:

| Имя | Тип | Содержимое |
| --- | --- | --- |
| `BUILD_CERTIFICATE_BASE64` | секрет | `.p12` в base64 |
| `P12_PASSWORD` | секрет | пароль от `.p12` |
| `PROVISIONING_PROFILE_BASE64` | секрет | `.mobileprovision` в base64 |
| `PROVISIONING_PROFILE_NAME` | секрет | имя профиля из Developer Portal |
| `KEYCHAIN_PASSWORD` | секрет | любой временный пароль |
| `ASC_KEY_ID` | секрет | Key ID из App Store Connect API |
| `ASC_ISSUER_ID` | секрет | Issuer ID |
| `ASC_KEY_P8` | секрет | `.p8` в base64 |
| `APPLE_TEAM_ID` | переменная | Team ID (10 символов) |
| `BUNDLE_ID` | переменная | ваш Bundle ID, по умолчанию `org.example.PolevayaPomosch` |

На Windows base64 можно получить так:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("distribution.p12"))
```

Пошаговая инструкция со скриншот-планом и ссылками — [`appstore/README.md`](appstore/README.md), тексты для карточки — [`appstore/ru.md`](appstore/ru.md). Для регулярной подписи удобнее [fastlane match](https://docs.fastlane.tools/actions/match/) — сертификаты хранятся в отдельном приватном репозитории и не попадают в секреты вручную.

### После загрузки

1. App Store Connect → TestFlight → дождитесь обработки сборки.
2. Добавьте тестировщиков (внутренних — до 100 человек, без ревью).
3. Для App Store заполните карточку: иконка, скриншоты, описание, политика конфиденциальности, категория «Медицина» или «Образование».
4. В описании и на первом экране — дисклеймер: учебный материал, не заменяет очный курс и медицинскую помощь.
5. Учтите правило **1.4.1** App Review Guidelines: медицинские приложения проверяются строже, заявления о пользе должны быть обоснованы, а контент — проверен специалистом.

## Ограничения

- CI не проверяет UI и не запускает приложение — только компиляцию.
- Скриншоты для App Store снимаются вручную в симуляторе (нужен Mac) или через сервисы вроде fastlane snapshot на macOS-раннере.
- Секреты нельзя коммитить в репозиторий; при утечке отзовите сертификат и профиль в Apple Developer.
