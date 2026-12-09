"""Both languages say the same thing, and no relative link is broken.

Usage: python tests/parity.py [<installed es project> <installed en project>]
tests/run.sh calls it with two fresh installs. Standard library only.
"""
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from evals_json import parse as parse_evals  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
ES, EN = ROOT / "plantillas", ROOT / "templates"
# Paths the docs mention that only exist later, or never (examples).
NOT_INSTALLED = re.compile(r"00-VIABILI|prompt-(pagos|payments|a)\.md|scripts/x\.sh|\.kit$|settings\.local")

errors = []


def err(msg):
    errors.append(msg)


def read(path):
    return path.read_text(encoding="utf-8")


rows = [l.split("\t") for l in read(ROOT / "shared/names.tsv").splitlines() if l and not l.startswith("#")]
files = [r[1:] for r in rows if r[0] == "file"]
words = [r[1:3] for r in rows if r[0] == "word"]

# 1. Same files on both sides, and all of them in names.tsv.
for side, base, col in (("es", ES, 0), ("en", EN, 1)):
    listed = {r[col] for r in files if len(r) < 3}
    real = {p.relative_to(base).as_posix() for p in base.rglob("*") if p.is_file()}
    for f in sorted(listed - real):
        err(f"{side}: {f} is in shared/names.tsv but not in {base.name}/")
    for f in sorted(real - listed):
        err(f"{side}: {base.name}/{f} is not in shared/names.tsv (does its translation exist?)")
sources = {r[2] for r in files if len(r) > 2} | {"gitignore.fragment", "gitattributes.fragment", "names.tsv"}
for p in (ROOT / "shared").rglob("*"):
    if p.is_file() and p.relative_to(ROOT / "shared").as_posix() not in sources:
        err(f"shared: {p.name} is not in shared/names.tsv")


# 2. Same structure: headings, list items, table rows, code fences.
def shape(text):
    return {
        "headings": [len(m) for m in re.findall(r"^(#{1,6}) ", text, re.M)],
        "numbered items": len(re.findall(r"^\s*\d+\. ", text, re.M)),
        "bullets": len(re.findall(r"^\s*- ", text, re.M)),
        "table rows": len(re.findall(r"^\|", text, re.M)),
        "code fences": re.findall(r"^\s*```(\S*)", text, re.M),
    }


def to_en(text):
    """Spanish file names -> English ones, to compare commands."""
    for es, en in words:
        text = text.replace(es, en)
    return text


def injections(text):
    return re.findall(r"^```!\n(.*?)^```", text, re.M | re.S)


pairs = [(ES / r[0], EN / r[1]) for r in files if len(r) < 3]
for es, en in pairs:
    if not (es.exists() and en.exists()):
        err(f"missing pair: {es.relative_to(ROOT)} / {en.relative_to(ROOT)}")
        continue
    a, b = read(es), read(en)
    sa, sb = shape(a), shape(b)
    for key in sa:
        if sa[key] != sb[key]:
            err(f"{es.relative_to(ROOT).as_posix()} / {en.name}: different {key}: {sa[key]} vs {sb[key]}")
    if [to_en(x) for x in injections(a)] != injections(b):
        err(f"{es.name} / {en.name}: injection blocks differ")
    for path, text in ((es, a), (en, b)):
        for block in injections(text):
            # Must parse in bash and in PowerShell 5.1: no operators or redirections outside quotes.
            if re.search(r"[|&;<>$`]", re.sub(r'"[^"]*"', "", block)):
                err(f"{path.name}: injection block with operators or redirections")
            if not block.strip().splitlines()[-1].startswith("git status"):
                err(f"{path.name}: the last injected command must always exit 0 (use git status)")
        # METHOD.md: three scenarios per skill, at least one in which it should NOT activate.
        if path.name == "evals.md":
            negative = "**No se activa.**" if path.is_relative_to(ES) else "**Does not activate.**"
            if len(re.findall(r"^\d+\. \*\*", text, re.M)) < 3 or negative not in text:
                err(f"{path.relative_to(ROOT).as_posix()}: needs 3+ scenarios, one of them {negative}")
            try:
                parse_evals(text)
            except ValueError as e:
                err(f"{path.relative_to(ROOT).as_posix()}: tests/evals_json.py cannot read it ({e})")
        if path.name == "SKILL.md":
            name = re.search(r"^name: (\S+)$", text, re.M)
            if not name or name[1] != path.parent.name:
                err(f"{path.relative_to(ROOT)}: name does not match its folder")
            desc = re.search(r'^description: "(.*)"$', text, re.M)
            if not desc or len(desc[1]) > 1024:
                err(f"{path.relative_to(ROOT)}: description missing or over 1024 characters")

# 3. shared/: every group of tagged lines has both languages.
for p in (ROOT / "shared").rglob("*"):
    if not p.is_file() or p.name == "names.tsv":
        continue
    group, start = set(), 0
    for n, line in enumerate(read(p).splitlines() + [""], 1):
        tag = re.match(r"#(es|en) ", line)
        if tag:
            start = start if group else n
            group.add(tag[1])
        else:
            if len(group) == 1:
                err(f"shared/{p.name}:{start}: lines only in {group.pop()}")
            group = set()
            if re.search(r"[áéíóúñ¿¡]", line, re.I):
                err(f"shared/{p.name}:{n}: Spanish text outside an #es line")


# 4. Broken relative links.
def check_links(base, label):
    for md in base.rglob("*.md"):
        if ".git" in md.relative_to(base).parts:
            continue
        text = re.sub(r"^```.*?^```", "", read(md), flags=re.M | re.S)
        for link in re.findall(r"\]\(([^)\s]+)\)", text):
            target = link.split("#")[0]
            if not target or "<" in target or "NNNN" in target or re.match(r"[a-z]+:", target):
                continue
            if not (md.parent / target).exists():
                err(f"{label}{md.relative_to(base).as_posix()}: broken link {link}")


check_links(ROOT, "")

# Line endings: cmd needs CRLF and bash needs LF.
for p in [*ROOT.glob("*.cmd"), *ROOT.glob("*.sh"), *ROOT.glob("tests/*.sh"), *ROOT.glob("shared/**/*.sh")]:
    data = p.read_bytes()
    crlf = data.count(b"\r\n")
    if crlf != (data.count(b"\n") if p.suffix == ".cmd" else 0):
        err(f"{p.name}: wrong line endings")

# 5. Installed projects: one language only, and every file they mention exists.
if len(sys.argv) == 3:
    skills = {(Path(r[0]).parent.name, Path(r[1]).parent.name) for r in files if r[0].endswith("SKILL.md")}
    agents = {(Path(r[0]).stem, Path(r[1]).stem) for r in files if "/agents/" in r[0] and r[0] != r[1]}
    for lang, arg, other in (("es", sys.argv[1], 1), ("en", sys.argv[2], 0)):
        base = Path(arg)
        foreign = [re.escape(Path(r[other]).name) for r in files if Path(r[0]).name != Path(r[1]).name]
        foreign += [rf"(?<![\w.])/{s[other]}\b|skills/{s[other]}\b" for s in skills]
        foreign += [rf"`{a[other]}`" for a in agents]
        foreign += [r"<PROJECT>|METHOD_", r"<PROYECTO>|METODO_|[áéíóúñ¿¡]"][1 - other:][:1]
        pattern = re.compile("|".join(foreign))
        for p in base.rglob("*"):
            rel = p.relative_to(base).as_posix()
            if not p.is_file() or rel.startswith(".git/"):
                continue
            text = read(p)
            for n, line in enumerate(text.splitlines(), 1):
                m = pattern.search(line)
                if m:
                    err(f"installed {lang}: {rel}:{n}: other language: {m[0]!r}")
            for ref in re.findall(r"`((?:docs|\.claude|scripts)/[\w./-]+\.\w+)`", text):
                if not NOT_INSTALLED.search(ref) and not (base / ref).exists():
                    err(f"installed {lang}: {rel} mentions {ref}, which is not installed")
        check_links(base, f"installed {lang}: ")

sys.stdout.reconfigure(encoding="utf-8")
for e in errors:
    print("✗", e)
print(f"parity: {len(pairs)} pairs, {len(errors)} error(s)")
sys.exit(bool(errors))
