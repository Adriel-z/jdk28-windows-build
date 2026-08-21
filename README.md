# OpenJDK 28 Windows Build (jdk28-windows-build)

在 Windows 上从源码编译的 **OpenJDK 28**（开发版）及对应的标准 Windows 安装包。

| 项目 | 值 |
|---|---|
| 源码仓库 | [openjdk/jdk](https://github.com/openjdk/jdk) @ `87e206b81e`（2026-08-18，`8388792: False positives in jdk_foreign test suite`） |
| 版本串 | `28-internal`（classfile major 72，JAVA_VERSION=28，JAVA_VERSION_DATE=2027-03-23） |
| 构建平台 | Windows 11 (10.0.26200) x64，MSYS2 + Visual Studio 2022 Build Tools (MSVC 14.44) + Boot JDK 26 |
| 产物 | MSI / EXE 安装包（写系统 PATH）+ JDK zip |

## 产物（GitHub Release）

- `OpenJDK28-28.0.0.msi` — 标准 Windows Installer（每机器安装、安装目录可选、**自动将 `bin` 写入系统 PATH 最前**、卸载自动移除、自动替换旧版 jpackage 安装包）
- `OpenJDK28-28.0.0.exe` — WiX Burn 引导包（内嵌 MSI）
- `OpenJDK28-windows-x64.zip` — 免安装 JDK 镜像

## Gitee 镜像

Gitee 单文件上限 100MB，产物在 [Gitee Release v28.0.0](https://gitee.com/takiet/jdk28-windows-build/releases) 以**分卷**（每卷 ≤90MB）发布：

1. 下载全部 `.part01/.part02/.part03` 与 `SHA256SUMS.txt` 到同一目录
2. 运行合并脚本还原：`powershell -ExecutionPolicy Bypass -File scripts/merge-parts.ps1 <下载目录>`
3. 脚本会校验 SHA256（与 GitHub Release 中的原始文件一致）

## 构建方法（Windows）

### 1. 环境准备

```powershell
# MSYS2 依赖
pacman -S --noconfirm --needed autoconf tar make zip unzip git diffutils
# 工具链：Visual Studio 2022 Build Tools（含 MSVC x64 + Windows SDK）
# Boot JDK：JDK 26/27/28 任一（本构建使用 Temurin 26）
```

### 2. 应用补丁（非英文 Windows 必需）

本仓库附带 `patches/toolchain-locale.patch`：修复 configure 在**非英文（如中文）** Visual Studio
环境下解析 `cl.exe` 版本横幅失败的问题（中文横幅 `用于 x64 的 Microsoft (R) C/C++ 优化编译器 19.44.35228 版`
不含 "Version"/"for x64" 字样，导致 configure 报 `Target CPU mismatch`）。

```bash
cd jdk   # openjdk/jdk @ 87e206b81e
git apply /path/to/jdk28-windows-build/patches/toolchain-locale.patch
```

### 3. 配置与编译

```bash
mkdir /c/dev/jdk28b && cd /c/dev/jdk28b
bash /path/to/jdk/configure \
  --with-boot-jdk=/path/to/jdk26 \
  --disable-warnings-as-errors \
  --with-jobs=8
make images          # 完整镜像，产物在 build 目录 images/jdk
```

### 4. 打包安装包

```powershell
# MSI/EXE：jpackage（需要 WiX 3.x，见 scripts/package.ps1）
# 或本仓库使用的定制 WiX 工程（写 PATH、标准 JDK 布局）：
#   heat dir images\jdk -cg JDKFiles -dr INSTALLDIR -srd -gg -sfrag -out files.wxs
#   candle -arch x64 main.wxs files.wxs && light -b images\jdk main.wixobj files.wixobj
```

详细命令见 [scripts/build.ps1](scripts/build.ps1) 与 [scripts/package.ps1](scripts/package.ps1)。

## 安装说明

- **MSI**：`msiexec /i OpenJDK28-28.0.0.msi`（静默：`/qn`）；安装后**新开** cmd 即可使用 `java`/`javac`
- **EXE**：双击运行（WiX Burn 引导）
- **zip**：解压后自行将 `bin` 加入 PATH

## 隐私说明

产物已做隐私检查：二进制与安装包中不含构建机用户名/用户目录路径（`Rollw`/`WorkBuddy` 等无残留），
`release` 文件仅含 `SOURCE=".:git:87e206b81e80+"`。构建在无个人信息的短路径（如 `C:\dev`）下进行即可复现。

## 许可证

OpenJDK 采用 GPLv2 + Classpath Exception，见 [LICENSE](LICENSE) 与 [ADDITIONAL_LICENSE_INFO](ADDITIONAL_LICENSE_INFO)。
