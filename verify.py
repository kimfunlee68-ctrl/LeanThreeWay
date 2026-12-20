"""Run from any directory with Python 3.9+ and elan."""
from pathlib import Path
import re
import subprocess
import sys

root = Path(__file__).resolve().parent
names = ("correct", "exactlyOne", "noMiddle", "atUpper", "acceptSubset", "integerCase")
allowed = {"propext", "Classical.choice", "Quot.sound"}


def lean(*args):
    result = subprocess.run(["lean", *args], cwd=root, stdout=subprocess.PIPE,
                            stderr=subprocess.STDOUT, encoding="utf-8")
    print(result.stdout, end="")
    result.check_returncode()
    return result.stdout


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    if "version 4.19.0," not in lean("--version"):
        sys.exit("Expected Lean 4.19.0")
    log = lean("-DwarningAsError=true", "ThreeWay.lean")
    for name in names:
        match = re.search(rf"^'ThreeWay\.{name}' (?:does not depend on any axioms|"
                          r"depends on axioms: \[([^\]]*)\])$", log, re.M)
        if not match:
            sys.exit(f"Missing axiom report: {name}")
        deps = set((match[1] or "").replace(",", " ").split())
        if deps - allowed:
            sys.exit(f"Unexpected axioms for {name}: {deps - allowed}")
    print("Checked all six declarations. No unexpected axioms.")
