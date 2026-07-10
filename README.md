# FVM Watcher

A simple and lightweight CLI tool to automatically trigger Hot Reloads (`r`) or Hot Restarts (`R`) on Flutter projects when files are saved. It natively supports both FVM and standard Flutter projects.

## Motivation

When using FVM and running your app from the terminal (`fvm flutter run`), you often have to manually switch to the terminal window and press `r` to trigger a hot reload after saving a file in your IDE. This tool wraps the `flutter run` command and listens for file changes in your `lib/` directory. When you press `CTRL + S` (or save a file) in VSCode, Android Studio, or any editor, it automatically sends the hot reload command to the terminal.

## Installation

Activate the package globally using Dart:

```bash
dart pub global activate fvm_watcher
```

*Make sure your pub cache bin directory (e.g., `C:\Users\<user>\AppData\Local\Pub\Cache\bin` on Windows or `~/.pub-cache/bin` on Mac/Linux) is in your system PATH.*

## Usage

Simply run `fvm-watch` instead of `fvm flutter run` or `flutter run`:

```bash
fvm-watch
```

### Auto Hot Restart

If you want `CTRL + S` to trigger a **Hot Restart** instead of a Hot Reload, just pass the `--restart` flag:

```bash
fvm-watch --restart
```

### Standard Flutter Arguments

You can also pass any standard Flutter arguments. The script will automatically forward them:

```bash
fvm-watch -d chrome
fvm-watch --restart --flavor development
```

## How it works
1. Detects if you are in an FVM project (by looking for `.fvmrc` ou `.fvm/fvm_config.json`).
2. Starts either `fvm flutter run` or `flutter run` in the background.
3. Pipes the standard output to your terminal, preserving ANSI colors and logs.
4. Watches your `lib/` directory for `.dart` file saves.
5. Sends the `r` or `R` key automatically to the flutter process to trigger an update.
6. Allows you to still use your terminal for manual input (like `R` for hot restart, or `q` to quit).

## License
MIT
