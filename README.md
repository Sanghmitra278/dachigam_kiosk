# Dachigam National Park Explorer

### Interactive Digital Visitor Kiosk

## Overview

A Flutter-based interactive visitor information
system designed for a 65-inch digital kiosk at
Dachigam National Park.

The application provides an engaging interface
for exploring wildlife, flora, heritage, park
information and interactive bird-call experiences.

## Key Features

- Responsive large-screen user interface
- Interactive park information and exploration
- Wildlife and flora information modules
- Dedicated bird-call experience with audio playback
- Adaptive navigation and visitor shell
- Automatic idle-mode screensaver
- Interactive visitor feedback interface
- Screen wake management using WakelockPlus
- Android and Flutter Web support

## Application Flow

```mermaid
flowchart TD
    A[Splash Screen] --> B[Visitor Shell]
    B --> C[Home Dashboard]
    C --> D[Wildlife and Flora]
    C --> E[Bird Call Experience]
    C --> F[Maps and Heritage]
    B --> G[Visitor Feedback]
    B --> H[Idle Screensaver]
    H --> B
```

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application development |
| Dart | Application programming |
| Flutter Web | Browser-based kiosk interface |
| Android | Device-based application support |
| WakelockPlus | Screen wake management |
| Audio Integration | Interactive bird-call playback |

## Engineering Highlights

- Responsive layouts optimized for large displays.
- Modular and reusable Flutter UI components.
- Idle-time detection and screensaver management.
- Multimedia integration for interactive experiences.
- User-friendly navigation and accessibility-focused design.

## Project Status

**Active Development — Pre-production**

The application is currently undergoing feature
refinement, UI optimization and testing in preparation
for its final production deployment.

Core visitor interfaces and interactive modules
have been developed, with production readiness
activities currently in progress.

## Developer

Sanghmitra Maheshwari

Flutter Developer and Project Scientist
