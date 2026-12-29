"""Command-line tests. Everything runs on a throwaway copy with a throwaway HOME."""
import os
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent


class Cli(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp(prefix="lumen-cli-"))
        self.addCleanup(shutil.rmtree, self.tmp, True)
        self.app = self.tmp / "app"
        theme = self.app / "sddm" / "lumen"
        theme.mkdir(parents=True)
        (self.app / "bin").mkdir()
        shutil.copy2(REPO / "bin" / "lumen", self.app / "bin" / "lumen")
        shutil.copy2(REPO / "sddm" / "lumen" / "theme.conf", theme)
        (theme / "themes").symlink_to(REPO / "themes")
        self.theme = theme
        # A fake installer, so "uninstall" can never remove anything real.
        self.script(self.app / "install.sh", 'echo "installer called: $*"')
        # Fake sudo and pkexec, so no test can gain rights or open a password box.
        fake = self.tmp / "fake"
        fake.mkdir()
        self.script(fake / "sudo", "exit 1")
        self.script(fake / "pkexec", "exit 1")
        self.env = {
            "PATH": f"{fake}:{os.environ['PATH']}",
            "HOME": str(self.tmp / "home"),
            "XDG_STATE_HOME": str(self.tmp / "state"),
            "XDG_DATA_HOME": str(self.tmp / "data"),
            "LUMEN_QT_BIN": str(self.tmp / "no-runner"),
            "LANG": "C.UTF-8",
        }

    def script(self, path, body):
        path.write_text(f"#!/bin/bash\n{body}\n")
        path.chmod(0o755)

    def run_lumen(self, *args, code=0):
        r = subprocess.run([str(self.app / "bin" / "lumen"), *args], env=self.env,
                           stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=30)
        self.assertEqual(r.returncode, code, f"lumen {args}: {r.stdout}{r.stderr}")
        return r.stdout + r.stderr

    def get(self):
        return self.run_lumen("get").strip()

    def test_list(self):
        out = self.run_lumen("list")
        self.assertIn("39 designs total", out)
        self.assertIn("<-- in use", out)

    def test_set_get_undo(self):
        self.assertEqual(self.get(), "star")
        self.run_lumen("set", "koi")
        self.assertEqual(self.get(), "koi")
        self.run_lumen("set", "ink")
        self.run_lumen("undo")
        self.assertEqual(self.get(), "koi")
        self.assertIn("nothing to undo", self.run_lumen("undo", code=2))

    def test_bad_names_change_nothing(self):
        for name in ("nope", "../x", "a;rm -rf x", "$(id)", "KOI"):
            self.run_lumen("set", name, code=2)
            self.run_lumen("test", name, code=2)
        self.assertEqual(self.get(), "star")

    def test_missing_name_says_what_to_do(self):
        for command in ("set", "test"):
            self.assertIn("lumen list", self.run_lumen(command, code=2))

    def test_help_succeeds(self):
        for word in ("help", "--help", "-h"):
            self.assertIn("lumen doctor", self.run_lumen(word))

    def test_unknown_command_fails(self):
        self.assertIn("Usage", self.run_lumen("bogus", code=2))

    def test_config_without_a_design_means_star(self):
        (self.theme / "theme.conf").write_text("")
        self.assertEqual(self.get(), "star")

    def test_empty_user_file_falls_back_to_shipped_default(self):
        (self.theme / "theme.conf.user").write_text("[General]\n")
        self.assertEqual(self.get(), "star")

    def test_missing_installation(self):
        (self.theme / "theme.conf").unlink()
        self.assertIn("install.sh", self.run_lumen("get", code=2))
        self.assertIn("install.sh", self.run_lumen("set", "koi", code=2))

    def test_no_permission_to_save(self):
        if os.geteuid() == 0:
            self.skipTest("root can write anywhere")
        conf = self.theme / "theme.conf"
        conf.chmod(0o444)
        self.theme.chmod(0o555)
        self.addCleanup(self.theme.chmod, 0o755)
        self.assertIn("not saved", self.run_lumen("set", "koi", code=2))
        self.assertIn("current=star", conf.read_text())

    def test_missing_runner(self):
        self.assertIn("install.sh", self.run_lumen("open", code=2))
        self.assertIn("install.sh", self.run_lumen("test", "koi", code=2))

    def test_doctor_changes_nothing(self):
        before = (self.theme / "theme.conf").read_text()
        out = self.run_lumen("doctor")
        self.assertIn("39 designs", out)
        self.assertIn("MISSING", out)
        self.assertEqual((self.theme / "theme.conf").read_text(), before)

    def test_uninstall_hands_over_to_installer(self):
        self.assertIn("installer called: --uninstall", self.run_lumen("uninstall"))

    def test_update_pulls_then_installs(self):
        def git(*args, cwd):
            subprocess.run(["git", "-c", "user.name=t", "-c", "user.email=t@localhost", *args],
                           cwd=cwd, env=self.env, check=True, capture_output=True)
        source = self.tmp / "upstream"
        source.mkdir()
        self.script(source / "install.sh", 'echo "new installer ran"')
        git("init", "-q", cwd=source)
        git("add", "install.sh", cwd=source)
        git("commit", "-qm", "v", cwd=source)
        self.env["LUMEN_REPO_URL"] = f"file://{source}"
        self.assertIn("new installer ran", self.run_lumen("update"))
        self.env["LUMEN_REPO_URL"] = f"file://{self.tmp}/gone"
        shutil.rmtree(source)
        self.assertIn("Could not download", self.run_lumen("update", code=2))


if __name__ == "__main__":
    unittest.main()
