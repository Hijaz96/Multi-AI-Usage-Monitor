#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
deb=build/multi-ai-usage-monitor_3.1.1_all.deb
test "$(dpkg-deb -f "$deb" Architecture)" = all
dpkg-deb -c "$deb"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
dpkg-deb -x "$deb" "$tmp"
widget="$tmp/usr/share/plasma/plasmoids/org.local.multiaiusage"
scripts="$widget/contents/scripts"
test -s "$widget/metadata.desktop"
test -s "$widget/contents/config/main.xml"
for script in reader.py token-report-v3.py codex-widget-account codex-reset-credit; do
    test -x "$scripts/$script"
    grep -q "$script" "$widget/contents/ui/main.qml"
done
export HOME="$tmp/home" PYTHONDONTWRITEBYTECODE=1
mkdir -p "$HOME/.local/bin"
cat > "$HOME/.local/bin/codex" <<'PY'
#!/usr/bin/python3
import json, sys
assert sys.argv[1:] == ['app-server']
for line in sys.stdin:
    msg = json.loads(line)
    if 'id' not in msg:
        continue
    data = {'initialize': {}, 'account/read': {'account': {'type': 'chatgpt', 'email': 'demo@example.org'}},
            'account/rateLimits/read': {'rateLimits': {'primary': {'windowDurationMins': 300, 'usedPercent': 25}}}}
    print(json.dumps({'id': msg['id'], 'result': data[msg['method']]}), flush=True)
PY
chmod 755 "$HOME/.local/bin/codex"
"$scripts/reader.py" | python3 -c 'import sys,json; assert json.load(sys.stdin)["five"]["usedPercent"] == 25'
"$scripts/codex-widget-account" status | grep -q 'demo@example.org'
"$scripts/codex-reset-credit" --status | grep -q ready
"$scripts/token-report-v3.py" | python3 -c 'import sys,json; assert not json.load(sys.stdin)["available"]'
