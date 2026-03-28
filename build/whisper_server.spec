# -*- mode: python ; coding: utf-8 -*-
# PyInstaller spec for whisper_server (onedir mode)

import os
import sys

block_cipher = None

a = Analysis(
    [os.path.join('..', 'whisper_server.py')],
    pathex=[],
    binaries=[],
    datas=[],
    hiddenimports=[
        'faster_whisper',
        'ctranslate2',
        'sounddevice',
        'numpy',
        'huggingface_hub',
        'tokenizers',
    ],
    hookspath=[],
    hooksconfig={},
    runtime_hooks=[],
    excludes=['tkinter', 'matplotlib', 'PIL', 'pytest'],
    win_no_prefer_redirects=False,
    win_private_assemblies=False,
    cipher=block_cipher,
    noarchive=False,
)

# Collect sounddevice PortAudio binaries
from PyInstaller.utils.hooks import collect_data_files, collect_all

a.datas += collect_data_files('sounddevice')

# Collect ctranslate2 (native C++ libs + data)
ct2_datas, ct2_binaries, ct2_hiddenimports = collect_all('ctranslate2')
# Ensure all entries are 3-tuples (src, dest, typecode)
a.datas += [(src, dest, 'DATA') if len(e) == 2 else e for e in ct2_datas for src, dest in [e[:2]]]
a.binaries += [(src, dest, 'BINARY') if len(e) == 2 else e for e in ct2_binaries for src, dest in [e[:2]]]
a.hiddenimports += ct2_hiddenimports

pyz = PYZ(a.pure, a.zipped_data, cipher=block_cipher)

exe = EXE(
    pyz,
    a.scripts,
    [],
    exclude_binaries=True,
    name='whisper_server',
    debug=False,
    bootloader_ignore_signals=False,
    strip=False,
    upx=False,  # Avoid UPX to reduce AV false positives
    console=True,  # Required — AHK hides the window via "Hide" flag
    icon=os.path.join('..', 'CouchPotato.ico'),
)

coll = COLLECT(
    exe,
    a.binaries,
    a.zipfiles,
    a.datas,
    strip=False,
    upx=False,
    name='whisper_server',
)
