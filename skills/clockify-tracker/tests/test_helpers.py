"""Regression tests for the shell helpers embedded in SKILL.md.

The helpers (`clockify_py`, `clockify_key`, `clockify_utc`) are extracted from
the fenced bash blocks of SKILL.md at test time, so a behaviour change in the
skill breaks these tests. No network, no real keychain.

Usage:
    python3 -m unittest discover -s skills/clockify-tracker/tests -p "test_*.py" -v
"""

import os
import re
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path
from typing import Optional

SKILL_MD = Path(__file__).resolve().parent.parent / "SKILL.md"
BASH = shutil.which("bash")
TEXT = SKILL_MD.read_text(encoding="utf-8")
BLOCKS = re.findall(r"```bash\n(.*?)\n```", TEXT, re.DOTALL)


def _block_with(marker: str) -> str:
    matches = [b for b in BLOCKS if marker in b]
    if len(matches) != 1:
        raise AssertionError(f"expected one bash block with {marker!r}, found {len(matches)}")
    return matches[0]


def _function_only(block: str, name: str) -> str:
    """The function definition without the example call that follows it."""
    start = block.index(f"{name}() {{")
    end = block.index("\n}\n", start) + 3
    return block[start:end]


def _python_has_zoneinfo() -> bool:
    py = shutil.which("python3")
    if not py:
        return False
    probe = subprocess.run(
        [py, "-c", "from zoneinfo import ZoneInfo; ZoneInfo('Europe/Madrid')"],
        capture_output=True,
    )
    return probe.returncode == 0


@unittest.skipUnless(BASH, "bash not available")
class HelperTestCase(unittest.TestCase):
    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        tmp = Path(self._tmp.name)
        self.home = tmp / "home"
        self.home.mkdir()
        stubs = tmp / "stubs"
        stubs.mkdir()
        self.stubs = stubs
        for tool in ("security", "secret-tool", "powershell.exe"):
            stub = stubs / tool
            stub.write_text("#!/bin/sh\nexit 1\n")
            stub.chmod(0o755)
        self.env = {
            "PATH": f"{stubs}{os.pathsep}{os.environ.get('PATH', '')}",
            "HOME": str(self.home),
            "USER": "clockify-test-no-such-user",
        }

    def run_bash(self, script: str, extra_env: Optional[dict] = None):
        env = {**self.env, **(extra_env or {})}
        return subprocess.run(
            [BASH, "-c", script], env=env, capture_output=True, text=True, timeout=120
        )


class TestClockifyKey(HelperTestCase):
    def test_every_credential_reader_is_stubbed_first_on_path(self):
        # Without these, the key tests could read the developer's real credential.
        for tool in ("security", "secret-tool", "powershell.exe"):
            with self.subTest(tool):
                found = shutil.which(tool, path=self.env["PATH"])
                self.assertEqual(found, str(self.stubs / tool))
                self.assertTrue(os.access(found, os.X_OK))

    def key(self, **env):
        script = _block_with("clockify_key() {") + "\nclockify_key\n"
        return self.run_bash(script, env)

    def test_missing_key_file_warns_without_leaking_the_value(self):
        secret = "not-a-real-key-Zq81xW42"
        result = self.key(CLOCKIFY_API_KEY_FILE=secret)
        self.assertIn("missing or unreadable", result.stderr)
        self.assertEqual(result.stdout, "")
        self.assertNotIn(secret, result.stdout + result.stderr)

    def test_empty_key_file_gives_empty_file_warning(self):
        empty = Path(self._tmp.name) / "empty.key"
        empty.write_text("")
        result = self.key(CLOCKIFY_API_KEY_FILE=str(empty))
        self.assertIn("names an empty file", result.stderr)
        self.assertEqual(result.stdout, "")

    def test_key_file_whitespace_is_stripped(self):
        keyfile = Path(self._tmp.name) / "ok.key"
        keyfile.write_text(" abc123 \n")
        result = self.key(CLOCKIFY_API_KEY_FILE=str(keyfile))
        self.assertEqual(result.stdout, "abc123")
        self.assertEqual(result.stderr, "")


@unittest.skipUnless(BASH and _python_has_zoneinfo(), "bash or python3 zoneinfo data missing")
class TestClockifyUtc(HelperTestCase):
    def utc(self, *args: str):
        script = (
            _function_only(_block_with("clockify_py() {"), "clockify_py")
            + "\n"
            + _function_only(_block_with("clockify_utc() {"), "clockify_utc")
            + '\nclockify_utc "$@"\n'
        )
        return subprocess.run(
            [BASH, "-c", script, "bash", *args],
            env=self.env,
            capture_output=True,
            text=True,
            timeout=120,
        )

    def test_invalid_input_is_rejected_with_no_partial_output(self):
        cases = {
            "end equals start": ("Europe/Madrid", "2025-03-31 09:00-09:00"),
            "unpadded hour": ("Europe/Madrid", "2025-03-31 9:00-09:00"),
            "unpadded hour in a non-equal range": ("Europe/Madrid", "2025-03-31 9:00-17:00"),
            "empty zone": ("", "2025-03-31 09:00-10:00"),
            "zone escaping the tz directory": ("../UTC", "2025-03-31 09:00-10:00"),
            "impossible date": ("Europe/Madrid", "2025-13-01 09:00-10:00"),
            "valid row then invalid row": (
                "Europe/Madrid",
                "2025-03-31 09:00-17:00",
                "2025-03-31 09:00-09:00",
            ),
            "zone without ranges": ("Europe/Madrid",),
            "no arguments": (),
            "unknown zone": ("Mars/Olympus", "2025-03-31 09:00-17:00"),
            "DST gap time": ("Europe/Madrid", "2025-03-30 02:30-03:30"),
        }
        for name, args in cases.items():
            with self.subTest(name):
                result = self.utc(*args)
                self.assertNotEqual(result.returncode, 0, result.stderr)
                self.assertEqual(result.stdout, "")
                self.assertNotIn("Traceback", result.stderr)

    def test_end_before_start_rolls_to_next_day(self):
        result = self.utc("Europe/Madrid", "2025-03-31 22:00-02:00")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(
            result.stdout.strip(),
            "2025-03-31T20:00:00.000Z 2025-04-01T00:00:00.000Z 240",
        )

    def test_documented_example_rows_reproduce(self):
        rows = re.findall(
            r"^\| `([^`]+)` \([^)]*\) \| `(\d{4}-\d\d-\d\d) (\d\d:\d\d)` \| `([^`]+)` \|$",
            TEXT,
            re.MULTILINE,
        )
        zones = {zone for zone, *_ in rows}
        self.assertTrue(
            {
                "America/Argentina/Buenos_Aires",
                "Europe/Madrid",
                "Asia/Kolkata",
                "America/St_Johns",
            }
            <= zones,
            rows,
        )
        self.assertGreaterEqual(len(rows), 5)
        for zone, day, hm, expected in rows:
            with self.subTest(zone=zone, day=day):
                result = self.utc(zone, f"{day} {hm}")
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertEqual(result.stdout.strip(), f"{expected} - -")


if __name__ == "__main__":
    unittest.main()
