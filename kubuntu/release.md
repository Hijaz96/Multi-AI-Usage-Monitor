## Kubuntu with KDE Plasma 5

Download **multi-ai-usage-monitor_3.1.1_all.deb** below. This package targets Plasma 5 with Qt 5.15, including Kubuntu 24.04. It does not support Plasma 6.

1. Open the downloaded .deb with Discover or your local package installer. Click Install and authenticate if prompted.
2. Log out and back in if the widget list has not refreshed.
3. Right-click the desktop, choose **Add Widgets**, search for **Multi-AI Usage Monitor** and drag it to your desktop or panel.

Python and KDE dependencies are declared in the package. Live quotas, login and reset credits require a separate Codex CLI accessible to Plasma. Local token history uses existing Codex sessions. Confirming a reset may spend a credit.

If you previously used install.sh, your per-user copy takes precedence. Back it up and move it outside ~/.local/share/plasma/plasmoids before using this package. The installer leaves your home files untouched.

Remove the package using your package manager or run `sudo apt remove multi-ai-usage-monitor`.
