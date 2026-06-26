#!/usr/bin/env bash
set -e

# Buildroot автоматически экспортирует множество переменных, включая:
# ${BINARIES_DIR} - папка с готовыми образами (output/images)
# ${BR2_EXTERNAL_MILK_V_DUO_CLEAN_PATH} - путь к вашему слою external

PREBUILT_DIR="${BR2_EXTERNAL_MILK_V_DUO_CLEAN_PATH}/board/milkv-duo256/prebuilt"

# 1. Copy fip.bin to images dir, so genimage can find it
if [ -f "${PREBUILT_DIR}/fip.bin" ]; then
    echo "=== Copying fip.bin to binaries directory ==="
    cp "${PREBUILT_DIR}/fip.bin" "${BINARIES_DIR}/"
else
    echo "ERROR: fip.bin not found in ${PREBUILT_DIR}"
    exit 1
fi

# 2. Parse arguments safely
# If Buildroot sends "-c /path/to/cfg" as a single string, $1 contains both.
# We can just check if the config path was passed as the second positional arg,
# or extract it if it was mashed into the first one.
if [ "$1" = "-c" ] && [ -n "$2" ]; then
    GENIMAGE_CFG="$2"
elif [[ "$1" == -c* ]]; then
    # Handle the case where Buildroot passes it as a single string "-c /path..."
    GENIMAGE_CFG="${1#* }"
else
    # Fallback: if arguments are completely messed up, use the direct path via environment variable
    GENIMAGE_CFG="${BR2_EXTERNAL_MILK_V_DUO_CLEAN_PATH}/board/milkv-duo256/genimage.cfg"
fi

if [ ! -f "${GENIMAGE_CFG}" ]; then
    echo "ERROR: genimage configuration file not found at: ${GENIMAGE_CFG}"
    exit 1
fi

echo "Using genimage config: ${GENIMAGE_CFG}"

# 3. Call genimage in the same way Buildroot does
# Create temp directory for genimage work to prevent garbage
GENIMAGE_TMP="${BUILD_DIR}/genimage.tmp"
rm -rf "${GENIMAGE_TMP}"

echo "=== Generating SD card image using genimage ==="
genimage \
    --rootpath "${TARGET_DIR}" \
    --tmppath "${GENIMAGE_TMP}" \
    --inputpath "${BINARIES_DIR}" \
    --outputpath "${BINARIES_DIR}" \
    --config "${GENIMAGE_CFG}"

exit 0