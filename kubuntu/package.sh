#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
umask 022
version=3.1.1
id=org.local.multiaiusage
mkdir -p build
root=$(mktemp -d "$PWD/build/deb.XXXXXXXX")
trap 'rm -rf "$root"' EXIT
widget="$root/usr/share/plasma/plasmoids/$id"
scripts="$widget/contents/scripts"
mkdir -p "$root/DEBIAN" "$widget/contents/"{ui,config,scripts}
install -m 644 "$id/contents/ui/"*.qml "$widget/contents/ui/"
install -m 644 "$id/contents/config/main.xml" "$widget/contents/config/"
install -m 755 "$id/contents/scripts/"*.py helpers/codex-{reset-credit,widget-account} "$scripts/"
sed "s/^X-KDE-PluginInfo-Version=.*/X-KDE-PluginInfo-Version=$version/" "$id/metadata.desktop" > "$widget/metadata.desktop"
python3 - "$widget/contents/ui/main.qml" <<'PY'
from pathlib import Path
import sys
qml = Path(sys.argv[1])
content = qml.read_text().replace('/home/uitm/.local/share/', '/usr/share/')
content = content.replace('/home/uitm/.local/bin/', '/usr/share/plasma/plasmoids/org.local.multiaiusage/contents/scripts/')
if '/home/' in content:
    raise SystemExit('Unexpected user-specific path')
qml.write_text(content)
PY
cat > "$root/DEBIAN/control" <<CONTROL
Package: multi-ai-usage-monitor
Version: $version
Architecture: all
Section: kde
Priority: optional
Maintainer: Hijaz96 <Hijaz96@users.noreply.github.com>
Homepage: https://github.com/Hijaz96/Multi-AI-Usage-Monitor
Depends: plasma-workspace (>= 4:5.18), plasma-workspace (<< 4:6), plasma-framework, python3 (>= 3.9), qml-module-qtquick2 (>= 5.15), qml-module-qtquick-layouts, qml-module-qtquick-controls2, xdg-utils
Description: Codex usage monitor for KDE Plasma 5
 Desktop and panel widget for quotas, reset credits and local token charts.
 Live account features require a separately installed Codex CLI.
CONTROL
dpkg-deb --root-owner-group -Zxz --build "$root" "build/multi-ai-usage-monitor_${version}_all.deb"
