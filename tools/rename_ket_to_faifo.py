#!/usr/bin/env python3
# SPDX-License-Identifier: MPL-2.0
"""Rename the kit's Ket names to Faifo names in a Git checkout (decision 0005).

The kit ran this on itself; an application runs it on its own checkout when it moves its
pin past the rename:

  python3 -I path/to/faifo-qt/tools/rename_ket_to_faifo.py --root path/to/app --dry-run
  python3 -I path/to/faifo-qt/tools/rename_ket_to_faifo.py --root path/to/app

It rewrites tracked text files and renames tracked files whose names start with a kit name,
with `git mv`. Only the kit's own names change: the list below, the `ket::` namespace, the
`ketqt` targets and options, and the QML module `Ket`. Names that only start with Ket, such as
an application's KetPlus types, are left alone, and so are the Két Symbol icons
(`ket-symbol`, `KET_SYMBOL_*`, `KetSymbol*`). Review the diff, build and run the tests after.
"""

import argparse
import os
import re
import subprocess
import sys

# The kit's names at the rename. Each becomes Faifo + the rest (KetTheme -> FaifoTheme).
KIT_NAMES = """
KetAccentSwatch KetActivityGroup KetActivityIndicator KetActivityRow KetAnimationClock
KetAppearance KetAssistantMessage KetAttachmentChip KetAvatar KetBadge KetBanner KetBarPainter
KetBreadcrumb KetButton KetButtons KetChangedFiles KetChatRecipes KetCheckbox KetChoice
KetChrome KetCodeBlock KetCommandPalette KetCommandResult KetComposer KetControlRecipes
KetConversationRecipes KetConversationRow KetDayDivider KetDialog KetDiffView KetEmptyState
KetExpandableText KetFieldRow KetFileRow KetGallery KetGroupHeader KetIcon KetIconButton
KetIconButtons KetIcons KetKbd KetKitchenSink KetLightbox KetLightboxButton KetLightboxInput
KetLightboxRecipes KetLightboxThumb KetMarkdown KetMarkdownText KetMarkdownView
KetMentionPicker KetMentionTokens KetMentionTokensItem KetMenu KetMenuItem KetMenuPainter
KetMenuSection KetMenuSeparator KetMeter KetNativeOverlay KetNavigationRecipes KetNavItem
KetOverlayRecipes KetPaneHeader KetParagraph KetPlugin KetPopover KetPopoverDivider
KetPopoverText KetPrint KetProfile KetProfileDesignSystem KetProfileKetPlus KetProgressBar
KetQt KetQtConfig KetQtConfigVersion KetQtTargets KetQuestionCard KetRadio KetReadingText
KetRecipes KetRichRecipes KetRouteTabs KetSegmentedControl KetSelect KetShadow
KetSidebarRepositoryHeader KetSidebarRow KetSidebarSectionLabel KetSidebarTeamBranch
KetSidebarTree KetSidebarTreeDetail KetSidebarTreeGuide KetSidebarTreeHeaders
KetSidebarTreeProfile KetSidebarTreeRecipes KetSlider KetSliderPainter KetSpinnerFrames
KetStatusBar KetStatusItem KetStepSlider KetStyle KetSuggestion KetSurfaceRecipes KetSyntax
KetTabBar KetTabButton KetTag KetTaskBar KetTaskRow KetTextArea KetTextField KetTextRecipes
KetTheme KetThemeCard KetThemeChat KetThemeControls KetThemeDetail KetThemeLightbox
KetThemeSidebar KetThemeSurfaces KetThemeText KetToast KetToggle KetToggleIndicator KetTokens
KetTokenSource KetTokenTable KetToolTip KetTranscript KetTreeItem KetUpdateCard KetUpdatePill
KetUsageRing KetUserMessage
""".split()

# Dynamic property names ket::Style reads, and other lower-case kit names.
LOWER_NAMES = {
    "ketDanger": "faifoDanger",
    "ketWarning": "faifoWarning",
    "ketDescription": "faifoDescription",
    "ketIconPicksTheMaster": "faifoIconPicksTheMaster",
}


def build_rules():
    names = sorted(KIT_NAMES, key=len, reverse=True)
    # A name can follow a "\n" escape inside a C string literal of QML.
    kit = re.compile(r"(?:(?<=\\n)|\b)(" + "|".join(names) + r")\b")
    rules = [
        ("kit names", kit, lambda m: "Faifo" + m.group(1)[3:]),
        ("ket:: namespace", re.compile(r"\bket::"), "faifo::"),
        # Qt style sheets name a namespaced class as ns--Class.
        ("stylesheet class", re.compile(r"\bket--(?=[A-Z])"), "faifo--"),
        ("namespace ket", re.compile(r"\bnamespace ket\b"), "namespace faifo"),
        ("ketqt targets", re.compile(r"\bketqt(?=_|\b)"), "faifoqt"),
        ("KETQT options", re.compile(r"\bKETQT_"), "FAIFOQT_"),
        # Also inside C string literals, after a "\n" escape.
        ("QML import", re.compile(r"(?:(?<=\\n)|\b)import Ket\b"), "import Faifo"),
        ("QML module path", re.compile(r"\bqml/Ket\b"), "qml/Faifo"),
        ("QML module URI", re.compile(r"\bURI Ket\b"), "URI Faifo"),
        ("module Ket", re.compile(r"`Ket`|\bmodule Ket\b|\bthe Ket QML\b"),
         lambda m: m.group(0).replace("Ket", "Faifo")),
        ("lower-case names", re.compile(r"\b(" + "|".join(LOWER_NAMES) + r")\b"),
         lambda m: LOWER_NAMES[m.group(1)]),
        ("token file", re.compile(r"\bket-tokens\.json\b"), "faifo-tokens.json"),
    ]
    return rules, kit


SKIPPED_PARTS = ("third_party/", "ket-symbol")
BINARY_SUFFIXES = (".png", ".jpg", ".jpeg", ".gif", ".webp", ".ico", ".icns", ".svg", ".ttf",
                   ".otf", ".woff", ".woff2", ".pdf", ".zip", ".gz", ".a", ".dylib", ".so")


def tracked_files(root):
    out = subprocess.run(["git", "-C", root, "ls-files", "-z"], check=True,
                         stdout=subprocess.PIPE).stdout
    return [p for p in out.decode("utf-8").split("\0") if p]


def skipped(path, excludes):
    if os.path.basename(path) in (os.path.basename(__file__), "0005-faifo-rename.md"):
        return True  # this script and the kit's decision name the old names on purpose
    if any(part in path for part in SKIPPED_PARTS) or path.lower().endswith(BINARY_SUFFIXES):
        return True
    return any(path.startswith(prefix) for prefix in excludes)


def rewrite(root, paths, rules, dry_run):
    counts = {name: 0 for name, _, _ in rules}
    changed = []
    for path in paths:
        full = os.path.join(root, path)
        if not os.path.isfile(full) or os.path.islink(full):
            continue
        with open(full, "rb") as f:
            data = f.read()
        if b"\0" in data:
            continue
        try:
            text = data.decode("utf-8")
        except UnicodeDecodeError:
            continue
        new = text
        for name, pattern, replacement in rules:
            new, n = pattern.subn(replacement, new)
            counts[name] += n
        if new != text:
            changed.append(path)
            if not dry_run:
                with open(full, "wb") as f:
                    f.write(new.encode("utf-8"))
    return changed, counts


def renames(paths, kit):
    moves = []
    for path in paths:
        head, base = os.path.split(path)
        new_base = kit.sub(lambda m: "Faifo" + m.group(1)[3:], base, count=1)
        if base == "ket-tokens.json":
            new_base = "faifo-tokens.json"
        if new_base != base:
            moves.append((path, os.path.join(head, new_base)))
    return moves


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--root", default=".", help="The Git checkout to rewrite.")
    parser.add_argument("--dry-run", action="store_true", help="Report, change nothing.")
    parser.add_argument("--exclude", action="append", default=[],
                        help="A path prefix to leave alone, such as a vendored copy of the kit.")
    args = parser.parse_args()

    root = os.path.abspath(args.root)
    rules, kit = build_rules()
    paths = [p for p in tracked_files(root) if not skipped(p, args.exclude)]
    changed, counts = rewrite(root, paths, rules, args.dry_run)
    moves = renames(paths, kit)
    if not args.dry_run:
        for old, new in moves:
            subprocess.run(["git", "-C", root, "mv", old, new], check=True)

    verb = "Would change" if args.dry_run else "Changed"
    print("%s %d files and rename %d:" % (verb, len(changed), len(moves)))
    for name, _, _ in rules:
        print("  %-18s %d" % (name, counts[name]))
    if not args.dry_run:
        left = set()
        for path in tracked_files(root):
            full = os.path.join(root, path)
            if skipped(path, args.exclude) or not os.path.isfile(full):
                continue
            with open(full, encoding="utf-8", errors="ignore") as f:
                left.update(re.findall(r"\bKet[A-Z]\w*", f.read()))
        left = sorted(n for n in left if not n.startswith(("KetPlus", "KetSymbol")))
        if left:
            print("Ket names left (an application's own, or newer than this list): " +
                  " ".join(left))
    return 0


if __name__ == "__main__":
    sys.exit(main())
