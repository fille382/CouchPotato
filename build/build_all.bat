@echo off
echo ============================================
echo  CouchPotato Build Script
echo ============================================
echo.

cd /d "%~dp0"

REM Check for PyInstaller
where pyinstaller >nul 2>&1
if errorlevel 1 (
    echo ERROR: PyInstaller not found. Install with: pip install pyinstaller
    exit /b 1
)

REM Check for Ahk2Exe
set AHK2EXE="C:\Program Files\AutoHotkey\Compiler\Ahk2Exe.exe"
if not exist %AHK2EXE% (
    echo WARNING: Ahk2Exe not found at %AHK2EXE%
    echo Skipping AHK compilation. Install AutoHotkey v2 to compile.
    set SKIP_AHK=1
)

echo.
echo [1/5] Building whisper_server (onedir)...
echo      This may take a few minutes...
pyinstaller --clean --noconfirm whisper_server.spec
if errorlevel 1 (
    echo ERROR: whisper_server build failed!
    exit /b 1
)
echo      Done!

echo.
echo [2/5] Building media_control (onefile)...
pyinstaller --onefile --noconsole --clean --noconfirm ^
    --name media_control ^
    --icon ..\CouchPotato.ico ^
    --exclude-module tkinter ^
    --exclude-module matplotlib ^
    --upx-exclude=* ^
    ..\media_control.py
if errorlevel 1 (
    echo ERROR: media_control build failed!
    exit /b 1
)
echo      Done!

echo.
echo [3/5] Building block_controller_keys (onefile)...
pyinstaller --onefile --noconsole --clean --noconfirm ^
    --name block_controller_keys ^
    --icon ..\CouchPotato.ico ^
    --exclude-module tkinter ^
    --exclude-module matplotlib ^
    --upx-exclude=* ^
    ..\block_controller_keys.py
if errorlevel 1 (
    echo ERROR: block_controller_keys build failed!
    exit /b 1
)
echo      Done!

echo.
echo [4/5] Building model_downloader (onefile)...
pyinstaller --onefile --noconsole --clean --noconfirm ^
    --name model_downloader ^
    --icon ..\CouchPotato.ico ^
    --exclude-module tkinter ^
    --exclude-module matplotlib ^
    --hidden-import huggingface_hub ^
    --hidden-import tqdm ^
    --upx-exclude=* ^
    ..\model_downloader.py
if errorlevel 1 (
    echo ERROR: model_downloader build failed!
    exit /b 1
)
echo      Done!

echo.
if defined SKIP_AHK (
    echo [5/5] Skipping AHK compilation (Ahk2Exe not found)
) else (
    echo [5/5] Compiling CouchPotato.ahk...
    %AHK2EXE% /in ..\CouchPotato.ahk /icon ..\CouchPotato.ico /out dist\CouchPotato.exe
    if errorlevel 1 (
        echo ERROR: AHK compilation failed!
        exit /b 1
    )
    echo      Done!
)

echo.
echo ============================================
echo  Assembling distribution folder...
echo ============================================

REM Create clean dist layout
set DIST=dist\CouchPotato
if exist "%DIST%" rmdir /s /q "%DIST%"
mkdir "%DIST%"

REM Copy main exe
if exist dist\CouchPotato.exe copy dist\CouchPotato.exe "%DIST%\"

REM Copy whisper_server (onedir = folder with _internal)
xcopy /E /I /Y dist\whisper_server "%DIST%\whisper_server"

REM Copy single-file exes
copy dist\media_control.exe "%DIST%\"
copy dist\block_controller_keys.exe "%DIST%\"
copy dist\model_downloader.exe "%DIST%\"

REM Copy icon
copy ..\CouchPotato.ico "%DIST%\"

echo.
echo ============================================
echo  Build complete!
echo  Output: build\dist\CouchPotato\
echo ============================================
echo.
dir "%DIST%" /b
