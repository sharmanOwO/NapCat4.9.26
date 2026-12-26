"""Create per-install defaults only when missing. Do not print the token."""
from pathlib import Path
import json
import os
import secrets


def initialize(app=Path('/app')):
    config = app / 'napcat' / 'config'
    config.mkdir(exist_ok=True, parents=True)
    defaults = config / 'napcat.json'
    if not defaults.exists():
        with defaults.open('xb') as dst:
            dst.write((app / 'default-napcat.json').read_bytes())
    web = config / 'webui.json'
    if not web.exists():
        settings = {
            'host': '0.0.0.0',
            'prefix': os.environ.get('WEBUI_PREFIX', ''),
            'port': 6099,
            'token': os.environ.get('WEBUI_TOKEN') or secrets.token_hex(24),
            'loginRate': 3,
        }
        with os.fdopen(os.open(web, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600), 'w') as dst:
            json.dump(settings, dst, indent=2)
            dst.write('\n')


if __name__ == '__main__':
    initialize()
