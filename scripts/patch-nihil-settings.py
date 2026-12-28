#!/usr/bin/env python3
"""Hide other shell theme families from NiHiL Settings while keeping widget shapes and S/M/L sizes."""

from pathlib import Path
import re
import sys


def patch_home_view(path: Path) -> None:
    if not path.is_file():
        return
    text = path.read_text(encoding="utf-8")
    if "visible: false" in text.split("FamilyTiles")[0].splitlines()[-12:]:
        return
    updated = re.sub(
        r"(// The shell's families:[^\n]*\n\s*Column \{\n)(\s*width: root\.innerWidth)",
        r"\1        visible: false\n\2",
        text,
        count=1,
    )
    if updated != text:
        path.write_text(updated, encoding="utf-8")


def patch_nihil_options(path: Path) -> None:
    if not path.is_file():
        return
    text = path.read_text(encoding="utf-8")
    updated = text.replace(
        'options: [["auto", "Automatic"], ["classic", "Classic"], ["iris", "iRiS"], ["waffle", "Waffle"], ["nihil", "NiHiL"], ["ansi", "ANSi"]],',
        'options: [["auto", "Automatic"], ["classic", "Classic"], ["nihil", "NiHiL"]],',
    )
    updated = re.sub(
        r',\n\s*system\("lock\.loginStyle".*?\n\s*\}[^\n]*\)',
        "",
        updated,
        flags=re.DOTALL,
    )
    updated = re.sub(
        r'\s*system\("panelFamily",[^\n]*\),\n\s*system\("familyTransitionAnimation",[^\n]*\),\n',
        "\n",
        updated,
    )
    if updated != text:
        path.write_text(updated, encoding="utf-8")


def patch_settings_view(path: Path) -> None:
    if not path.is_file():
        return
    text = path.read_text(encoding="utf-8")
    updated = text.replace(
        'system: ["time.format", "panelFamily"]',
        'system: ["time.format"]',
    )
    if updated != text:
        path.write_text(updated, encoding="utf-8")


def main() -> int:
    settings_dir = Path(
        sys.argv[1]
        if len(sys.argv) > 1
        else Path.home() / ".config/quickshell/inir/modules/nihil/settings"
    )
    patch_home_view(settings_dir / "HomeView.qml")
    patch_nihil_options(settings_dir / "NihilOptions.js")
    patch_settings_view(settings_dir / "NihilSettingsView.qml")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

