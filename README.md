<div align="center">

<img src="docs/assets/logo.png" alt="RedTeam32 logo" width="128" height="128" />

# RedTeam32

### A serial chat for mobile pentesting through an external microcontroller, with an AI assistant.

**Plug an ESP32 into your phone over OTG, talk to it in a terminal-style chat, and ask Gemini what to run next.**

[![Flutter](https://img.shields.io/badge/Flutter-Dart_3.9-02569b?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev/)
[![Android](https://img.shields.io/badge/Android-USB_OTG-3ddc84?style=flat-square&logo=android&logoColor=white)](#quick-start)
[![ESP32](https://img.shields.io/badge/ESP32-Marauder-e7352c?style=flat-square&logo=espressif&logoColor=white)](#usage)
[![Gemini](https://img.shields.io/badge/Gemini-2.5_Flash-8e75b2?style=flat-square&logo=googlegemini&logoColor=white)](#the-ai-assistant)
[![Languages](https://img.shields.io/badge/i18n-English_%7C_Portugu%C3%AAs-0f172a?style=flat-square)](#features)

[Features](#features) · [Quick start](#quick-start) · [Usage](#usage) · [The AI assistant](#the-ai-assistant) · [Architecture](#architecture) · [Privacy](#privacy) · [Contributing](#contributing)

</div>

<br />

RedTeam32 is a Flutter app that connects your phone to a microcontroller, such as an ESP32 running a serial-driven firmware like Marauder, through a USB OTG cable. It shows a serial chat where you send commands and read the device's replies, and it offers an optional floating assistant, powered by the Gemini API, that helps you interpret output and write commands.

It was developed by researchers at the Wireless Intelligent Networks and Advanced Services Center of Excellence of the Universidade Federal de Goiás (CERISE-UFG).

> [!IMPORTANT]
> RedTeam32 is a security tool. Use it only on networks and devices you own or are explicitly authorized to test.

## Features

- **Serial chat over USB OTG.** Scan for attached devices, connect at 115200 baud (8 data bits, no parity, 1 stop bit) and exchange commands with the microcontroller.
- **Floating AI assistant.** A Gemini-powered window that knows the ESP32 Marauder firmware and sees the recent conversation with the device.
- **Three response modes.** Normal, Short and Command only, so you can get an explanation, a quick hint or just the command to paste.
- **Local API key.** The Gemini key is entered in the app and stored on your device.
- **Bilingual interface.** English and Portuguese.
- **Dark cybersecurity theme** built for use in the field.
- **No data collection.** See [Privacy](#privacy).

## Quick start

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart `^3.9.2`), an Android phone with USB OTG support, a microcontroller exposing a serial command line, and a [Gemini API key](https://aistudio.google.com/apikey).

```sh
cd app
flutter pub get
flutter run
```

On first launch the app asks for your Gemini API key. Without one, the AI assistant stays disabled.

## Usage

1. Open the app and dismiss the welcome message.
2. Enter your Gemini API key when prompted. You can change it later with **Configure API Key**.
3. Connect the microcontroller to the phone with an OTG cable.
4. Tap the scan button, pick your device from **Available Devices** and wait for **Connection Established**.
5. In the chat, type a command and send it. Replies from the device appear in the conversation.
6. Tap the AI button to open the assistant whenever you need help.

### The AI assistant

The assistant window floats over the chat and uses `gemini-2.5-flash`. It is primed as a pentest assistant for the ESP32 Marauder firmware and keeps answers short. When you ask a question, the app includes the recent ESP32 chat as context, so it can reason about what the device just printed.

| Mode | What you get |
|---|---|
| **Normal Response** | A concise explanation, capped at about 500 characters. |
| **Short Response** | At most two short sentences. |
| **Command Only** | Just the command, with no explanation. |

## Architecture

```
app/
  lib/
    main.dart                      app entry point, theme and localization setup
    screens/
      connection_screen.dart       API key prompt, USB device scan and connection
      chat_screen.dart             serial chat and connection status
    widgets/
      gemini_chat_window.dart      floating AI assistant and response modes
      welcome_overlay.dart         first-run welcome message
    services/
      gemini_service.dart          Gemini chat session, prompts and error handling
    theme/
      cybersecurity_theme.dart     colors, gradients and neon styling
    l10n/                          English and Portuguese strings (ARB)
  android/  ios/  linux/  ...      Flutter platform projects
  privacy_policy.html              privacy policy page
index.html, vercel.json            static privacy page published on Vercel
```

- **Connection** is handled by the `usb_serial` package. The connection screen lists attached devices, opens the chosen port and passes it to the chat screen.
- **Chat** writes each message to the port terminated with `\r\n` and shows what the device sends back.
- **Assistant** keeps a Gemini chat session in `GeminiService`. Replies are trimmed to a character limit, and API, network and key errors are shown as localized messages.
- **Localization** uses Flutter's `gen-l10n` with `app_en.arb` and `app_pt.arb`.

## Privacy

RedTeam32 does not collect, store, share or transmit personal data. Everything the app handles stays on your device, except what you choose to send to the microcontroller or to the Gemini API. The Gemini API key is saved locally with `shared_preferences`. The full policy is in [`app/privacy_policy.html`](app/privacy_policy.html).

## Contributing

Issues and pull requests are welcome. Keep each change focused on a single behavior, and run `flutter analyze` before opening a pull request.
