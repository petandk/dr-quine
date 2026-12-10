import platform
import subprocess
import sys
from pathlib import Path

import pytest

ROOT = Path(__file__).parent.parent
EXTENSIONS = {"C": "c", "ASM": "s", "RUST": "rs"}


def check_compatibility(lang):
    if lang == "ASM" and (sys.platform != "linux" or platform.machine() != "x86_64"):
        pytest.skip("ASM needs Linux on x86_64")


def source_path(lang, program):
    path = ROOT / lang / f"{program}.{EXTENSIONS[lang]}"
    if not path.exists():
        pytest.skip(f"no {path.name}")
    return path


def build_app(folder, program):
    subprocess.run(["make", "-C", folder, program], check=True)


def compare_contents(expected_text, actual_text):
    expected = expected_text.splitlines()
    actual = actual_text.splitlines()
    for number, (want, got) in enumerate(zip(expected, actual), start=1):
        if got != want:
            pytest.fail(f"line {number} differs\n"
                        f"  expected: {want!r}\n"
                        f"  got:      {got[:60]!r}")
    if len(actual) != len(expected):
        pytest.fail(f"{len(actual)} lines (expected {len(expected)})")