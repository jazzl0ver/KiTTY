#!/usr/bin/env bash
set -euo pipefail

PUTTY_TAG="0.76"          # нужная версия PuTTY
PUTTY_DIR="putty"
PATCH_DIR="putty-patches"
EXTRA_DIR="putty-extras"
MAKEFILE="MAKEFILE.MINGW"

# --- 1. Инициализация подмодуля ---
if [ ! -d "$PUTTY_DIR/.git" ]; then
    echo "[INFO] Initializing PuTTY submodule..."
    git submodule update --init --recursive
else
    echo "[INFO] PuTTY submodule already initialized."
fi

# --- 2. Проверяем и переключаемся на нужный тег/коммит ---
cd "$PUTTY_DIR"
CURRENT_TAG=$(git describe --tags --exact-match 2>/dev/null || echo "")
CURRENT_COMMIT=$(git rev-parse HEAD)

if [ "$CURRENT_TAG" != "$PUTTY_TAG" ]; then
    echo "[INFO] Checking out PuTTY version: $PUTTY_TAG"
    git fetch --tags
    git checkout "$PUTTY_TAG"
else
    echo "[INFO] PuTTY already at tag $PUTTY_TAG ($CURRENT_COMMIT)"
fi
cd ..

# --- 3. Копируем дополнительные файлы и применяем патчи ---
echo "[INFO] Copying extras and applying patches ..."
docker run --rm -i -u $(id -u):$(id -g) -v $(pwd)/../builds:/builds -v $(pwd):/sources --entrypoint "/bin/bash" jazzl0ver/cross-gcc -c "make -f MAKEFILE.MINGW prepare"

# --- 5. Сборка ---
echo "[INFO] Building PuTTY with $MAKEFILE ..."
docker run --rm -i -u $(id -u):$(id -g) -v $(pwd)/../builds:/builds -v $(pwd):/sources --entrypoint "/bin/bash" jazzl0ver/cross-gcc -c "cd putty/windows; make -f MAKEFILE.MINGW cross64; cd /builds ; ls -l"

echo "[SUCCESS] Build completed successfully."
