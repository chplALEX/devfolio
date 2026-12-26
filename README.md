# DevFolio

The developer portfolio of Alex Elpern, built with Flutter from one codebase for Web, Android and iOS.

<p align="center">
  <img src="docs/screenshots/home_desktop.png" alt="Home page on desktop, light theme" height="380">
  &nbsp;&nbsp;
  <img src="docs/screenshots/home_phone.png" alt="Home page on a phone, dark theme" height="380">
</p>

## Status

| Platform | Status |
|---|---|
| Web | [chplalex.github.io/devfolio](https://chplalex.github.io/devfolio/) shows a "Coming soon" page for now |
| Android | Not published yet |
| iOS | Not published yet |

I am working on the new version in the [`dev`](https://github.com/chplALEX/devfolio/tree/dev) branch. The screenshots above are from it.

## Features

- Five sections on one page: Home, About, Skills, Projects and Contact
- Separate layouts for phones, tablets and desktops that follow the window size
- Light and dark themes, with the choice saved between visits
- Texts kept in a JSON table, separate from the code, ready for more languages (English for now)

## Tech stack

- Flutter 3.50.4 and Dart
- [provider](https://pub.dev/packages/provider) for UI state and [get_it](https://pub.dev/packages/get_it) for dependency injection
- Unit and widget tests, including layout tests for different screen sizes
- GitHub Actions and GitHub Pages for the web version

## Run it locally

The Flutter version is pinned with [FVM](https://fvm.app), so install FVM first.

```bash
git clone -b dev https://github.com/chplALEX/devfolio.git
cd devfolio
fvm install
fvm flutter pub get
fvm flutter run -d chrome
```

Run the tests:

```bash
fvm flutter test
```

## Project structure

| Folder | Contents |
|---|---|
| `lib/app` | Theme, sizes, constants, localization, dependency injection |
| `lib/data` | Loading of texts and projects |
| `lib/provider` | UI state: theme, drawer, page scroll |
| `lib/sections` | The page sections, with phone, tablet and desktop variants |
| `lib/widget` | Shared widgets |
| `assets/tables` | All texts shown in the app |

## Author

Alex Elpern, Flutter and Android developer: [LinkedIn](https://www.linkedin.com/in/alex-elpern/) · [GitHub](https://github.com/chplALEX)

## Credits

This project started as a fork of [mhmzdev/devfolio](https://github.com/mhmzdev/devfolio) by Muhammad Hamza. Thank you for the original work!

## License

MIT, see [LICENSE.md](LICENSE.md).
