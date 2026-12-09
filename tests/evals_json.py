"""Turn a skill's evals.md into evals/evals.json, the format skill-creator runs.

Usage: python tests/evals_json.py <skill folder> [<skill folder>...]
Writes <skill folder>/evals/evals.json. evals.md stays the source: regenerate instead of editing the JSON.
Standard library only.
"""
import json
import re
import sys
from pathlib import Path

ITEM = re.compile(r"^\d+\. \*\*(.+?)\*\* (.*?)(?=^\d+\. \*\*|\Z)", re.M | re.S)
LABELS = {"expected": ("**Esperado:**", "**Expected:**"), "failure": ("**Fallo:**", "**Failure:**")}


def split(body, labels):
    for label in labels:
        if label in body:
            return body.split(label, 1)
    raise ValueError(f"missing {labels[1]}")


def parse(text):
    evals = []
    for n, (title, body) in enumerate(ITEM.findall(text), 1):
        body = " ".join(body.split())
        prompt, rest = split(body, LABELS["expected"])
        expected, failure = split(rest, LABELS["failure"])
        evals.append({
            "id": n,
            "name": title.rstrip("."),
            "prompt": prompt.strip(),
            "expected_output": expected.strip(),
            "assertions": [expected.strip(), "NOT: " + failure.strip()],
            "files": [],
        })
    return evals


def build(skill):
    skill = Path(skill)
    evals = parse((skill / "evals.md").read_text(encoding="utf-8"))
    out = skill / "evals" / "evals.json"
    out.parent.mkdir(exist_ok=True)
    out.write_text(json.dumps({"skill_name": skill.name, "evals": evals}, indent=2, ensure_ascii=False) + "\n",
                   encoding="utf-8")
    return out, len(evals)


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    for arg in sys.argv[1:]:
        out, n = build(arg)
        print(f"{out}: {n} evals")
