# FateChanger (Kids Save Ocean) for iOS

FateChanger is the iOS app of **Kids Save Ocean**. The organization's core mission is to give children everywhere a voice about our planet's environment. It works toward that mission through its mobile app development, its work with the United Nations, and its exhibitions. Integral to that mission is giving teachers a platform to engage their students deeply in plastic ocean pollution and the closely related issue of sustainability.

The app turns that mission into things a student can do: learn about the problems, write letters to their government, vote on and campaign for new environmental policy, and watch the impact spread around the world.

## What the app does

The app has five tabs: **Home**, **Media**, **Dashboard**, **Resources** and **Map**.

- **Onboarding.** Introduces the app on first launch and asks whether the user is a student, a teacher or a supporter.
- **Home.** Picture cards lead to each part of the app: activism news, letter writing, the environmental policy campaign, the activist dashboard, the map of letter campaigns, and "share like a boss".
- **Write letters, multiply impact.** How-to pages explain how to write a letter and what to write about. **Country Contacts** gives the address of each country's head of state. The **Letter Tracker** records a mailed letter, which then shows up on the map.
- **Create new environmental policy** (Youth Citizen Initiative). This section has seven parts:
  - A video on how it works.
  - Seven steps to follow.
  - **Vote Now:** vote on the policy to push, with impact scores.
  - **Sign Up and update signatures:** join a campaign in your location and report collected signatures.
  - **Multiply your impact.**
  - **Track the Hijack:** follows a live campaign.
  - Golden rules for protesting.
- **Activist Dashboard.** Six tasks: research, write about plastic, write about climate, share the app, help create new laws, and take part in a protest. You pick a task with a dial and mark it done, and a "Radical Meter" fills up as you complete tasks. "How?" opens help for each task, and an **Action Alert** button lights up when there is something to act on now.
- **Map.** Shows total letters written and the number of countries reached, a map pin per country, and a Top 10 list. On wide screens the list shows next to the map.
- **Media and Resources.** Activism news and a teacher and student toolkit, shown as web pages.
- **Push notifications.** Each push has a target that tells the app what it's about:
  - `ActionAlert` lights up the Dashboard's Action Alert.
  - `NewsAndMedia` and `PolicyChange` badge the news card.
  - `NewHighScore` badges the map and opens its Top 10.
  - `SignatureCampaign` is for signature campaigns.

  A notification can also carry a link, and a time to live after which its badge goes away.

The app supports Dynamic Type, VoiceOver labels, and wide and foldable screens, including both screens of the iPhone Duo.

## Requirements

- Xcode 26 or later, with the Swift 6 language mode.
- iOS 17.0 or later, iPhone only.
- Firebase (Realtime Database, Auth and Cloud Messaging) through Swift Package Manager. Xcode resolves the packages when the project opens.
- `GoogleService-Info.plist` for the Firebase project, at the repository root. It is gitignored and must never be committed.

## Getting started

1. Clone the repository and open `KidsSaveOcean.xcodeproj`.
2. Put `GoogleService-Info.plist` at the repository root.
3. Select the **KidsSaveOcean** scheme and an iPhone simulator, then run.

The Debug build talks to the Firebase project in `GoogleService-Info.plist`. Signing up, voting, adding signatures and entering letters all write to that database. To try those flows on sample data, use the SwiftUI previews or `AppEnvironment.preview(seed:load:)` instead of the live client.

Launch arguments:

- `-onBoarding YES` skips onboarding.
- `-onBoarding NO` shows onboarding again.

## Architecture

The app is SwiftUI on Swift concurrency, with strict concurrency checking. It uses a simple model-view (MV) layout:

```
Firebase Realtime Database
  └─ FirebaseClient (actor, async one-shot reads)
       └─ Repositories: User, Countries, Policy, Campaign
            └─ @Observable @MainActor stores: UserStore, CampaignStore,
               CountriesStore, PolicyStore, LocationStore, NotificationStore
                 └─ SwiftUI views (+ small screen models for multi-step screens)
```

- **`AppEnvironment`** owns the client, the stores and network reachability. `.appEnvironment(_:)` injects them into the SwiftUI environment.
- **`FateChangerApp`** is the `@main` entry. It shows onboarding or the `TabView`, with one `NavigationStack` per tab. `AppDelegate`, attached with `@UIApplicationDelegateAdaptor`, sets up Firebase and push.
- **`Router`** holds the selected tab, each tab's navigation path and the sheet. Deep links from notifications go through it.
- **`NotificationStore`** keeps the notifications the app still badges. `NotificationCenterBridge` is the `UNUserNotificationCenter` delegate.
- **Models** are `Sendable` value types that decode the database's field names.

### Project layout

| Folder | Contents |
| --- | --- |
| `KidsSaveOcean/SwiftUI + MVVM/` | Screens by feature (`Home`, `Dashboard`, `Map`, `NewPolicy`, …), plus `App/` (entry, router, tabs) and `Shared/` |
| `KidsSaveOcean/Stores/` | `AppEnvironment` and the stores |
| `KidsSaveOcean/Networking/` | `FirebaseClient`, repositories, database paths |
| `KidsSaveOcean/ViewModel/` | Models (user, country contacts, policies, campaigns, locations) |
| `KidsSaveOcean/Utils/` | Notifications, configuration, reachability, sharing |
| `KidsSaveOcean/Preview Content/` | Sample data and an in-memory Firebase client for previews (Debug only) |
| `KidsSaveOceanTests/` | Unit tests (Swift Testing) |
| `KidsSaveOceanUITests/` | UI smoke test (XCTest) |

## Tests

```bash
xcodebuild -project KidsSaveOcean.xcodeproj -scheme KidsSaveOcean -destination 'platform=iOS Simulator,name=iPhone 17 Pro' test
```

- The unit tests cover:
  - model decoding, using fixtures with the database's field names
  - the repositories, against a fake Firebase client
  - the stores, the screen models, the router and notification handling
- The UI smoke test launches the app and visits every tab.

## Push notifications

Notifications go through Firebase Cloud Messaging. Every device subscribes to the topic `all`. Two scripts at the repository root send them.

Both scripts need Python 3.9+ and these packages:

```bash
pip3 install requests google-auth
```

**`send_push_notification.py`** sends one notification through the FCM HTTP v1 API. It needs a Firebase service account JSON file, and sends to the project named in that file.

```bash
./send_push_notification.py --target ActionAlert --title 'Action Alert' --text 'Write today' --time_to_live 1d --device <FCM token> --credentials kids-save-ocean-….json
```

- Targets can be given by name or by number: `PolicyChange` (0), `ActionAlert` (1), `NewsAndMedia` (2), `NewHighScore` (3), `SignatureCampaign` (4).
- Optional flags: `--link`, and `--time_to_live` (for example `30m`, `1h30m`, `2w`; at most 4 weeks).
- `--broadcast` sends to every installed app and asks for confirmation first.
- `--dry-run` prints the message without sending it. `--validate-only` asks FCM to check the message without delivering it.
- Service account files are gitignored (`kids-save-ocean-*.json`) and must never be committed.

**`send_test_notifications.py`** sends one notification of every type to a single device (through the script above) or to a booted simulator (with `xcrun simctl push`, no credentials needed). It never broadcasts.

```bash
./send_test_notifications.py --simulator
./send_test_notifications.py --device <FCM token> --dry-run
```

The app prints its FCM token at launch, as "Firebase registration token: …".

## Contributing

- Work on a branch and open a pull request against `master`.
- New screens are SwiftUI views that read stores from the environment. Add a `#Preview` (inside `#if DEBUG`) with sample data, and tests for any logic.
- Keep layouts working at large text sizes and on wide or foldable screens.
- Never commit `GoogleService-Info.plist` or service account files.
