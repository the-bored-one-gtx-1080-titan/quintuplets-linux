#!/usr/bin/env python3
"""Generate package repository index.json for each architecture."""
import json, os, tarfile

for arch in ['x86_64', 'aarch64']:
    arch_dir = f'/tmp/packages/repo/{arch}'
    if not os.path.isdir(arch_dir):
        continue

    packages = []
    for f in os.listdir(arch_dir):
        if f.endswith('.pkg.tar.zst'):
            try:
                with tarfile.open(os.path.join(arch_dir, f), 'r:zstd') as tf:
                    pkginfo = tf.extractfile('.PKGINFO').read().decode()
                    pkg = {}
                    for line in pkginfo.split('\n'):
                        if ' = ' in line:
                            k, v = line.split(' = ', 1)
                            pkg[k] = v
                    pkg['filename'] = f
                    packages.append(pkg)
            except Exception:
                pass

    with open(os.path.join(arch_dir, 'index.json'), 'w') as out:
        json.dump(packages, out, indent=2)