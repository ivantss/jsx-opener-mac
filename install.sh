#!/bin/bash
# ────────────────────────────────────────────────────────────────
#  JSX Opener — (re)install
#  Double-click a .jsx → the app runs in your default browser.
#
#  Usage:
#    ./install.sh            install / reinstall + set as default .jsx handler
#    ./install.sh uninstall  remove the app and the handler
# ────────────────────────────────────────────────────────────────
set -e

HERE="$(cd "$(dirname "$0")" && pwd)"
APP="$HOME/Applications/JSX Opener.app"
BID="com.ivan.jsxopener"
UTI="com.ivan.jsx-source"
LSREG="/System/Library/Frameworks/CoreServices.framework/Versions/A/Frameworks/LaunchServices.framework/Versions/A/Support/lsregister"
PB=/usr/libexec/PlistBuddy

if [ "$1" = "uninstall" ]; then
  rm -rf "$APP"
  "$LSREG" -f -u "$APP" 2>/dev/null || true
  echo "🗑  JSX Opener uninstalled. (.jsx will fall back to the macOS default handler.)"
  exit 0
fi

echo "▸ Compiling the app…"
rm -rf "$APP"
mkdir -p "$HOME/Applications"
/usr/bin/osacompile -o "$APP" "$HERE/opener.applescript"

echo "▸ Injecting resources (render engine + script)…"
cp "$HERE/runner-template.html" "$APP/Contents/Resources/runner-template.html"
cp "$HERE/jsx-run.sh"           "$APP/Contents/Resources/jsx-run.sh"
chmod +x "$APP/Contents/Resources/jsx-run.sh"

echo "▸ Patching Info.plist (.jsx document type + exported UTI)…"
PL="$APP/Contents/Info.plist"
$PB -c "Set :CFBundleIdentifier $BID" "$PL" 2>/dev/null || $PB -c "Add :CFBundleIdentifier string $BID" "$PL"
$PB -c "Set :CFBundleName JSX Opener" "$PL" 2>/dev/null || true
$PB -c "Set :LSMinimumSystemVersion 10.13" "$PL" 2>/dev/null || $PB -c "Add :LSMinimumSystemVersion string 10.13" "$PL"

$PB -c "Delete :CFBundleDocumentTypes" "$PL" 2>/dev/null || true
$PB -c "Add :CFBundleDocumentTypes array" "$PL"
$PB -c "Add :CFBundleDocumentTypes:0 dict" "$PL"
$PB -c "Add :CFBundleDocumentTypes:0:CFBundleTypeName string JSX file" "$PL"
$PB -c "Add :CFBundleDocumentTypes:0:CFBundleTypeRole string Viewer" "$PL"
$PB -c "Add :CFBundleDocumentTypes:0:LSHandlerRank string Owner" "$PL"
$PB -c "Add :CFBundleDocumentTypes:0:LSItemContentTypes array" "$PL"
$PB -c "Add :CFBundleDocumentTypes:0:LSItemContentTypes:0 string $UTI" "$PL"

$PB -c "Delete :UTExportedTypeDeclarations" "$PL" 2>/dev/null || true
$PB -c "Add :UTExportedTypeDeclarations array" "$PL"
$PB -c "Add :UTExportedTypeDeclarations:0 dict" "$PL"
$PB -c "Add :UTExportedTypeDeclarations:0:UTTypeIdentifier string $UTI" "$PL"
$PB -c "Add :UTExportedTypeDeclarations:0:UTTypeDescription string JSX source file" "$PL"
$PB -c "Add :UTExportedTypeDeclarations:0:UTTypeConformsTo array" "$PL"
$PB -c "Add :UTExportedTypeDeclarations:0:UTTypeConformsTo:0 string public.source-code" "$PL"
$PB -c "Add :UTExportedTypeDeclarations:0:UTTypeTagSpecification dict" "$PL"
$PB -c "Add :UTExportedTypeDeclarations:0:UTTypeTagSpecification:public.filename-extension array" "$PL"
$PB -c "Add :UTExportedTypeDeclarations:0:UTTypeTagSpecification:public.filename-extension:0 string jsx" "$PL"

echo "▸ Ad-hoc re-signing + LaunchServices registration…"
codesign --force --deep --sign - "$APP" >/dev/null 2>&1 || true
"$LSREG" -f "$APP"

echo "▸ Setting as default .jsx handler…"
SWIFT_SRC="$HERE/sethandler.swift"
SWIFT_BIN="$(mktemp -t sethandler)"
/usr/bin/swiftc -o "$SWIFT_BIN" "$SWIFT_SRC" 2>/dev/null && "$SWIFT_BIN" || echo "  ⚠️  swiftc unavailable — set the default manually (right-click → Open With → Change All)."
rm -f "$SWIFT_BIN"

echo ""
echo "✅ Installed: $APP"
echo "   Double-click a .jsx → it runs in your default browser."
echo "   (Internet connection required: React/Babel/Tailwind loaded from CDN.)"
