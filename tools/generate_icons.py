#!/usr/bin/env python3
"""Generate the icon Qt resources from the vendored Porto Faifo Symbols and the kit's own icons.

Reads third_party/porto-faifo-symbols/ (SOURCE.json, ketplus-map.json and svg/) and
src/icons/kit/ (kit-map.json and svg/, icons the release does not have) and writes:
  src/icons/generated/pf-symbols.qrc         every vendored SVG, aliased as
                                             :/pf-symbols/<weight>/<size>/<code>.svg
  src/icons/generated/PortoFaifoSymbols.inc  X-macro rows: sizes, weights, codes and the
                                             Lucide -> Porto Faifo map of KetPlus

The SVGs are copied unedited from the Porto Faifo Symbols release and keep their copyright
and SIL Open Font License 1.1 line. ketplus-map.json chooses which codes are vendored. To
vendor a new release, pass its unpacked folder (PFSymbols-<version>):
  python3 tools/generate_icons.py --dist path/to/PFSymbols-<version>
then update SOURCE.json and run again without --dist. A code belongs to one of the two
sources; a code in both is an error. Run with --check to fail when the committed outputs are
stale or either source is incomplete.
"""
import argparse
import json
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
VENDOR = ROOT / "third_party/porto-faifo-symbols"
SOURCE_INFO = VENDOR / "SOURCE.json"
MAP = VENDOR / "ketplus-map.json"
SVG = VENDOR / "svg"
KIT = ROOT / "src/icons/kit"
KIT_MAP = KIT / "kit-map.json"
KIT_SVG = KIT / "svg"
LICENSE_TEXT = "OFL.txt"
QRC_OUT = ROOT / "src/icons/generated/pf-symbols.qrc"
INC_OUT = ROOT / "src/icons/generated/PortoFaifoSymbols.inc"
LICENSE_LINE = "SIL Open Font License 1.1"


def vendor(dist, sizes, weights):
    """Copy the KetPlus codes of a Porto Faifo Symbols release into third_party."""
    manifest = json.loads((dist / "manifest.json").read_text(encoding="utf-8"))
    if manifest["license"] != "OFL-1.1":
        raise SystemExit(f"unexpected licence {manifest['license']}")
    table = json.loads(MAP.read_text(encoding="utf-8"))
    published = {s["name"] for s in manifest["symbols"]}
    codes = sorted({r["code"] for r in table["rows"]})
    missing = [c for c in codes if c not in published]
    if missing:
        raise SystemExit("not in the release: " + ", ".join(missing))
    kit = json.loads(KIT_MAP.read_text(encoding="utf-8"))
    taken = sorted({r["code"] for r in kit["rows"]} & published)
    if taken:
        raise SystemExit("in the release and in kit-map.json: " + ", ".join(taken))
    if SVG.exists():
        shutil.rmtree(SVG)
    for size in sizes:
        for weight in weights:
            for code in codes:
                src = dist / "svg" / str(size) / weight / f"{code}.svg"
                dst = SVG / str(size) / weight / f"{code}.svg"
                dst.parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(src, dst)
    shutil.copyfile(dist / LICENSE_TEXT, VENDOR / LICENSE_TEXT)
    table["version"] = manifest["version"]
    MAP.write_text(json.dumps(table, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"vendored {len(codes)} codes x {len(sizes)} sizes x {len(weights)} weights from Porto Faifo "
          f"Symbols {manifest['version']}; update {SOURCE_INFO.relative_to(ROOT)}")


def identifier(code):
    return "".join(part[:1].upper() + part[1:] for part in code.split("-"))


def build():
    info = json.loads(SOURCE_INFO.read_text(encoding="utf-8"))
    table = json.loads(MAP.read_text(encoding="utf-8"))
    if table["version"] != info["version"]:
        raise SystemExit(f"ketplus-map.json is {table['version']}, SOURCE.json is {info['version']}")
    sizes, weights = info["sizes"], info["weights"]
    kit_rows = json.loads(KIT_MAP.read_text(encoding="utf-8"))["rows"]
    rows = table["rows"] + kit_rows
    vendored = {r["code"] for r in table["rows"]}
    kit = {r["code"] for r in kit_rows}
    codes = sorted(vendored | kit)
    problems = [f"{c} is in ketplus-map.json and kit-map.json" for c in sorted(vendored & kit)]
    names = {}
    for code in codes:
        names.setdefault(identifier(code), []).append(code)
    problems += [f"identifier {k} for {v}" for k, v in names.items() if len(v) > 1 or not k.isidentifier()]
    folders = {}  # code -> the svg/ folder that draws it
    for folder, own, map_name in ((SVG, vendored, MAP.name), (KIT_SVG, kit, KIT_MAP.name)):
        label = folder.relative_to(ROOT).as_posix()
        wanted = {f"{s}/{w}/{c}.svg" for s in sizes for w in weights for c in own}
        present = {p.relative_to(folder).as_posix() for p in folder.rglob("*.svg")}
        problems += [f"missing {label}/{p}" for p in sorted(wanted - present)]
        problems += [f"not in {map_name}: {label}/{p}" for p in sorted(present - wanted)]
        for rel in sorted(wanted & present):
            if LICENSE_LINE not in (folder / rel).read_text(encoding="utf-8"):
                problems.append(f"{label}/{rel} lacks its {LICENSE_LINE} line")
        folders.update({code: folder for code in own})
    for folder in (VENDOR, KIT):
        if not (folder / LICENSE_TEXT).exists():
            problems.append(f"missing {folder.relative_to(ROOT).as_posix()}/{LICENSE_TEXT}")
    if problems:
        raise SystemExit("\n".join(problems))

    label = f"Porto Faifo Symbols {info['version']} and the kit's icons"
    qrc_dir = QRC_OUT.parent
    lines = [f"<!-- Generated by tools/generate_icons.py from {label}. Do not edit. -->",
             "<!DOCTYPE RCC>", '<RCC version="1.0">', '  <qresource prefix="/pf-symbols">']
    for weight in weights:
        for size in sizes:
            for code in codes:
                path = (Path("..") / ".." / ".." / folders[code].relative_to(ROOT) / str(size)
                        / weight / f"{code}.svg")
                lines.append(f'    <file alias="{weight}/{size}/{code}.svg">{path.as_posix()}</file>')
    lines += ["  </qresource>", "</RCC>"]
    assert (qrc_dir / "../../..").resolve() == ROOT
    qrc = "\n".join(lines) + "\n"

    inc = [f"// Generated by tools/generate_icons.py from {label}. Do not edit.",
           f"// Icons are under the SIL Open Font License 1.1: {info['attribution']}",
           f"// The kit's own ({', '.join(sorted(kit))}): Copyright 2026 The FaifoQt Authors, same licence",
           "// Define the macros you need before including this file; undefined sections are skipped.",
           "//   PF_SYMBOL_SIZE(px)                         drawn master sizes",
           "//   PF_SYMBOL_WEIGHT(\"weight\")                 weights in the qrc, default first",
           "//   PF_SYMBOL_CODE(Identifier, \"code\")         symbol codes in the qrc",
           "//   PF_SYMBOL_LUCIDE(\"lucide\", \"code\", \"status\") KetPlus Lucide names, status exact|equivalent",
           "// Resource path: :/pf-symbols/<weight>/<size>/<code>.svg",
           "", "#ifdef PF_SYMBOL_SIZE"]
    inc += [f"PF_SYMBOL_SIZE({s})" for s in sizes]
    inc += ["#endif", "", "#ifdef PF_SYMBOL_WEIGHT"]
    inc += [f'PF_SYMBOL_WEIGHT("{w}")' for w in weights]
    inc += ["#endif", "", "#ifdef PF_SYMBOL_CODE"]
    inc += [f'PF_SYMBOL_CODE({identifier(c)}, "{c}")' for c in codes]
    inc += ["#endif", "", "#ifdef PF_SYMBOL_LUCIDE"]
    inc += [f'PF_SYMBOL_LUCIDE("{r["lucide"]}", "{r["code"]}", "{r["status"]}")' for r in rows]
    inc += ["#endif"]
    return qrc, "\n".join(inc) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--check", action="store_true", help="fail when committed outputs are stale")
    parser.add_argument("--dist", type=Path,
                        help="vendor the KetPlus codes from an unpacked PFSymbols-<version> folder")
    args = parser.parse_args()
    if args.dist:
        info = json.loads(SOURCE_INFO.read_text(encoding="utf-8"))
        vendor(args.dist, info["sizes"], info["weights"])
        return 0
    qrc, inc = build()
    outputs = ((QRC_OUT, qrc), (INC_OUT, inc))
    if args.check:
        stale = [str(p.relative_to(ROOT)) for p, text in outputs
                 if not p.exists() or p.read_text(encoding="utf-8") != text]
        if stale:
            print("stale generated files: " + ", ".join(stale), file=sys.stderr)
            return 1
        return 0
    for path, text in outputs:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
