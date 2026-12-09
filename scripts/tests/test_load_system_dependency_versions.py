import importlib.util
import platform
from pathlib import Path

import pytest

SCRIPT = Path(__file__).resolve().parent.parent / "load-system-dependency-versions.py"
SHA256 = "be9c8de50a16c122b19737d3793db9c4b8846aaaa6443f75ad358e3b405e3acc"


def load_module():
    spec = importlib.util.spec_from_file_location("load_system_dependency_versions", SCRIPT)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


@pytest.fixture
def darwin(monkeypatch):
    monkeypatch.setattr(platform, "system", lambda: "Darwin")


@pytest.mark.unit
@pytest.mark.usefixtures("darwin")
def test_archive_pin_exports_version_and_sha256(capsys):
    config = {
        "macos": {
            "exiftool": {"source": "sourceforge", "pinned_version": "13.66", "sha256": SHA256},
        }
    }

    load_module().output_bash(config, "test-only")

    assert capsys.readouterr().out == (
        f'export PINNED_EXIFTOOL="13.66"  # macos\nexport PINNED_EXIFTOOL_SHA256="{SHA256}"  # macos\n'
    )


@pytest.mark.unit
@pytest.mark.usefixtures("darwin")
def test_string_pin_exports_no_sha256(capsys):
    config = {"macos": {"mediainfo": "26.10"}}

    load_module().output_bash(config, "test-only")

    assert capsys.readouterr().out == 'export PINNED_MEDIAINFO="26.10"  # macos\n'
