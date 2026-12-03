#!/usr/bin/env python3
"""Check archive pins and recipe aggregates without downloading any sources."""
import argparse
import json
from pathlib import Path
import subprocess
import sys


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ttrek", default="ttrek", help="ttrek executable with checksum support")
    parser.add_argument("recipes", type=Path, nargs="*")
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[1]
    recipes = args.recipes or sorted(root.glob("*/*/ttrek.json"))
    failures = 0
    for path in recipes:
        result = subprocess.run([args.ttrek, "checksum", "-recipe", path], capture_output=True, text=True)
        if result.returncode:
            print(f"{path}: {result.stderr.strip()}", file=sys.stderr)
            failures += 1
            continue
        expected = result.stdout.strip()
        spec = json.loads(path.read_bytes())
        if (expected and spec.get("recipeChecksum") != expected) or (not expected and "recipeChecksum" in spec):
            print(f"{path}: expected recipeChecksum {expected or 'to be absent'}", file=sys.stderr)
            failures += 1
    print(f"Checked {len(recipes)} recipes, {failures} errors")
    return bool(failures)


if __name__ == "__main__":
    sys.exit(main())
