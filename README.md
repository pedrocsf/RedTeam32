<div align="center">

<img src="docs/assets/logo.png" alt="RedTeam32 logo" width="128" height="128" />

# RedTeam32

### A serial console for mobile pentesting through an external microcontroller, with an AI assistant.

**Plug an ESP32 into your phone over OTG, talk to it in a terminal-style console, and ask Gemini what to run next.**

[![Flutter](https://img.shields.io/badge/Flutter-Dart_3.9-02569b?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev/)
[![Android](https://img.shields.io/badge/Android-USB_OTG-3ddc84?style=flat-square&logo=android&logoColor=white)](#quick-start)
[![ESP32](https://img.shields.io/badge/ESP32-Marauder-e7352c?style=flat-square&logo=espressif&logoColor=white)](#usage)
[![Gemini](https://img.shields.io/badge/Gemini-3.5_Flash--Lite-8e75b2?style=flat-square&logo=googlegemini&logoColor=white)](#the-ai-assistant)
[![Languages](https://img.shields.io/badge/i18n-English_%7C_Portugu%C3%AAs-0f172a?style=flat-square)](#features)

[Screenshots](#screenshots) · [Features](#features) · [Quick start](#quick-start) · [Usage](#usage) · [The AI assistant](#the-ai-assistant) · [Architecture](#architecture) · [Privacy](#privacy) · [Contributing](#contributing)

</div>

<br />

RedTeam32 is a Flutter app that connects your phone to a microcontroller, such as an ESP32 running a serial-driven firmware like Marauder, through a USB OTG cable. It shows a serial console where you send commands and read the device's replies, and it offers an optional assistant, powered by the Gemini API, that helps you interpret output and write commands.

It was developed by researchers at the Wireless Intelligent Networks and Advanced Services Center of Excellence of the Universidade Federal de Goiás (CERISE-UFG).

> [!IMPORTANT]
> RedTeam32 is a security tool. Use it only on networks and devices you own or are explicitly authorized to test.

## Screenshots

<table>
  <tr>
    <td align="center"><img src="docs/assets/screenshots/devices.png" alt="Device list ready to connect" width="200" /><br /><b>Devices</b></td>
    <td align="center"><img src="docs/assets/screenshots/console.png" alt="Serial console showing an access point scan" width="200" /><br /><b>Console</b></td>
    <td align="center"><img src="docs/assets/screenshots/assistant.png" alt="Assistant suggesting a command" width="200" /><br /><b>Assistant</b></td>
    <td align="center"><img src="docs/assets/screenshots/settings.png" alt="Settings with API key and language" width="200" /><br /><b>Settings</b></td>
  </tr>
</table>

<sub>Captured from the demo build, with a simulated device and assistant.</sub>

## Features

- **Serial console over USB OTG.** Scan for attached devices, connect at 115200 baud (8 data bits, no parity, 1 stop bit) and exchange commands with the microcontroller.
- **Connection at a glance.** A circuit trace shows whether the app is scanning, idle or connecting, and the console tells you when the device is lost.
- **AI assistant.** A Gemini-powered panel that knows the ESP32 Marauder firmware and sees the latest console lines.
- **Three response modes.** Explain, Brief and Command only. Suggested commands go to the console input with one tap and are never sent automatically.
- **Local API key.** The Gemini key is optional, entered in Settings and stored on your device.
- **Bilingual.** English and Brazilian Portuguese, following the device language or your choice in Settings. The assistant answers in the same language.
- **Minimal dark interface.** One accent color, flat surfaces and monospace type for device data.
- **Report an answer.** Flag an offensive or harmful assistant answer without leaving the app.
- **No accounts, ads or trackers.** See [Privacy](#privacy).

## Quick start

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart `^3.9.2`), an Android phone with USB OTG support and a microcontroller exposing a serial command line. A [Gemini API key](https://aistudio.google.com/apikey) is optional.

```sh
cd app
flutter pub get
flutter run
```

The API key is only needed for the assistant. Everything else works without it.

To explore the interface without a microcontroller, run the demo build, which uses a simulated device and assistant:

```sh
flutter run -t test/support/main_demo.dart
```

## Usage

1. Connect the microcontroller to the phone with an OTG cable and open the app. It scans on start; tap **Scan devices** to search again.
2. Tap your device to open the console.
3. Type a command and send it, or start from one of the suggestions. Replies appear below each command.
4. Tap **Assistant** whenever you need help. The first time, add your Gemini API key in **Settings**.
5. Tap **Use command** on a suggestion to place it in the console input, review it and send.

### The AI assistant

The assistant opens as a panel over the console and uses `gemini-3.5-flash-lite`. It is primed as a pentest assistant for the ESP32 Marauder firmware and keeps answers short. Each question is sent along with the last five console lines, so it can reason about what the device just printed.

| Mode | What you get |
|---|---|
| **Explain** | A concise explanation, capped at about 500 characters. |
| **Brief** | At most two short sentences. |
| **Command only** | Just the command, ready to place in the console. |

## Architecture

The app follows Clean Architecture with MVC in the presentation layer. Dependencies point inward: `presentation → domain ← data`.

```
app/
  lib/
    main.dart                      entry point
    red_team_app.dart              MaterialApp, theme and localization setup
    injection/                     composition root
    domain/
      entities/                    devices, console entries, messages, failures
      repositories/                repository contracts
      usecases/                    one class per action
    data/
      repositories/                USB serial, Gemini, reports and shared_preferences
      prompts/                     assistant prompts in English and Portuguese
    presentation/
      controllers/                 ChangeNotifier controllers
      views/                       devices, console, assistant, report and settings
      widgets/                     circuit trace, prompt field, console line
      theme/                       colors, spacing and typography
    l10n/                          English and Portuguese strings (ARB)
  assets/fonts/                    JetBrains Mono (OFL)
  test/
    widget_test.dart               main flows, localization and ARB parity
    support/                       fakes and the demo entry point
  android/  ios/  linux/  ...      Flutter platform projects
  privacy_policy.html              privacy policy page
api/report.js                      serverless function that receives reports
index.html, vercel.json            static privacy page published on Vercel
```

- **Connection** uses the `usb_serial` package behind `SerialRepository`, which opens the port, reports a detached device and releases the port on exit.
- **Console** writes each command terminated with `\r\n` and shows what the device sends back, keeping the last 1000 entries.
- **Assistant** keeps a Gemini chat session per console. API, network and key errors are typed failures shown as localized messages.
- **Localization** uses Flutter's `gen-l10n` with `app_en.arb` and `app_pt.arb`. Other device languages fall back to English.

## Privacy

RedTeam32 has no accounts, ads or trackers. Everything the app handles stays on your device, except what you send to the microcontroller, to the Gemini API or in a report. Reporting an answer sends its text and the reason you picked to the developer. Asking the assistant a question also sends the last five console lines to Gemini. The Gemini API key is saved locally with `shared_preferences`. The full policy is in [`app/privacy_policy.html`](app/privacy_policy.html).

## Release build

Create `app/android/key.properties` with `storeFile`, `storePassword`, `keyAlias` and `keyPassword`, then run `flutter build appbundle` from `app/`. Relative `storeFile` paths start at `app/android/`. Without that file, release builds are signed with the debug key and Google Play rejects them.

Reports are forwarded to a Discord webhook. Set its URL as `REPORT_WEBHOOK_URL` in the Vercel project.

## Contributing

Issues and pull requests are welcome. Keep each change focused on a single behavior, and run `flutter analyze` and `flutter test` before opening a pull request.
