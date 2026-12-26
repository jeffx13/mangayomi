"""Writes what AltStore, SideStore and Feather read to offer the app:

    python -I tool/sideload_source.py Tabiyomi-v0.9.99-ios.ipa v0.9.99 > source.json

The release run attaches it to every release, so
releases/latest/download/source.json always offers the newest one. By hand,
GITHUB_REPOSITORY has to name the repository, as it does in a run.
"""

import datetime
import json
import os
import pathlib
import plistlib
import sys
import zipfile

REPO = os.environ['GITHUB_REPOSITORY']
ROOT = pathlib.Path(__file__).resolve().parent.parent


def source(ipa, tag):
    with zipfile.ZipFile(ipa) as z:
        info = plistlib.loads(z.read('Payload/Runner.app/Info.plist'))
    page = f'https://github.com/{REPO}'
    raw = f'https://raw.githubusercontent.com/{REPO}/{tag}'
    looks = {'iconURL': f'{raw}/assets/app_icons/tabiyomi-blue.png', 'tintColor': '#3A5A98'}
    pictures = [
        f'{raw}/{p.relative_to(ROOT).as_posix()}' for p in sorted((ROOT / 'repo/images/phone').glob('*.png'))
    ]
    version = {
        'version': info['CFBundleShortVersionString'],
        'buildVersion': info['CFBundleVersion'],
        'date': datetime.datetime.now(datetime.UTC).strftime('%Y-%m-%dT%H:%M:%SZ'),
        'localizedDescription': f'{page}/releases/tag/{tag}',
        'downloadURL': f'{page}/releases/download/{tag}/{ipa.name}',
        'size': ipa.stat().st_size,
        'minOSVersion': info['MinimumOSVersion'],
    }
    app = {
        'name': 'Tabiyomi',
        'bundleIdentifier': info['CFBundleIdentifier'],
        'developerName': 'jeffx13',
        'subtitle': 'Read manga and novels, watch anime',
        'localizedDescription': 'An open-source app for reading manga and novels and watching anime, from '
        'extensions you add and from files of your own.',
        **looks,
        'category': 'entertainment',
        'screenshots': pictures,
        'versions': [version],
        'appPermissions': {
            'entitlements': [],
            'privacy': {k: v for k, v in info.items() if k.endswith('UsageDescription')},
        },
        # Read by older versions of the three.
        'version': version['version'],
        'versionDate': version['date'],
        'versionDescription': version['localizedDescription'],
        'downloadURL': version['downloadURL'],
        'size': version['size'],
        'screenshotURLs': pictures,
    }
    return {
        'name': 'Tabiyomi',
        'identifier': info['CFBundleIdentifier'],
        'subtitle': 'The releases of Tabiyomi',
        'website': page,
        **looks,
        'apps': [app],
        'news': [],
    }


if __name__ == '__main__':
    json.dump(source(pathlib.Path(sys.argv[1]), sys.argv[2]), sys.stdout, ensure_ascii=False, indent=2)
