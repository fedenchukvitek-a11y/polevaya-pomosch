# Публикация в App Store и TestFlight — чек-лист

Что нужно сделать по шагам. Тексты для полей — в [`ru.md`](ru.md).
Про подпись и секреты — в [`../CI.md`](../CI.md).

## 0. Что уже готово

- SwiftUI-проект компилируется в GitHub Actions (`iOS build`, Xcode 16.4, `BUILD SUCCEEDED`).
- Workflow архивации и загрузки: `.github/workflows/ios-release.yml`.
- Публичные страницы для App Store Connect:
  - поддержка — `https://fedenchukvitek-a11y.github.io/polevaya-pomosch/support.html`
  - конфиденциальность — `https://fedenchukvitek-a11y.github.io/polevaya-pomosch/privacy.html`
- Тексты описания, ключевых слов, промо, заметки для ревью — `ru.md`.

## 1. Apple Developer Program

1. Зарегистрируйте аккаунт: <https://developer.apple.com/programs/> — 99 $/год.
2. Включите двухфакторную аутентификацию для Apple ID.
3. Запомните **Team ID** (10 символов) — он есть в <https://developer.apple.com/account> → Membership.

Без этой подписки TestFlight и App Store недоступны.

## 2. Свой Bundle ID

Сейчас в проекте заглушка `org.example.PolevayaPomosch`. Замените на своё, например `ru.fedenchuk.polevaya`:

1. <https://developer.apple.com/account/resources/identifiers> → **+** → App IDs → App.
2. Bundle ID → Explicit → впишите выбранный.
3. В файле `PolevayaPomosch.xcodeproj/project.pbxproj` замените все `org.example.PolevayaPomosch` на свой ID (или сделайте это в Xcode: таргет → General → Bundle Identifier).
4. В GitHub: **Settings → Secrets and variables → Actions → Variables** → добавьте `BUNDLE_ID` и `APPLE_TEAM_ID`.

## 3. Сертификат и профиль

Нужны три вещи: сертификат распространения (`.p12`), профиль распространения (`.mobileprovision`) и их пароли.

1. На Mac: Xcode → Settings → Accounts → ваша Team → **Manage Certificates** → **+** → *Apple Distribution*.
2. Экспортируйте сертификат из «Связки ключей» в `.p12` с паролем.
3. Создайте профиль: <https://developer.apple.com/account/resources/profiles> → **+** → *App Store Connect* → выберите App ID и сертификат.
4. Переведите файлы в base64:

   ```bash
   base64 -i Certificates.p12 | pbcopy
   base64 -i Profile.mobileprovision | pbcopy
   ```

5. Добавьте секреты в GitHub (**Settings → Secrets and variables → Actions → Secrets**):

   | Секрет | Что положить |
   | --- | --- |
   | `BUILD_CERTIFICATE_BASE64` | содержимое `.p12` в base64 |
   | `P12_PASSWORD` | пароль от `.p12` |
   | `PROVISIONING_PROFILE_BASE64` | содержимое `.mobileprovision` в base64 |
   | `PROVISIONING_PROFILE_NAME` | имя профиля (как в Developer Portal, без расширения) |
   | `KEYCHAIN_PASSWORD` | любой случайный пароль, например `openssl rand -hex 16` |

Без сертификата на macOS и без этих секретов собрать подписанный архив нельзя.

## 4. Ключ App Store Connect API (для загрузки из CI)

1. <https://appstoreconnect.apple.com> → **Users and Access** → **Integrations** → **App Store Connect API**.
2. Создайте ключ с ролью *App Manager*, скачайте `.p8` (скачивается один раз).
3. Добавьте секреты:

   | Секрет | Значение |
   | --- | --- |
   | `ASC_KEY_ID` | Key ID ключа (10 символов) |
   | `ASC_ISSUER_ID` | Issuer ID (UUID над таблицей ключей) |
   | `ASC_KEY_P8` | файл `.p8` в base64: `base64 -i AuthKey_XXXX.p8` |

## 5. Приложение в App Store Connect

1. <https://appstoreconnect.apple.com> → **My Apps** → **+** → New App.
2. Платформа iOS, название «Полевая помощь: КУЛАК», основной язык — русский, Bundle ID — ваш, SKU — например `polevaya-pomosch-1`.
3. Заполните поля из `ru.md`: подзаголовок, промотекст, описание, ключевые слова, категории, возрастной рейтинг 12+.
4. **App Privacy**: выберите *Data Not Collected*.
5. Укажите Support URL и Privacy Policy URL (см. выше).
6. Загрузите скриншоты iPhone 6,9″ и 6,5″ (как снимать — в `ru.md`).

## 6. Сборка и TestFlight

1. GitHub → **Actions** → **iOS release** → **Run workflow**.
2. С секретами сборка подпишется, экспортирует `.ipa` и загрузит его в TestFlight.
3. Без секретов workflow соберёт архив без подписи — это только проверка конфигурации.
4. В App Store Connect → TestFlight появится сборка после обработки (5–30 минут).
5. Добавьте себя во **Internal Testing** (до 100 человек, без ревью), проверьте на iPhone.
6. Для внешнего тестирования нужна короткая проверка Apple (обычно 1–2 дня).

## 7. Отправка на ревью

1. Заполните **App Review Information** текстом из `ru.md` (демо-аккаунт не нужен).
2. Проверьте, что в приложении виден дисклеймер и источники: вкладка «Инструменты» → «О приложении».
3. **Add for Review** → ответьте на вопросы про шифрование (приложение не использует шифрование) → **Submit**.
4. Ревью обычно 1–3 дня. Частая причина отказа для медицинских приложений — Guideline 1.4.1: неточные советы или отсутствие оговорки. У нас оговорка есть в описании, в приложении и на странице поддержки.

## 8. Что проверить перед отправкой

- [ ] Bundle ID заменён, `BUNDLE_ID` и `APPLE_TEAM_ID` заданы.
- [ ] Иконка 1024×1024 без прозрачности (сейчас в `Assets.xcassets` заглушка — замените).
- [ ] Скриншоты сняты на iPhone 16 Pro Max и 11 Pro Max.
- [ ] Возрастной рейтинг 12+, App Privacy — Data Not Collected.
- [ ] Ссылки поддержки и политики открываются.
- [ ] Контент просмотрен инструктором (для медицинских приложений это важно и для качества, и для ревью).
