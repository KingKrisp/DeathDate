# DeathDate (iOS + WidgetKit)

A minimalist *Memento Mori* life-countdown iOS app with Lock Screen, Home Screen, and StandBy Mode widgets — 100% free, local-only, and zero subscriptions.

## Features
- **Live Life Countdown**: Real-time ticking countdown in days, years, hours, minutes, and seconds, plus life percentage elapsed.
- **Custom Lifespan Predictions**: Estimate lifespan from lifestyle factors (smoking, exercise, sleep, diet, stress, alcohol) or set a custom target age.
- **Lock Screen, Home Screen & StandBy Widgets**:
  - **Life Countdown Widget**: `accessoryCircular`, `accessoryRectangular`, `accessoryInline`, `systemSmall` (StandBy-ready), `systemMedium`, `systemLarge`.
  - **Life Progress Ring Widget**: `accessoryCircular`, `accessoryRectangular`, `systemSmall`.
  - Automatically refreshes hourly + at midnight so the countdown never goes stale.
- **Desk Clock Mode**: Full-screen, always-on minimalist bedside/desk countdown clock.
- **Life in Weeks Grid**: Classic Memento Mori dot matrix (52 weeks per row).
- **Memento Mori Alerts**: Customizable daily local notifications with Stoic reminders.
- **Philosophy Insights**: Curated Stoic quotes & daily reflection prompts.

## Run on Your iPhone (Xcode on Mac)

1. Clone this repository on your Mac and open `DeathDate.xcodeproj` in Xcode (Xcode 15+ / iOS 17+).
   - *(Optional)* If you prefer regenerating the project with XcodeGen: `brew install xcodegen && xcodegen generate`.
2. In Xcode, select the **DeathDate** project in the left navigator:
   - Under **Signing & Capabilities** for the **DeathDate** target, select your **Team** (your personal Apple ID works for free!) and change the Bundle Identifier if needed (e.g. `com.yourname.deathdate`).
   - Repeat for the **DeathDateWidgets** target (e.g. `com.yourname.deathdate.widgets`).
   - Make sure both targets share the same **App Group** (default: `group.com.kingkrisp.deathdate`; if you change it, update `AppGroup.identifier` in `Shared/LifeProfile.swift`).
3. Connect your iPhone, select it as the run destination, and press **Cmd + R** (`Run`).
4. On your iPhone, add the **DeathDate** widgets to your Lock Screen, Home Screen, or StandBy Mode.
