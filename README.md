# Dear Day

One bright, private app for the whole day: what you plan, how long it really takes, how it felt, what you spend, what you save for and what you eat. It is made for an Android tablet with a pen, and runs on Android phones and Windows too.

![The day with its activities and tasks, on a tablet](docs/pictures/day.webp)

| | |
|---|---|
| ![Money, with the months side by side](docs/pictures/money.webp) | ![Goals and their months](docs/pictures/goals.webp) |
| ![Food, down to choline and selenium](docs/pictures/food.webp) | ![Reflections on parchment](docs/pictures/reflect.webp) |

Everything in these pictures is made up.

## What it does

- **Activity**: routines, reminders where you want them, a day, a week and a month at a glance.
- **Time**: three guesses for a task become one estimate (PERT) and a plan that goes around your day.
- **Reflect**: write with a pen or a keyboard, draw, and add how you felt.
- **Money**: say or write one sentence for each entry. One account, one card, repeating payments.
- **Goals**: how much to save each month to have something by the month you choose.
- **Food**: about 28,000 foods and products, photos and barcodes, 38 values from calories to selenium, targets for you.

## Private by design

Everything stays on your device. There is no account, no server and no advertising. The Android app does not even have the right to use the internet. A backup is one file that you save where you want.

## Download

Finished versions are on the [releases page](../../releases). Until there is one, the app is still being tested.

## For developers

Flutter 3.50.4, Riverpod and Drift with SQLite.

```
flutter pub get --enforce-lockfile
tool/get_onnx.sh      # once, the library for the photo model's tests
flutter analyze
flutter test
```

`docs/DECISIONS.md` says why things are as they are, `docs/RELEASE.md` how a version is released.

Food values: Indian Food Composition Tables 2017, USDA FoodData Central and Open Food Facts (Open Database License). Font: Anek Latin (SIL Open Font License). All other parts are listed in the app under "Licences" in Settings.
