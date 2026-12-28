"""Calls the GitHub API with the gh tool."""

import json
import subprocess


def gh_api(path, *args, data=None):
    """Calls the GitHub API, with data as the JSON body. Returns the parsed answer, or None when it is empty."""
    command = ["gh", "api", *args, path] + (["--input", "-"] if data is not None else [])
    result = subprocess.run(
        command, check=True, text=True, encoding="utf-8", stdout=subprocess.PIPE,
        input=None if data is None else json.dumps(data),
    )
    return json.loads(result.stdout) if result.stdout.strip() else None
