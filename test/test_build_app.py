import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


class BuildAppTests(unittest.TestCase):
    def test_packages_current_swift_output_even_when_old_binary_exists(self):
        script = Path(__file__).resolve().parents[1] / "scripts/build_app.sh"
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "scripts").mkdir()
            shutil.copy2(script, root / "scripts/build_app.sh")
            (root / "Assets").mkdir()
            (root / "Assets/AppIcon.icns").touch()
            for location, content in [
                (".build/apple/Products/Release/EasyPaste", "old binary"),
                (".build/out/Products/Release/EasyPaste", "current binary"),
            ]:
                binary = root / location
                binary.parent.mkdir(parents=True, exist_ok=True)
                binary.write_text(content)
                binary.chmod(0o755)

            commands = root / "commands"
            commands.mkdir()
            stubs = {
                "swift": 'case " $* " in *" --show-bin-path "*) echo "$PWD/.build/out/Products/Release";; esac',
                "lipo": 'echo "Architectures in the fat file: x86_64 arm64"',
                "security": "exit 0",
                "codesign": "exit 0",
                "xattr": "exit 0",
                "pkgbuild": 'for arg do output="$arg"; done; touch "$output"',
            }
            for name, body in stubs.items():
                command = commands / name
                command.write_text("#!/bin/sh\n" + body + "\n")
                command.chmod(0o755)
            environment = dict(os.environ, PATH=str(commands) + ":" + os.environ["PATH"])
            environment.pop("EASYPASTE_CODESIGN_IDENTITY", None)
            environment.pop("EASYPASTE_INSTALLER_IDENTITY", None)
            result = subprocess.run(
                ["bash", "scripts/build_app.sh"], cwd=root, env=environment,
                capture_output=True, text=True,
            )
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            self.assertEqual(
                (root / "dist/EasyPaste.app/Contents/MacOS/EasyPaste").read_text(),
                "current binary",
            )


if __name__ == "__main__":
    unittest.main()
