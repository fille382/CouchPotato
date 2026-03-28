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
from PyInstaller.utils.hooks import collect_data_files, collect_dynamic_libs
a.datas += collect_data_files('sounddevice')

# Collect ctranslate2 native libraries
a.binaries += collect_dynamic_libs('ctranslate2')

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
    console=False,  # No console window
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
