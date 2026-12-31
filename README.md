# SummitTrail (Summora)

Turn everyday steps into extraordinary mountain adventures.

SummitTrail converts real-world walking — steps counted by your phone's motion
sensor — into progress along virtual mountain expeditions: Everest Base Camp,
the Annapurna Circuit, Langtang Valley, the Manaslu Circuit, plus custom
distance challenges. Reach a checkpoint's kilometre mark and it unlocks as a
digital trail postcard with that location's story.

## Features

- **Home dashboard** — today's steps ring, distance, active expedition hero
  card, latest milestone, lifetime stats.
- **Explore** — searchable/filterable expedition catalogue (real-world treks
  and custom challenges) with difficulty, distance, duration and elevation.
- **Expedition details** — parallax cover photo, at-a-glance stats, full route
  timeline, sticky *Start Expedition* CTA.
- **My Journey** — a living topographic trail map: winding route over contour
  lines, completed (pine check), current position (pulsing amber pin) and
  locked checkpoints, with travelled/remaining stats.
- **Checkpoint postcards** — full-screen modal when a checkpoint unlocks:
  photo, stamp badge, location story, elevation and milestone distance.
- **Completion celebration** — finishing screen with distance, duration and
  checkpoint count.
- **History** — last-14-days activity chart, expedition history, and the
  achievements trophy case.
- **Profile & settings** — lifetime stats banner, daily step-goal and stride
  length settings, sensor status, demo walk simulator, data reset.
- **Achievements** — First Steps, First Expedition, First Checkpoint,
  10/50/100/250 km, First Finish.

## How progress works

1. Start an expedition from Explore.
2. Walk in real life. Steps from the device step-counter sensor are converted
   to kilometres using your stride length (default 75 cm).
3. Distance accumulates against the active expedition; crossing a
   checkpoint's kilometre mark unlocks it.
4. Reaching the total distance completes the expedition and saves it to your
   history.

Progress is stored locally on-device (SharedPreferences) — no account or
server in this version.

## Tech

- Flutter (Dart), Material 3, `google_fonts` (Fraunces + Inter)
- `pedometer` for step counting, `permission_handler` for activity-recognition
- `shared_preferences` for local persistence
- Platforms: Android and iOS

## Run

```bash
flutter pub get
flutter run          # Android device/emulator or iOS simulator (Mac)
flutter build apk --debug
flutter test
```

> **iOS builds require a Mac** with Xcode. The iOS project in `ios/` is
> configured (including `NSMotionUsageDescription` for step counting) and
> ready to build there.

> **Testing without a step sensor:** emulators/desktops usually have no
> pedometer. Use *Simulate +1,000 steps* on Home/Journey, or the
> +1k/+5k/+15k buttons in Profile → Testing & demo.

## Project layout

Feature-first structure (all app code is Dart):

```
lib/
  main.dart                  bootstrap only
  app.dart                   MaterialApp + onboarding gate
  core/
    constants/               app_colors, app_strings, app_assets (image URLs)
    theme/app_theme.dart     alpine theme & typography (Deep Pine / Terracotta)
    routing/app_router.dart  4-tab shell + checkpoint/completion overlay queue
    utils/formatters.dart    km / number / date formatting
    widgets/                 topo background, logo, photos, stat ring, pills
  data/
    models/                  expedition_model, run_record, achievement_model
    repositories/            expedition catalogue + app_controller (state)
    local/storage_keys.dart
  features/
    onboarding/              welcome pager -> sign-in (first launch)
    authentication/          local sign-in (form, service, provider)
    home/                    dashboard (header, expedition & activity cards)
    explore/                 catalogue, category screens, expedition detail
    journey/                 topographic trail map, checkpoint postcards,
                             completion celebration, checkpoint timeline
    activity/                step service, 14-day chart, activity screen
    achievements/            trophy case grid + full screen
    history/                 expedition history (+ activity & achievements)
    profile/                 header + photo, edit profile, postcard customizer,
                             clubs section, stats banner, settings screen
    social/                  trekker search, person postcards (yours reflects
                             your customisation), secret-code clubs with
                             leader kick, individuals/clubs leaderboard
  shared/
    widgets/                 bottom navigation, expedition card, buttons
    extensions/
assets/
  images/{mountains,expeditions,checkpoints,achievements,onboarding}/
  icons/app_icon.png  fonts/  animations/
```

First launch shows onboarding → sign-in (local only, no server), then the
5-tab app: Home · Explore · My Journey (middle) · Social · Profile.
History (activity, expedition history, achievements) lives inside Profile.
Social lets you search trekkers and view their postcards — searching
yourself shows your own postcard, customised from Profile (theme, quote,
cover photo, shown stats/badges). Clubs are created with a secret code;
leaders can kick members. The leaderboard ranks individuals and clubs by
total steps.

The project lives in `D:\Summora`. Build output lands in `build/` inside the
project.
