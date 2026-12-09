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


def _run_clockify_py(code: str, env: dict) -> subprocess.CompletedProcess:
    """Run `code` through the skill's own `clockify_py`, so the probe uses the
    interpreter the helpers pick (python3, python, then py -3)."""
    script = _function_only(_block_with("clockify_py() {"), "clockify_py") + '\nclockify_py -c "$1"\n'
    return subprocess.run(
        [BASH, "-c", script, "bash", code],
        env=env,
        stdin=subprocess.DEVNULL,
        capture_output=True,
        text=True,
        timeout=120,
    )


def _probe_bash() -> Optional[str]:
    """None when `bash` receives the env= dict; else why it does not.

    Runs once. HOME is empty and stdin is closed so a real ~/.bashrc cannot
    add output to the marker.
    """
    if not BASH:
        return "bash not found on PATH"
    marker = "clockify-env-probe-7f3a"
    with tempfile.TemporaryDirectory() as empty_home:
        try:
            probe = subprocess.run(
                [BASH, "-c", 'printf %s "${CLOCKIFY_ENV_PROBE:-}"'],
                env={
                    "PATH": os.environ.get("PATH", ""),
                    "HOME": empty_home,
                    "CLOCKIFY_ENV_PROBE": marker,
                },
                stdin=subprocess.DEVNULL,
                capture_output=True,
                text=True,
                timeout=120,
            )
        except (OSError, subprocess.SubprocessError) as e:
            return f"bash probe failed to run: {e!r}"
    if probe.stdout != marker:
        return f"bash did not pass the test environment through (probe printed {probe.stdout!r})"
    return None


# Only Windows may skip: WSL's bash ignores env=. Anywhere else a broken probe is a failure.
BASH_PROBE_ERROR = _probe_bash()


class HelperTestCase(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        if BASH_PROBE_ERROR is not None:
            if os.name == "nt":
                raise unittest.SkipTest(BASH_PROBE_ERROR)
            raise AssertionError(f"bash helper tests cannot run: {BASH_PROBE_ERROR}")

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
        if "SYSTEMROOT" in os.environ:
            self.env["SYSTEMROOT"] = os.environ["SYSTEMROOT"]

    def run_bash(self, script: str, extra_env: Optional[dict] = None):
        env = {**self.env, **(extra_env or {})}
        return subprocess.run(
            [BASH, "-c", script],
            env=env,
            stdin=subprocess.DEVNULL,
            capture_output=True,
            text=True,
            timeout=120,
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
        self.assertTrue(
            "missing or unreadable" in result.stderr, "no missing-file warning on stderr"
        )
        self.assertTrue(result.stdout == "", "stdout is not empty")
        self.assertTrue(
            secret not in result.stdout + result.stderr, "the key value reached the output"
        )

    def test_key_file_that_is_a_directory_warns_as_unreadable(self):
        # Catches a directory passing `-r` and being reported as an empty file
        # with bash's own "Is a directory" error leaking to stderr.
        directory = Path(self._tmp.name) / "keydir"
        directory.mkdir()
        result = self.key(CLOCKIFY_API_KEY_FILE=str(directory))
        self.assertTrue(
            "missing or unreadable" in result.stderr, "no missing-or-unreadable warning on stderr"
        )
        self.assertTrue("names an empty file" not in result.stderr, "reported as an empty file")
        self.assertTrue("Is a directory" not in result.stderr, "bash's own error reached stderr")
        self.assertTrue(result.stdout == "", "stdout is not empty")

    def test_empty_key_file_gives_empty_file_warning(self):
        empty = Path(self._tmp.name) / "empty.key"
        empty.write_text("")
        result = self.key(CLOCKIFY_API_KEY_FILE=str(empty))
        self.assertTrue("names an empty file" in result.stderr, "no empty-file warning on stderr")
        self.assertTrue(result.stdout == "", "stdout is not empty")

    def test_key_file_from_process_substitution_is_read(self):
        # Catches a `-f` regular-file check that refuses pipes and /dev/fd paths.
        script = (
            _block_with("clockify_key() {")
            + "\nexport CLOCKIFY_API_KEY_FILE=<(printf 'KEYps')\nclockify_key\n"
        )
        result = self.run_bash(script)
        self.assertTrue(result.stdout == "KEYps", "the key was not read from the pipe")
        self.assertTrue(result.stderr == "", "stderr is not empty")

    def test_key_file_symlink_to_a_regular_file_is_read(self):
        target = Path(self._tmp.name) / "real.key"
        target.write_text("KEYln\n")
        link = Path(self._tmp.name) / "link.key"
        try:
            link.symlink_to(target)
        except OSError:
            self.skipTest("cannot create symlinks here")
        result = self.key(CLOCKIFY_API_KEY_FILE=str(link))
        self.assertTrue(result.stdout == "KEYln", "the key was not read through the symlink")
        self.assertTrue(result.stderr == "", "stderr is not empty")

    def test_key_file_whitespace_is_stripped(self):
        keyfile = Path(self._tmp.name) / "ok.key"
        keyfile.write_text(" abc123 \n")
        result = self.key(CLOCKIFY_API_KEY_FILE=str(keyfile))
        self.assertTrue(result.stdout == "abc123", "the key was not stripped to its value")
        self.assertTrue(result.stderr == "", "stderr is not empty")


class TestClockifyUtc(HelperTestCase):
    @classmethod
    def setUpClass(cls):
        super().setUpClass()
        with tempfile.TemporaryDirectory() as empty_home:
            env = {"PATH": os.environ.get("PATH", ""), "HOME": empty_home}
            if "SYSTEMROOT" in os.environ:
                env["SYSTEMROOT"] = os.environ["SYSTEMROOT"]
            probe = _run_clockify_py(
                "from zoneinfo import ZoneInfo; ZoneInfo('Europe/Madrid')", env
            )
        if probe.returncode != 0:
            detail = probe.stderr.strip()
            # Windows without `pip install tzdata` is the one legitimate gap.
            if os.name == "nt":
                raise unittest.SkipTest(f"python3 zoneinfo data missing: {detail}")
            raise AssertionError(
                f"python3 with zoneinfo data is required for the clockify_utc tests: {detail}"
            )

    def utc(self, *args: str, extra_env: Optional[dict] = None):
        script = (
            _function_only(_block_with("clockify_py() {"), "clockify_py")
            + "\n"
            + _function_only(_block_with("clockify_utc() {"), "clockify_utc")
            + '\nclockify_utc "$@"\n'
        )
        return subprocess.run(
            [BASH, "-c", script, "bash", *args],
            env={**self.env, **(extra_env or {})},
            stdin=subprocess.DEVNULL,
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
            "DST overlap (fold) time is ambiguous": ("Europe/Madrid", "2025-10-26 02:30-03:30"),
            "trailing junk after a range": ("Europe/Madrid", "2025-03-31 09:00-10:00 junk"),
            "non-ASCII digits": ("Europe/Madrid", "٢٠٢٥-٠٣-٣١ ٠٩:٠٠-١٠:٠٠"),
            "mixed ASCII and non-ASCII digits": ("Europe/Madrid", "٢٠٢٥-03-31 09:00-10:00"),
            "end rolls past the maximum date": ("Europe/Madrid", "9999-12-31 22:00-02:00"),
            "start before the minimum date in UTC": ("Asia/Kolkata", "0001-01-01 00:30-01:00"),
        }
        for name, args in cases.items():
            with self.subTest(name):
                result = self.utc(*args)
                self.assertNotEqual(result.returncode, 0, result.stderr)
                self.assertEqual(result.stdout, "")
                self.assertNotIn("Traceback", result.stderr)
                self.assertEqual(
                    len(result.stderr.strip().splitlines()),
                    1,
                    "expected exactly one non-empty stderr line",
                )

    def test_trailing_junk_without_a_space_is_a_shape_error(self):
        # `match` instead of `fullmatch` would let the junk reach strptime and
        # fail with a different message.
        result = self.utc("Europe/Madrid", "2025-03-31 09:00-10:00x")
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(result.stdout, "")
        self.assertIn("expected 'YYYY-MM-DD", result.stderr)

    def test_zone_that_is_a_directory_is_rejected_cleanly(self):
        # ZoneInfo("Europe") raises IsADirectoryError (an OSError) on Python
        # 3.9-3.13 when the tzdata package has a directory by that name; 3.14+
        # raises ZoneInfoNotFoundError instead, which would pass even without
        # OSError in the helper's except, so the test skips there. A fake
        # package makes it reproducible without depending on the host's files.
        fake = Path(self._tmp.name) / "fake"
        (fake / "tzdata" / "zoneinfo" / "Europe").mkdir(parents=True)
        (fake / "tzdata" / "__init__.py").write_text("")
        (fake / "tzdata" / "zoneinfo" / "__init__.py").write_text("")
        env = {"PYTHONPATH": str(fake)}
        probe = _run_clockify_py(
            "import sys\n"
            "from zoneinfo import ZoneInfo, ZoneInfoNotFoundError\n"
            "try:\n"
            "    ZoneInfo('Europe')\n"
            "except OSError:\n"
            "    sys.exit(0)\n"
            "except ZoneInfoNotFoundError as e:\n"
            "    print(type(e).__name__, file=sys.stderr)\n"
            "    sys.exit(3)\n"
            "sys.exit(4)\n",
            {**self.env, **env},
        )
        # Exit 3 is the 3.14+ case; anything else means the probe itself broke.
        if probe.returncode == 3:
            self.skipTest(
                f"this Python does not raise OSError for a directory zone: {probe.stderr.strip()}"
            )
        self.assertEqual(probe.returncode, 0, probe.stderr)
        result = self.utc("Europe", "2025-03-31 09:00-10:00", extra_env=env)
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(result.stdout, "")
        self.assertIn("Unknown time zone", result.stderr)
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
