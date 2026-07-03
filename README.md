# JSX Opener

Double-click a `.jsx` file → the React app it contains runs directly in a **tab of your default browser**. No wrapper UI, no build step, no Claude needed.

macOS only.

## Install

```bash
./install.sh
```

Creates `~/Applications/JSX Opener.app` and registers it as the default handler for `.jsx` files.

Uninstall:

```bash
./install.sh uninstall
```

## How it works

When a `.jsx` file is opened, the app:
1. reads the file;
2. turns it into a runnable HTML page (React 18 + Babel Standalone + Tailwind, loaded from CDN) — strips TypeScript, handles `import` statements, stubs external libraries (e.g. `lucide-react`), and detects the main component (the last capitalized declaration);
3. writes the HTML to `~/Library/Caches/JSXOpener/` and opens it in the default browser.

## Files

| File | Role |
|---|---|
| `install.sh` | (re)installs the app + sets the default `.jsx` handler |
| `opener.applescript` | macOS applet; receives the file on double-click (`on open`) → calls `jsx-run.sh` |
| `jsx-run.sh` | `.jsx` → runnable HTML → `open` in the browser |
| `runner-template.html` | template + render engine (placeholders `__JSX_CODE_B64__` / `__JSX_NAME_B64__`) |
| `sethandler.swift` | sets the app as the default `.jsx` handler (LaunchServices) |

## Limitations

- **Internet connection required** at render time (CDN: Babel/React/Tailwind).
- Main component = last capitalized declaration; non-React external imports are replaced with visual stubs.
- macOS only (AppleScript + LaunchServices + ad-hoc signing).
- If a specific `.jsx` keeps an old handler: right-click → *Open With* → *JSX Opener* → *Change All*.

## Requirements (present on a standard macOS)

`osacompile`, `PlistBuddy`, `codesign`, `lsregister`, `python3`, `swiftc` (Xcode Command Line Tools — run `xcode-select --install` if missing).

## License

MIT
