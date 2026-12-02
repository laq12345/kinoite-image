#!/usr/bin/env bash
# 下载镜像所需的本地 RPM 并校验 sha256（CI 与本地构建共用）
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p rpms

MIHOMO_VER="2.0.0"
MIHOMO_RPM="mihomo-party-linux-${MIHOMO_VER}-x86_64.rpm"
BASE_URL="https://github.com/mihomo-party-org/clash-party/releases/download/v${MIHOMO_VER}"

if [[ ! -f "rpms/${MIHOMO_RPM}" ]]; then
    curl -fL --retry 3 -o "rpms/${MIHOMO_RPM}" "${BASE_URL}/${MIHOMO_RPM}"
fi
curl -fL --retry 3 -o "rpms/${MIHOMO_RPM}.sha256" "${BASE_URL}/${MIHOMO_RPM}.sha256"

# 官方 sha256 文件仅含哈希值，需补上文件名再校验
echo "$(cat "rpms/${MIHOMO_RPM}.sha256")  rpms/${MIHOMO_RPM}" | sha256sum -c -
rm -f "rpms/${MIHOMO_RPM}.sha256"
