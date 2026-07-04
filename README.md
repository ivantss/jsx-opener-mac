# JSX Opener

## Why jsx-opener-mac?

Claude and Claude Code generate a lot of `.jsx` files as prototypes. But once one is downloaded on your Mac, you don't know how to open it easily — double-clicking it does nothing useful.

## What it does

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

## Security

This tool is deliberately small (~330 lines, 7 files) so it can be fully audited in a few minutes. A few things worth knowing:

- **No network calls, no telemetry.** The app never phones home. It only loads pinned versions of React, Babel and Tailwind from public CDNs.
- **No opaque binary.** The `.app` is rebuilt from source by `install.sh` — nothing is shipped pre-compiled.
- **Confined writes.** Generated HTML goes only to `~/Library/Caches/JSXOpener/`; nothing else on disk is touched.
- **Pinned dependencies.** Exact versions are used. React, Babel and ReactDOM are additionally verified via [Subresource Integrity](https://developer.mozilla.org/docs/Web/Security/Subresource_Integrity), so a compromised CDN cannot inject different code (the browser rejects any mismatched bytes). Tailwind is version-pinned on its official JIT CDN, which does not support CORS/SRI.
- **Honest caveat.** By design this runs the JSX you open. It executes whatever is in that file — so only open `.jsx` files you trust, exactly as you would with any script.

## Requirements (present on a standard macOS)

`osacompile`, `PlistBuddy`, `codesign`, `lsregister`, `python3`, `swiftc` (Xcode Command Line Tools — run `xcode-select --install` if missing).

## License

MIT
