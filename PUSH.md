# Как получить .ipa без мака

Никакой маке этот проект не нужен: сборку делает macOS-раннер GitHub Actions, мы получаем готовый `Zexaday.ipa`.
Нужен только аккаунт на github.com (бесплатный) и браузер.

## Шаги

1. github.com → New repository → имя `zexaday` → Public → Create repository.
2. На странице репо → «uploading an existing file» → перетащить **содержимое** этой папки целиком:
   директорию `Zexaday` и директорию `.github` (обе сразу, не поодиночке). Commit.
3. Ветка main должна обновиться — workflow запустится сам (файл `.github/workflows/build-ipa.yml`).
   Если не запустился: вкладка Actions → «build-ipa» → Run workflow.
4. Дождаться зелёной галочки (~4–7 минут), открыть run → внизу раздел Artifacts → **Zexaday-ios15-ipa** → скачать.
5. Распаковать zip артефакта, внутри `Zexaday.ipa` → кинуть на телефон → открыть через TrollStore.

## Что делает раннер

`brew install xcodegen` → `xcodegen generate` (делает Zexaday.xcodeproj из project.yml) →
`xcodebuild -sdk iphoneos ... CODE_SIGNING_ALLOWED=NO` → `codesign --sign -` (ad-hoc) → `Payload/Zexaday.app` → zip = .ipa.

## Подводные камни

- Подпись ad-hoc: поставить такое можно **только** через TrollStore (или переподписать платным сертификатом
  / Sideloadly с своим Apple ID). На обычный «скачать и встало» через Xcode-free signing это не рассчитано.
- Публичный репозиторий: файл лежит открыто. Если не хочешь публичности — делай Private, лимита минут
  на бесплатный тариф хватает (2000 compute-минут/месяц, macOS тарифицируется ×10, один прогон ~5 мин).
- Если run краснеет — открывай log и скидывай сюда последние 30 строк: правки в project.yml/Info.plist
  на моей стороне, пересобрать могу за минуту.
