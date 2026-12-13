<#
    小红车（Wallpaper Engine）预览图修复
    ------------------------------------------------------------
    作用：让详情面板的标题/作者/分辨率/标签不再压在预览图上，
          预览图完整显示，信息排在图片下方。
    原理：向 ui\dist\styles\*.css 追加覆盖规则
          1) 取消预览图底部向下淡出的遮罩
          2) 取消信息区块的负边距上拉
    用法：
      双击「小红车预览图还原为旧版.bat」
      还原到修改前：  小红车预览图还原为旧版.bat -Restore
#>
param([switch]$Restore)

$ErrorActionPreference = 'Stop'
try { $host.UI.RawUI.WindowTitle = '小红车预览图还原为旧版' } catch {}

function Find-WeInstall {
    $cands = New-Object System.Collections.Generic.List[string]

    $steam = (Get-ItemProperty 'HKCU:\Software\Valve\Steam' -ErrorAction SilentlyContinue).SteamPath
    if ($steam) {
        $steam = $steam -replace '/', '\'
        $cands.Add((Join-Path $steam 'steamapps\common\wallpaper_engine'))
        $vdf = Join-Path $steam 'steamapps\libraryfolders.vdf'
        if (Test-Path $vdf) {
            foreach ($m in [regex]::Matches((Get-Content $vdf -Raw), '"path"\s+"([^"]+)"')) {
                $lib = $m.Groups[1].Value -replace '\\\\', '\'
                $cands.Add((Join-Path $lib 'steamapps\common\wallpaper_engine'))
            }
        }
    }
    foreach ($p in @(
        'D:\steam\steamapps\common\wallpaper_engine',
        'E:\SteamLibrary\steamapps\common\wallpaper_engine',
        'F:\SteamLibrary\steamapps\common\wallpaper_engine',
        'C:\Program Files (x86)\Steam\steamapps\common\wallpaper_engine'
    )) { $cands.Add($p) }

    foreach ($c in $cands) {
        if (Test-Path (Join-Path $c 'wallpaper64.exe')) { return $c }
    }
    return $null
}

$install = Find-WeInstall
if (-not $install) {
    Write-Host '未找到 Wallpaper Engine 安装目录。' -ForegroundColor Red
    Write-Host '请确认它已通过 Steam 安装，或自行在脚本里补充候选路径。' -ForegroundColor Gray
    exit 1
}

$styles = Join-Path $install 'ui\dist\styles'
if (-not (Test-Path $styles)) {
    Write-Host ('找到安装目录，但缺少样式目录：' + $styles) -ForegroundColor Red
    exit 1
}

Write-Host '========================================' -ForegroundColor DarkCyan
Write-Host ' 小红车预览图还原为旧版' -ForegroundColor Cyan
Write-Host '========================================' -ForegroundColor DarkCyan
Write-Host ('安装目录：' + $install) -ForegroundColor Gray
Write-Host ''

if ($Restore) {
    $n = 0
    foreach ($bak in Get-ChildItem $styles -Filter '*.css.dshbak') {
        $orig = $bak.FullName.Substring(0, $bak.FullName.Length - 7)
        Copy-Item $bak.FullName $orig -Force
        $n++
        Write-Host ('  [还原] ' + (Split-Path $orig -Leaf)) -ForegroundColor Yellow
    }
    if ($n -eq 0) {
        Write-Host '没有找到备份文件，无需还原。' -ForegroundColor Yellow
        exit 0
    }
    Write-Host ''
    Write-Host ('已还原 ' + $n + ' 个样式文件。请重启壁纸引擎。') -ForegroundColor Green
    exit 0
}

$cssLines = @(
    '',
    '/* === DSH: wallpaper details preview fix === */',
    '.browseWallpaperDetailsMetadata {',
    '  margin-top: 0 !important;',
    '  margin-bottom: 0 !important;',
    '}',
    '.previewImage {',
    '  -webkit-mask-image: none !important;',
    '  mask-image: none !important;',
    '}',
    '.browseWallpaperDetailsViewInner {',
    '  overflow: visible !important;',
    '}',
    '/* === end DSH === */',
    ''
)
$block = "`r`n" + ($cssLines -join "`r`n")

$files = Get-ChildItem $styles -Filter '*.css' |
         Where-Object { $_.Name -notmatch '\.dshbak$' -and $_.Name -ne 'vendor.css' }

if ($files.Count -eq 0) {
    Write-Host '没有找到可处理的样式文件。' -ForegroundColor Red
    exit 1
}

$patched = 0
foreach ($f in $files) {
    $bak = $f.FullName + '.dshbak'
    if (-not (Test-Path $bak)) { Copy-Item $f.FullName $bak -Force }

    $text = [System.IO.File]::ReadAllText($f.FullName)
    $text = [regex]::Replace($text, '(?s)\r?\n?/\* === DSH:.*?=== end DSH === \*/', '')
    $text = $text.TrimEnd() + $block

    [System.IO.File]::WriteAllText($f.FullName, $text, (New-Object System.Text.UTF8Encoding($false)))
    $patched++
    Write-Host ('  [完成] ' + $f.Name) -ForegroundColor Green
}

Write-Host ''
Write-Host ('共处理 ' + $patched + ' 个样式文件。') -ForegroundColor Green

if (Get-Process -Name wallpaper64 -ErrorAction SilentlyContinue) {
    Write-Host ''
    Write-Host '提示：壁纸引擎正在运行。' -ForegroundColor Yellow
    Write-Host '      请从系统托盘退出壁纸引擎，再重新打开，改动才会生效。' -ForegroundColor Yellow
} else {
    Write-Host '壁纸引擎当前未运行，下次启动即生效。' -ForegroundColor Gray
}

Write-Host ''
Write-Host '如需还原：在本目录执行  小红车预览图还原为旧版.bat -Restore' -ForegroundColor DarkGray