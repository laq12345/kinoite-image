# kinoite-image

个人 Fedora Kinoite 派生镜像（bootc 方案 B）：把原 rpm-ostree 分层的 18 个包 +
mihomo-party 烧进镜像，CI 每周构建，系统更新变成纯镜像拉取。

- 镜像：`ghcr.io/laq12345/kinoite-image:latest`（另有 `45.YYYYMMDD.0` 日期标签）
- 基底：`quay.io/fedora-ostree-desktops/kinoite:45`（Atomic Desktops SIG 每日构建，cosign 签名）

## 阶段 1：首次构建与发布

1. 仓库 `laq12345/kinoite-image` 已公开；推送文件即触发 Actions 构建（也可手动 Run workflow）
2. **关键**：首次推送后 ghcr 包默认私有。到
   `github.com/users/laq12345/packages/container/kinoite-image/settings`
   把 visibility 改为 **Public**，否则机器端无法匿名拉取
3. 验证：`podman pull ghcr.io/laq12345/kinoite-image:latest` 能拉即成功

## 阶段 2（可选）：本地试构建

```bash
bash fetch-rpms.sh
podman build -t localhost/kinoite-test -f Containerfile .
```

## 阶段 3：切换系统（一次重启，挑空闲时段）

```bash
# 0. 备份与留退路
rpm-ostree status --json > ~/ostree-status-backup.json
sudo ostree admin pin 0              # 永久钉住当前部署（含全部 18 个分层包）

# 1. 清掉客户端分层（也会清 kargs；之后不要再 rpm-ostree install）
rpm-ostree reset

# 2. 切换到个人镜像并重启
sudo bootc switch ghcr.io/laq12345/kinoite-image:latest
sudo systemctl reboot

# 3. 验证
bootc status                         # 应显示 ghcr.io/laq12345/kinoite-image
rpm-ostree status                    # 确认包都在、无分层

# 4. 开启自动更新（Fedora Atomic 默认未启用该 timer）
sudo systemctl enable --now bootc-fetch-apply-updates.timer
```

说明：
- 个人镜像未做 cosign 签名，走未验证引用即可；如日后要签名，CI 加
  cosign keyless（GitHub OIDC）再切 `--enforce-container-sigpolicy`
- `/home`、`/etc`、`/var`、Flatpak 全部保留；fcitx5/rime 用户配置不受影响
- 切换后系统内包齐全，无需重装任何东西

## 阶段 4：日常使用

- **更新**：`sudo bootc upgrade` + 重启（或等自动 timer）
- **加/删包**：改 Containerfile → push → CI 构建 → `bootc upgrade`。
  不要在机器上 `rpm-ostree install`，那会让 `bootc upgrade` 拒绝更新
- **升级 Fedora 大版本**：改 Containerfile 的 `FEDORA_VERSION` 与 CI 的
  `--build-arg`，等 Fedora 新版发布后构建
- **回滚**：
  - 临时：`sudo bootc rollback` + 重启（注意自动 timer 可能再次更新回来）
  - 彻底反悔：重启进 pinned 旧部署（ostree 跟踪、原分层包齐全）→
    `sudo ostree admin pin --unpin 0` → `rpm-ostree upgrade`
  - 或任意时刻 `sudo rpm-ostree rebase fedora:fedora/45/x86_64/kinoite` 切回官方 ostree 跟踪

## 文件说明

| 文件 | 用途 |
|---|---|
| Containerfile | 镜像定义：基底 + 18 包 + 本地 RPM + lint |
| fetch-rpms.sh | 下载 mihomo-party RPM 并校验 sha256（CI/本地共用） |
| .github/workflows/build.yml | 每周一构建推送 ghcr，latest + 日期双标签 |
