# Auto Hide Others

A tiny macOS menu-bar utility that automatically hides every other regular app
when you switch focus, like pressing **Option-Command-H** after each app switch.

It uses public AppKit workspace APIs and does **not** need Accessibility access.

## Build and run

Requires macOS 13 or later and the Xcode Command Line Tools.

```sh
cd ~/Documents/auto-hide-others
make run
```

The built app is at:

```text
dist/Auto Hide Others.app
```

The overlapping-rectangles icon appears in the menu bar. Use its menu to pause
or resume automatic hiding, or to quit.

## Keep it installed

Move **Auto Hide Others.app** from `dist` to `/Applications`, then add it under
**System Settings → General → Login Items** if you want it to start whenever you
log in.

## Behavior

- Switching to a normal Dock app hides the other normal Dock apps.
- Menu-bar agents and background-only processes are left alone.
- The enabled/paused setting is remembered between launches.
- A rapidly superseded activation event is ignored, so the newest frontmost app
  is not hidden accidentally.
