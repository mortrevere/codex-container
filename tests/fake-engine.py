#!/usr/bin/env python3
"""Record engine calls and execute bind-mount probes without a daemon."""

import json
import os
from pathlib import Path
import subprocess
import sys


args = sys.argv[1:]
with open(os.environ["ENGINE_LOG"], "a") as log:
    log.write(json.dumps([Path(sys.argv[0]).name, *args]) + "\n")

if args[0] == "run" and "/codex-container-init" in args and os.environ.get("ENGINE_ENV_LOG"):
    environment = {}
    for index, arg in enumerate(args):
        if arg == "-e":
            name, separator, value = args[index + 1].partition("=")
            environment[name] = value if separator else os.environ.get(name)
    Path(os.environ["ENGINE_ENV_LOG"]).write_text(
        json.dumps(environment)
    )
    if os.environ.get("BROWSER_TEST_URL"):
        mounts = {}
        for index, arg in enumerate(args):
            if arg == "-v":
                source, target, *_ = args[index + 1].split(":")
                mounts[target] = source
        client_env = {
            **os.environ,
            "CODEX_BROWSER_SOCKET": mounts["/codex-browser-relay"] + "/socket",
        }
        subprocess.run(
            [mounts["/usr/local/bin/codex-browser"], os.environ["BROWSER_TEST_URL"]],
            env=client_env, check=True,
        )
    sys.exit(int(os.environ.get("SESSION_EXIT_CODE", "0")))

if args[0] == "info":
    if os.environ.get("FAIL_INFO"):
        print("permission denied connecting to Docker socket", file=sys.stderr)
        sys.exit(1)
    if args[-1] == '{{.Host.RemoteSocket.Path}}':
        print(os.environ["PODMAN_SOCKET"])
    else:
        print(os.environ.get("SECURITY_OPTIONS", '["name=seccomp,profile=builtin"]'))
elif args[:2] == ["context", "inspect"]:
    print(os.environ.get("DOCKER_CONTEXT_ENDPOINT", "unix:///var/run/docker.sock"))
elif args[:2] == ["image", "inspect"]:
    sys.exit(int(os.environ.get("IMAGE_MISSING", "0")))
elif args[0] == "run" and "/codex-container-init" not in args:
    mounts = []
    for index, arg in enumerate(args):
        if arg == "-v":
            source, target = args[index + 1].rsplit(":", 1)
            mounts.append((source, target))
    if os.environ.get("FAIL_MOUNT") in [target for _, target in mounts]:
        print("mock engine: bind mount permission denied", file=sys.stderr)
        sys.exit(1)
    image_index = args.index(os.environ.get("IMAGE_NAME", "codex-container"))
    command = args[image_index + 1:]
    if skipped := os.environ.get("SKIP_PROBE"):
        command = [arg for arg in command if not arg.startswith(skipped + "/.codex-write-test.")]
    for index, arg in enumerate(command):
        for source, target in mounts:
            if arg == target or arg.startswith(target + "/"):
                command[index] = source + arg[len(target):]
                break
    if os.environ.get("PROBE_USERNS"):
        if args[args.index("--user") + 1] != "0:0":
            sys.exit("rootless probe must run as namespace root")
        command = ["unshare", "--user", "--map-root-user", *command]
    sys.exit(subprocess.run(command, check=False).returncode)
elif args[0] not in ("build", "tag", "run"):
    sys.exit("unexpected engine command")
