# CI: сборка и публикация

В проекте два workflow:

| Файл | Что делает | Что нужно |
| --- | --- | --- |
| `.github/workflows/ios-build.yml` | Собирает SwiftUI-проект под симулятор без подписи на macOS-раннере | Только репозиторий GitHub |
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

Перед выкладкой workflow копирует `PolevayaPomosch/Resources/content.json` в `web/content.json`, поэтому контент правится в одном месте.

## TestFlight и App Store

Нужен [Apple Developer Program](https://developer.apple.com/programs/) ($99/год). Без него можно собирать только под симулятор.

### Что подготовить

1. **Bundle ID** — создайте в Certificates, Identifiers & Profiles (например, `org.example.PolevayaPomosch`; замените `org.example` на свой домен).
2. **Приложение в App Store Connect** — My Apps → «+» → New App, укажите Bundle ID.
3. **Сертификат распространения** — Apple Distribution (`.cer` → экспорт в `.p12` с паролем).
4. **Provisioning profile** — App Store, привязанный к Bundle ID и сертификату.
5. **Team ID** — в Membership.

### Секреты репозитория

Settings → Secrets and variables → Actions:

| Секрет | Содержимое |
| --- | --- |
| `BUILD_CERTIFICATE_BASE64` | `base64 -i distribution.p12` (без переносов строк) |
| `P12_PASSWORD` | пароль от `.p12` |
| `PROVISIONING_PROFILE_BASE64` | `base64 -i profile.mobileprovision` |
| `KEYCHAIN_PASSWORD` | любой временный пароль для CI-keychain |
| `TEAM_ID` | Apple Team ID |
| `APPLE_ID` | Apple ID разработчика |
| `APP_SPECIFIC_PASSWORD` | пароль приложения для загрузки (appleid.apple.com) |

На Windows base64 можно получить так:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("distribution.p12"))
```

### Пример шагов сборки и загрузки

Добавьте отдельный workflow (например, `ios-release.yml`) с ручным запуском:

```yaml
name: iOS release
on: workflow_dispatch

jobs:
  testflight:
    runs-on: macos-15
    steps:
      - uses: actions/checkout@v4

      - name: Import certificate and profile
        env:
          CERT: ${{ secrets.BUILD_CERTIFICATE_BASE64 }}
          CERT_PASSWORD: ${{ secrets.P12_PASSWORD }}
          PROFILE: ${{ secrets.PROVISIONING_PROFILE_BASE64 }}
          KEYCHAIN_PASSWORD: ${{ secrets.KEYCHAIN_PASSWORD }}
        run: |
          KEYCHAIN=$RUNNER_TEMP/app-signing.keychain-db
          security create-keychain -p "$KEYCHAIN_PASSWORD" "$KEYCHAIN"
          security set-keychain-settings -lut 21600 "$KEYCHAIN"
          security unlock-keychain -p "$KEYCHAIN_PASSWORD" "$KEYCHAIN"
          echo "$CERT" | base64 --decode > "$RUNNER_TEMP/cert.p12"
          security import "$RUNNER_TEMP/cert.p12" -k "$KEYCHAIN" -P "$CERT_PASSWORD" -T /usr/bin/codesign
          security set-key-partition-list -S apple-tool:,apple: -k "$KEYCHAIN_PASSWORD" "$KEYCHAIN"
          mkdir -p ~/Library/MobileDevice/Provisioning\ Profiles
          echo "$PROFILE" | base64 --decode > ~/Library/MobileDevice/Provisioning\ Profiles/profile.mobileprovision
          security list-keychains -d user -s "$KEYCHAIN"

      - name: Archive
        run: |
          xcodebuild archive \
            -project PolevayaPomosch.xcodeproj \
            -scheme PolevayaPomosch \
            -configuration Release \
            -destination 'generic/platform=iOS' \
            -archivePath build/PolevayaPomosch.xcarchive \
            DEVELOPMENT_TEAM=${{ secrets.TEAM_ID }} \
            CODE_SIGN_STYLE=Manual \
            PROVISIONING_PROFILE_SPECIFIER="Polevaya Pomosch App Store"

      - name: Export IPA
        run: |
          cat > ExportOptions.plist <<PLIST
          <?xml version="1.0" encoding="UTF-8"?>
          <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
          <plist version="1.0">
          <dict>
            <key>method</key><string>app-store-connect</string>
            <key>teamID</key><string>${{ secrets.TEAM_ID }}</string>
            <key>uploadSymbols</key><true/>
          </dict>
          </plist>
          PLIST
          xcodebuild -exportArchive \
            -archivePath build/PolevayaPomosch.xcarchive \
            -exportPath build/ipa \
            -exportOptionsPlist ExportOptions.plist

      - name: Upload to TestFlight
        env:
          APPLE_ID: ${{ secrets.APPLE_ID }}
          APP_SPECIFIC_PASSWORD: ${{ secrets.APP_SPECIFIC_PASSWORD }}
        run: |
          xcrun altool --upload-app \
            -f build/ipa/PolevayaPomosch.ipa \
            -t ios \
            --apple-id "$APPLE_ID" \
            --password "$APP_SPECIFIC_PASSWORD"
```

Замените имя профиля (`PROVISIONING_PROFILE_SPECIFIER`) на своё. Для регулярной подписи удобнее [fastlane match](https://docs.fastlane.tools/actions/match/) — сертификаты хранятся в отдельном приватном репозитории и не попадают в секреты вручную.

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
