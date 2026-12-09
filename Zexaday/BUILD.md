# ZEXADAY — сборка под iOS 15

Проект полностью офлайн: ни одного сетевого вызова, данные живут в `UserDefaults`
(`zexaday.transactions`, `zexaday.lessons`). Никаких разрешений (камера, контакты, уведомления) не нужно.

```
Zexaday/
  project.yml             Spec XcodeGen (таргет iOS 15.0, SwiftUI, без storyboard)
  Support/Info.plist       Display name ZEXADAY, портрет, Dark, UILaunchScreen
  Sources/ZexadayApp.swift  @main (его не было в архиве — без него проект не собирается)
  Sources/ContentView.swift UI + AppStore
  Assets.xcassets/         GreyWaves.imageset (фон) + AppIcon.appiconset (18 иконок, сделаны из фона)
```

## Вариант A — руками в Xcode (без внешних тулз)

1. Xcode → File → New → Project → iOS → App.
2. Product Name `Zexaday`, Interface **SwiftUI**, Language **Swift**, Deployment Target **15.0**, Storage «None».
3. Удалить созданные `ContentView.swift` и `ZexadayApp.swift` (Reference → Move to Trash, не Remove Folder).
4. Drag&-drop сюда `Sources/ContentView.swift`, `Sources/ZexadayApp.swift` (галочка Copy items if needed).
5. Drag&-drop `Assets.xcassets` в проект, если Xcode свой создал — заменить файлы внутри, а в target →
   Build Settings → `Asset Catalog Target` оставить один каталог.
6. Target → General: Display Name `ZEXADAY`, Bundle Identifier свой (например `com.<ты>.zexaday`).
7. ⌘R на симуляторе — должно поехать. Для телефона: Signing & Capabilities → Team → свой Apple ID.

## Вариант B — XcodeGen + xcodebuild (для CI или если не хочешь тыкать в GUI)

```bash
brew install xcodegen
cd Zexaday
xcodegen generate
xcodebuild -project Zexaday.xcodeproj -scheme Zexaday \
  -sdk iphoneos -configuration Release \
  CODE_SIGN_IDENTITY="Apple Development" DEVELOPMENT_TEAM=<TEAM_ID> \
  -allowProvisioningUpdates build
```

## Подпись / установка на его iPhone 15.8.4

- TrollStore (TrollRestore уже на `D:\`): собрать `.app`, заархивировать в `.ipa`
  (`Payload/Zexaday.app` в корне zip) и поставить через TrollStore — подпись не нужна, ставится как есть.
- Free Apple ID: Xcode сам подпишет, но профиль живёт 7 дней и максимум 3 приложения.
- Sideloadly / AltStore: нужен `.ipa` + Apple ID, сертификат платный ($99) снимает лимит 7 дней.

## Что проверено, а что нет

Проверено статически: состав, имена API против iOS 15 SDK, отсутствие `@main` в исходном архиве,
совместимость `Assets.xcassets`, размеры иконок (1024 без альфы, все слоты заполнены).
**Не проверено: компиляция.** На этой машине нет macOS/Xcode и даже Swift-тулчейна, поэтому
`swiftc` не запускался — первая сборка в Xcode может дать точечные ошибки, и это нормально для
переноса с чужой машины. Места, где обычно спотыкаются:

- `Color(white:)`, `Button(_:role:)`, `.buttonStyle(.plain)`, `.navigationViewStyle(.stack)` — iOS 15+;
  если Xcode подставит deployment target 13/14,эти API не компилируются. Держи 15.0.
- `Date.FormatStyle()` в шапке «Деньги» — iOS 15+.
- `Image("GreyWaves")` требует, чтобы в проекте был ровно один asset-каталог с этим именем.

## Что я поправил в его коде (не стиль, а поведение)

- Добавлено `@main` — без него не собиралось вообще.
- «Добавить доход» и «Добавить расход» теперь открывают редактор с уже выбранным типом
  (было: обе кнопки открывали форму с «Расход»).
- Клик по уроку открывает редактор **этого** слота с его предметом и временем (было: всегда 1-й урок
  и пустые поля, то есть править и удалять конкретный урок было нельзя).
- Кнопка «+» на странице уроков берёт первый свободный номер, а не первый слот.
- Операцию можно удалить (долгий тап по строке → «Удалить»); раньше историю нельзя было почистить.
- `UserDefaults`-ключи переименованы с `blackday.*` на `zexaday.*`.
