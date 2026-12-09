"""Tests for the routine prompt in SKILL.md: the pin is checked before anything is fetched (CLOS-419)."""
import os
import subprocess
import tempfile
import unittest

SKILL = os.path.join(os.path.dirname(__file__), "..", "SKILL.md")
URL = "https://github.com/somnio-software/somnio-ai-tools.git"


def fetch_line() -> str:
    """-> the prompt's line that fetches the pinned commit, exactly as SKILL.md writes it."""
    with open(SKILL, encoding="utf-8") as fh:
        return next(line for line in fh.read().splitlines() if line.startswith('[[ "$REF"'))


class TestFetchLine(unittest.TestCase):
    def test_only_main_or_a_full_sha_reaches_git_after_a_double_dash(self):
        with tempfile.TemporaryDirectory() as tmp:
            log, stub = os.path.join(tmp, "git.log"), os.path.join(tmp, "git")
            with open(stub, "w", encoding="utf-8") as fh:
                fh.write(f'#!/bin/sh\necho "$*" >> "{log}"\n')
            os.chmod(stub, 0o755)
            sha = "e160a38" + "0" * 33
            for ref, fetched in ((sha, True), ("main", True), (sha[:39], False), (sha.upper(), False),
                                 ("--upload-pack=touch x", False), (f"main\n{sha}", False)):
                with self.subTest(ref=ref):
                    env = {**os.environ, "PATH": f"{tmp}:{os.environ['PATH']}", "REF": ref, "TMPDIR": tmp}
                    subprocess.run(["bash", "-c", fetch_line()], env=env, check=False)
                    calls = []
                    if os.path.exists(log):
                        with open(log, encoding="utf-8") as fh:
                            calls = fh.read().splitlines()
                        os.remove(log)
                    fetch = f"-C {tmp}/somnio-ai-tools fetch -q --depth 1 -- {URL} {ref}"
                    self.assertEqual(fetch in calls, fetched, calls)
                    self.assertEqual(bool(calls), fetched, calls)


class TestSkillText(unittest.TestCase):  # CLOS-472: the steps are instructions; this pins their anchors
    @classmethod
    def setUpClass(cls):
        with open(SKILL, encoding="utf-8") as fh:
            cls.text = " ".join(fh.read().split())  # line wrapping cannot break an anchor

    def assert_says(self, anchor):
        self.assertTrue(anchor in self.text, f"SKILL.md lacks {anchor!r}")

    def test_every_audit_runs_whatever_its_size(self):
        self.assert_says("never a reason to skip, shorten or sample one")

    def test_an_incomplete_run_posts_a_distinct_title_a_dry_run_included(self):
        self.assert_says("incomplete, <N> of <M> audits")
        self.assert_says("unless the run is incomplete")

    def test_a_dry_run_lists_what_would_be_uploaded_without_links(self):
        self.assert_says('(in a dry run: "would be uploaded", without links)')


if __name__ == "__main__":
    unittest.main()
