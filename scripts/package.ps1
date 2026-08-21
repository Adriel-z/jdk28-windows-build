# 打包 Windows 安装包（MSI / EXE / zip）
# 前置: WiX 3.14 (C:\dev\wix)，JDK 镜像 C:\dev\jdk28b\images\jdk
$ErrorActionPreference = 'Stop'
$env:Path = 'C:\dev\wix;' + $env:Path
$img = 'C:\dev\jdk28b\images\jdk'
$out = 'C:\dev\installers'
New-Item -ItemType Directory -Force -Path $out | Out-Null

# --- 1. 免安装 zip ---
Compress-Archive -Path "$img\*" -DestinationPath "$out\OpenJDK28-windows-x64.zip" -CompressionLevel Optimal

# --- 2. 定制 WiX MSI（标准 JDK 布局 + 写系统 PATH + 自动升级旧版）---
# WiX 工程文件在仓库 wix/ 目录
$wixproj = 'C:\dev\jdk28-windows-build\wix'
heat.exe dir $img -cg JDKFiles -dr INSTALLDIR -srd -gg -sfrag -out "$wixproj\files.wxs"
# 注: 为所有组件添加 Win64="yes"（PowerShell 替换）
(Get-Content "$wixproj\files.wxs" -Raw) -replace '<Component Id="','<Component Win64="yes" Id="' |
  Set-Content "$wixproj\files.wxs" -NoNewline -Encoding UTF8
candle.exe -nologo -arch x64 -ext WixUIExtension -out C:\dev\wixproj\obj\ "$wixproj\main.wxs" "$wixproj\files.wxs"
light.exe -nologo -ext WixUIExtension -b $img -out "$out\OpenJDK28-28.0.0.msi" C:\dev\wixproj\obj\main.wixobj C:\dev\wixproj\obj\files.wixobj

# --- 3. EXE 引导包（WiX Burn，内嵌 MSI）---
candle.exe -nologo -arch x64 -ext WixBalExtension -out C:\dev\wixproj\obj\ "$wixproj\bundle.wxs"
light.exe -nologo -ext WixBalExtension -ext WixUtilExtension -out "$out\OpenJDK28-28.0.0.exe" C:\dev\wixproj\obj\bundle.wixobj

Write-Host "产物: $out"
