#!/usr/bin/env python3
"""Exercise Darwin ABI configure probes without executing arm64e binaries."""
import argparse
from pathlib import Path
import os
import platform
import re
import shutil
import subprocess
import tempfile

parser = argparse.ArgumentParser()
parser.add_argument("--configure", action="store_true")
args = parser.parse_args()
root = Path(__file__).resolve().parents[1]
macro = root / "m4/whp-darwin-abi.m4"
text = macro.read_text()
checks = re.findall(r"AC_LANG_PROGRAM\(\[\[(.*?)\]\], \[\[\]\]\)", text, re.S)
assert len(checks) == 5, len(checks)
with tempfile.TemporaryDirectory() as tmp:
    work = Path(tmp)
    source = work / "probe.c"
    for i, check in enumerate(checks):
        source.write_text(check + "\nint main(void) { return 0; }\n")
        for arm, intrinsics, calls in [(0, 0, 0), (1, 0, 0), (1, 1, 0), (1, 0, 1), (1, 1, 1)]:
            flags = ["-D__has_feature(x)=" + str(calls)]
            if arm:
                flags.append("-D__arm64e__=1")
            if intrinsics:
                flags.append("-D__PTRAUTH__=1")
            cmd = ["cc", "-fsyntax-only", *flags, str(source)]
            ok = subprocess.run(cmd, capture_output=True).returncode == 0
            assert ok == (bool(arm and calls)
                          if i in (1, 3) else bool(arm)), (i, arm, intrinsics, calls)
    print("25 C/C++ target and authenticated-call compiler checks passed")
    if args.configure:
        assert shutil.which("autoconf")
        shutil.copy(macro, work)
        (work / "configure.ac").write_text(
            "AC_INIT([abi-probe], [1])\n"
            "AC_PROG_CC\nAC_PROG_CXX\n"
            "host_os=darwin\nhost_cpu=aarch64\n"
            'CFLAGS="$CFLAGS $TEST_CFLAGS"\n'
            'CXXFLAGS="$CXXFLAGS $TEST_CXXFLAGS"\n'
            "m4_include([whp-darwin-abi.m4])\n"
            "gt_DARWIN_ABI\ngt_DARWIN_CXX_ABI\nAC_OUTPUT\n"
        )
        subprocess.run(["autoconf"], cwd=work, check=True)
        good = work / "good.h"
        bad = work / "bad.h"
        good.write_text("#define __arm64e__ 1\n#define __PTRAUTH__ 1\n"
                        "#define __has_feature(x) 1\n")
        bad.write_text("#define __arm64e__ 1\n#define __PTRAUTH__ 1\n"
                       "#define __has_feature(x) 0\n")
        def configure(cflags, cxxflags, expected, message=""):
            env = dict(os.environ, TEST_CFLAGS=cflags, TEST_CXXFLAGS=cxxflags)
            result = subprocess.run(["./configure"], cwd=work, env=env,
                                    capture_output=True, text=True)
            assert (result.returncode == 0) == expected, result.stdout + result.stderr
            assert any(m in result.stdout + result.stderr for m in (message if isinstance(message, tuple) else (message,)))
        configure("", "", True)
        if platform.system() == "Darwin":
            # Report both features and the compiler identity if the runner's
            # native Apple compiler cannot provide the authenticated ABI.
            subprocess.run(["cc", "--version"], check=True)
            source.write_text(
                '#if __has_feature(ptrauth_calls)\nWHP_CALLS_YES\n#endif\n'
                '#ifdef __PTRAUTH__\nWHP_INTRINSICS_YES\n#endif\n')
            subprocess.run(["cc", "-arch", "arm64e", "-E", "-P", str(source)], check=True)
            configure("-arch arm64e", "", True)
            configure("-arch arm64e", "-arch arm64", False,
                      "C++ compiler target conflicts")
            configure("-arch arm64e -fno-ptrauth-calls", "-arch arm64e",
                      False, ("authenticated indirect calls", "arm64e was requested"))
        else:
            configure("-include " + str(good), "-include " + str(good), True)
            configure("-include " + str(bad), "-include " + str(good),
                      False, "authenticated indirect calls")
            configure("-include " + str(good), "--target=aarch64-apple-darwin",
                      False, "C++ compiler target conflicts")
        print("Generated configure ABI integration checks passed")
