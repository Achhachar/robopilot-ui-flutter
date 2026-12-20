# RoboPilot UI

A cross-platform Flutter interface designed for monitoring and controlling robotic systems.

> **Current Status:** Initial UI prototype. This version establishes the core application layout, navigation structure, and simulated interface components without live hardware communication.

## Current Features
* **Multi-Page Navigation:** Core screen architecture for robot selection, remote control, and status views.
* **Custom Control Widgets:** Reusable UI components built for telemetry display and manual teleoperation.
* **Simulated Environment:** Local mock states for testing interface responsiveness and layout behaviour.

## Getting Started

### Prerequisites
* [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel)
* A connected physical device (Android via USB debugging) or Google Chrome for web testing

### Installation & Execution
1. Clone the repository:
   ```bash
   git clone https://github.com/Achhachar/robopilot-ui-flutter.git
   cd robopilot-ui-flutter
   ```

2. Fetch the required packages:
   ```bash
   flutter pub get
   ```

3. Run the application on your target device:
   ```bash
   flutter run
   ```

## Planned Roadmap
- [x] Initial UI layout, pages, and core widgets (Simulated)
- [ ] Refined UI design and improved component ergonomics
- [ ] Live MQTT integration for real-time robot control
- [ ] Light and dark mode theme support
