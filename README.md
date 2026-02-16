# WGQuick

![App Screenshot](image.png)

A simple macOS menu bar application to easily toggle WireGuard connections both locally and on a remote server simultaneously.

## How it works

The app resides in your menu bar and allows you to:

- **Connect/Disconnect**: Runs configured start/stop commands for both local and remote interfaces.
- **Verify Status**: Checks the current status of the WireGuard interfaces to keep the UI in sync.

It is fully environment-driven, meaning you can configure your specific `wg-quick` commands and SSH connections without modifying the code.

## Setup

1. Copy the example environment file:
   ```bash
   cp .env.example .env
   ```
2. Edit `.env` with your specific commands:
   - **Local**: Supports AppleScript for admin privileges (required for `wg-quick`).
   - **Remote**: Supports SSH commands to control a remote peer.
3. Build and run the application.
