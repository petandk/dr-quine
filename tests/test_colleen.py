import subprocess

import pytest

from utils import build_app, check_compatibility, compare_contents, source_path

COMMENTS = {"C": r"^\s*/\*", "ASM": r"^\s*;", "RUST": r"^\s*//"}


@pytest.fixture(params=["C", "ASM", "RUST"])
def colleen(request):
    check_compatibility(request.param)
    return source_path(request.param, "Colleen")


def test_output_identical(colleen):
    """output identical to the source"""
    folder = colleen.parent
    build_app(folder, "Colleen")
    result = subprocess.run([folder / "Colleen"], capture_output=True, text=True)
    compare_contents(colleen.read_text(), result.stdout)
