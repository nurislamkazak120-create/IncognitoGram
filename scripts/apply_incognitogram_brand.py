#!/usr/bin/env python3
"""
Applies full IncognitoGram branding, @IncognitoStudio login banner,
Optimized Liquid Glass theme, and Chrome-style Incognito icons onto an AyuGramDesktop source tree.
Intended to run automatically in GitHub Actions before CMake configure/build.
"""
from pathlib import Path
import re
import shutil
import sys


def patch_version_header(repo_root: Path) -> None:
    version_h = repo_root / "Telegram" / "SourceFiles" / "core" / "version.h"
    if not version_h.exists():
        raise FileNotFoundError(f"Missing {version_h}")

    text = version_h.read_text(encoding="utf-8")
    replacements = [
        (r'constexpr auto AppNameOld = "[^"]*"_cs;', 'constexpr auto AppNameOld = "IncognitoGram for Windows"_cs;'),
        (r'constexpr auto AppName = "[^"]*"_cs;', 'constexpr auto AppName = "IncognitoGram"_cs;'),
        (r'constexpr auto AppFile = "[^"]*"_cs;', 'constexpr auto AppFile = "IncognitoGram"_cs;'),
    ]
    patched = text
    for pattern, repl in replacements:
        patched, count = re.subn(pattern, repl, patched)
        if count == 0:
            print(f"[WARN] Pattern not matched in version.h: {pattern}")

    version_h.write_text(patched, encoding="utf-8")
    print(f"[OK] Patched branding in {version_h}")


def patch_login_screens(repo_root: Path) -> None:
    # 1. Phone login screen: append "@IncognitoStudio" to description text
    phone_cpp = repo_root / "Telegram" / "SourceFiles" / "intro" / "intro_phone.cpp"
    if phone_cpp.exists():
        text = phone_cpp.read_text(encoding="utf-8")
        old_line = "setDescriptionText(tr::lng_phone_desc());"
        new_line = (
            'setDescriptionText(tr::lng_phone_desc() | rpl::map([](QString s) {\n'
            '\t\treturn s + QString::fromUtf8("\\n\\nIncognitoGram \\xE2\\x80\\xA2 Telegram: @IncognitoStudio");\n'
            '\t}));'
        )
        if old_line in text:
            phone_cpp.write_text(text.replace(old_line, new_line, 1), encoding="utf-8")
            print(f"[OK] Added @IncognitoStudio banner to {phone_cpp}")
        else:
            print(f"[WARN] Could not find expected line in {phone_cpp}")

    # 2. QR login screen: append "@IncognitoStudio" under QR title
    qr_cpp = repo_root / "Telegram" / "SourceFiles" / "intro" / "intro_qr.cpp"
    if qr_cpp.exists():
        text = qr_cpp.read_text(encoding="utf-8")
        old_expr = "tr::lng_intro_qr_title(),"
        new_expr = (
            'tr::lng_intro_qr_title() | rpl::map([](QString s) {\n'
            '\t\t\treturn s + QString::fromUtf8("\\nIncognitoGram (@IncognitoStudio)");\n'
            '\t\t}),'
        )
        if old_expr in text:
            qr_cpp.write_text(text.replace(old_expr, new_expr, 1), encoding="utf-8")
            print(f"[OK] Added @IncognitoStudio banner to {qr_cpp}")
        else:
            print(f"[WARN] Could not find expected line in {qr_cpp}")


def patch_settings_header(repo_root: Path) -> None:
    settings_main = repo_root / "Telegram" / "SourceFiles" / "ayu" / "ui" / "settings" / "settings_main.cpp"
    if settings_main.exists():
        text = settings_main.read_text(encoding="utf-8")
        if 'u"AyuGram Desktop v"_q' in text:
            text = text.replace(
                'u"AyuGram Desktop v"_q',
                'u"IncognitoGram (@IncognitoStudio) v"_q',
                1,
            )
            settings_main.write_text(text, encoding="utf-8")
            print(f"[OK] Patched settings header in {settings_main}")


def install_liquid_glass_theme(repo_root: Path) -> None:
    custom_theme = repo_root / "themes" / "IncognitoGram-LiquidGlass.tdesktop-theme"
    target_theme = repo_root / "Telegram" / "Resources" / "night.tdesktop-theme"

    if not custom_theme.exists():
        print(f"[WARN] Liquid Glass theme not found at {custom_theme}")
        return

    shutil.copy2(custom_theme, target_theme)
    print(f"[OK] Embedded {custom_theme.name} -> {target_theme}")


def install_incognito_icons(repo_root: Path) -> None:
    icons_dir = repo_root / "icons"
    art_dir = repo_root / "Telegram" / "Resources" / "art"
    if not icons_dir.exists() or not art_dir.exists():
        print("[WARN] Icons or art dir missing, skipping icon replacement.")
        return

    ico_src = icons_dir / "IncognitoGram.ico"
    if ico_src.exists() and (art_dir / "icon256.ico").exists():
        shutil.copy2(ico_src, art_dir / "icon256.ico")
        print("[OK] Replaced Telegram/Resources/art/icon256.ico")

    size_map = {
        "icon16.png": "icon16.png",
        "icon16@2x.png": "icon32.png",
        "icon32.png": "icon32.png",
        "icon32@2x.png": "icon64.png",
        "icon48.png": "icon48.png",
        "icon48@2x.png": "icon128.png",
        "icon64.png": "icon64.png",
        "icon64@2x.png": "icon128.png",
        "icon128.png": "icon128.png",
        "icon128@2x.png": "icon256.png",
        "icon256.png": "icon256.png",
        "icon256@2x.png": "icon512.png",
        "icon512.png": "icon512.png",
        "icon512@2x.png": "icon512.png",
        "logo_256.png": "icon256.png",
        "logo_256_no_margin.png": "icon256.png",
    }
    replaced = 0
    for dst_name, src_name in size_map.items():
        src = icons_dir / src_name
        dst = art_dir / dst_name
        if src.exists() and dst.exists():
            shutil.copy2(src, dst)
            replaced += 1
    print(f"[OK] Replaced {replaced} PNG icons in Telegram/Resources/art/")


def patch_liquid_glass_styles(repo_root: Path) -> None:
    intro_style = repo_root / "Telegram" / "SourceFiles" / "intro" / "intro.style"
    if intro_style.exists():
        text = intro_style.read_text(encoding="utf-8")
        # Make Next / Continue button full pill-shaped Liquid Glass (21px radius for 42px height)
        text = re.sub(
            r'(introNextButton:\s*RoundButton\(defaultActiveButton\)\s*\{[^}]*?radius:\s*)\d+px;',
            r'\g<1>21px;',
            text,
            flags=re.DOTALL,
        )
        # Round QR card container for Liquid Glass look
        text = re.sub(
            r'introQrBackgroundRadius:\s*\d+px;',
            'introQrBackgroundRadius: 18px;',
            text,
        )
        intro_style.write_text(text, encoding="utf-8")
        print(f"[OK] Patched Liquid Glass pill buttons & QR radius in {intro_style}")


def patch_prepare_serde(repo_root: Path) -> None:
    prep = repo_root / "Telegram" / "build" / "prepare" / "prepare.py"
    if not prep.exists():
        return
    text = prep.read_text(encoding="utf-8")
    target = "    git apply ../patches/wallet-engine.patch"
    fix_line = (
        "    git apply ../patches/wallet-engine.patch\n"
        '    python -c "import pathlib; [p.write_text(p.read_text(encoding=\'utf-8\').replace(\'=1.0.229\', \'1.0.228\'), encoding=\'utf-8\') for p in pathlib.Path(\'.\').rglob(\'Cargo.toml\')]"'
    )
    if target in text and "=1.0.229" not in text:
        prep.write_text(text.replace(target, fix_line, 1), encoding="utf-8")
        print(f"[OK] Patched yanked serde =1.0.229 workaround in {prep}")


def main() -> int:
    repo_root = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else Path.cwd()
    print(f"Applying IncognitoGram customizations in: {repo_root}")
    patch_version_header(repo_root)
    patch_login_screens(repo_root)
    patch_settings_header(repo_root)
    patch_liquid_glass_styles(repo_root)
    patch_prepare_serde(repo_root)
    install_liquid_glass_theme(repo_root)
    install_incognito_icons(repo_root)
    print("IncognitoGram patch completed successfully.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
