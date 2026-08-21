# 在 Windows 上构建 OpenJDK 28（对应 README 的构建方法）
# 用法: powershell -ExecutionPolicy Bypass -File build.ps1
$ErrorActionPreference = 'Stop'

$jdkSrc  = 'C:\path\to\jdk'          # openjdk/jdk @ 87e206b81e（已应用 patches/toolchain-locale.patch）
$bootJdk = 'C:\path\to\jdk26'        # Boot JDK 26/27/28
$buildDir = 'C:\dev\jdk28b'          # 短路径构建目录（避免 Windows 长路径问题）
$msysBash = 'C:\dev\msys64\usr\bin\bash.exe'

# 1. 配置（MSYS2 bash）
& $msysBash -lc "mkdir -p /c/dev/jdk28b && cd /c/dev/jdk28b && " +
    "bash '$($jdkSrc -replace '\\','/')/configure' " +
    "--with-boot-jdk='$($bootJdk -replace '\\','/')' " +
    '--disable-warnings-as-errors --with-jobs=8'

# 2. 编译完整镜像（约 1~2 小时）
& $msysBash -lc "cd /c/dev/jdk28b && make images LOG=info"

Write-Host "产物: C:\dev\jdk28b\images\jdk"
