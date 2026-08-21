# 合并 Gitee 分卷产物（还原原始文件）
# 用法: 下载全部 .part 文件到同一目录后运行本脚本
# 用法: powershell -ExecutionPolicy Bypass -File merge-parts.ps1 <parts目录>
param([string]$PartsDir = '.')

$ErrorActionPreference = 'Stop'
$groups = Get-ChildItem -Path $PartsDir -Filter '*.part*' | Group-Object { $_.Name -replace '\.part\d+$','' }
$sums = @{}
if (Test-Path (Join-Path $PartsDir 'SHA256SUMS.txt')) {
    Get-Content (Join-Path $PartsDir 'SHA256SUMS.txt') | ForEach-Object {
        if ($_ -match '^([0-9a-f]{64})\s+(.+)$') { $sums[$matches[2]] = $matches[1] }
    }
}

foreach ($g in $groups) {
    $parts = $g.Group | Sort-Object Name
    $out = Join-Path $PartsDir $g.Name
    Write-Output ("merging {0} ({1} parts) -> {2} ..." -f $g.Name, $parts.Count, $out)
    $dst = [System.IO.File]::Create($out)
    try {
        foreach ($p in $parts) {
            $src = [System.IO.File]::OpenRead($p.FullName)
            try { $src.CopyTo($dst) } finally { $src.Dispose() }
        }
    } finally { $dst.Dispose() }
    if ($sums.ContainsKey($g.Name)) {
        $h = (Get-FileHash $out -Algorithm SHA256).Hash.ToLower()
        if ($h -eq $sums[$g.Name]) { Write-Output "  SHA256 OK" }
        else { Write-Output "  SHA256 MISMATCH! 期望 $($sums[$g.Name]) 实际 $h" }
    }
}
