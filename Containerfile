# 个人 Kinoite 派生镜像
# 基底：Fedora Atomic Desktops SIG 官方容器镜像，与 ostree 版内容一致
ARG FEDORA_VERSION=45
FROM quay.io/fedora-ostree-desktops/kinoite:${FEDORA_VERSION}

# 原 rpm-ostree 分层包清单（2026-12-02 从 rpm-ostree status 记录）
RUN dnf install -y \
    fcitx5 fcitx5-autostart fcitx5-chinese-addons fcitx5-configtool \
    fcitx5-gtk fcitx5-qt fcitx5-rime fish fuse fuse-libs helix \
    input-remapper kde-l10n-zh_CN librime-lua librime-octagram \
    lm_sensors virt-install virt-manager \
    && dnf clean all

# 本地 RPM（由 fetch-rpms.sh 或 CI 下载，不进 git）
COPY rpms/ /tmp/rpms/
RUN dnf install -y /tmp/rpms/*.rpm && rm -rf /tmp/rpms && dnf clean all

# 构建产物合规检查（Fedora bootc 文档推荐）
RUN bootc container lint
