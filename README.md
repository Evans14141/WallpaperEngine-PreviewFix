# 小红车预览图还原为旧版

Wallpaper Engine（小红车）详情面板的一行 CSS 修复：**让标题、作者、分辨率、标签不再压在预览图上**，预览图完整显示，信息排在图片下方。

> A local CSS fix for Wallpaper Engine: the details panel no longer overlays the title/author/metadata on top of the preview image. See [English](#english) below.

## 改前 / 改后

| | 表现 |
|---|---|
| 改前 | 预览图底部有向下淡出的遮罩，元数据用负边距上拉，标题与作者直接盖在画面上 |
| 改后 | 预览图完整、无淡出，信息区块整体下移，不再遮挡画面 |

![修改后：预览图完整显示，标题与信息位于图片下方](docs/preview-after.png)

## 使用方法

1. 点本页右上角绿色的 **Code** → **Download ZIP**，解压到任意目录
2. 双击 `小红车预览图还原为旧版.bat`
3. 从系统托盘退出壁纸引擎，再重新打开（CSS 只在启动时加载）
4. 完成

还原到修改前：

```
小红车预览图还原为旧版.bat -Restore
```

## 脚本做了什么

- 自动探测安装目录：注册表 `HKCU\Software\Valve\Steam` → `libraryfolders.vdf` → 常见路径兜底
- 首次运行把每个 CSS 备份为 `*.css.dshbak`（仅一次，不覆盖）
- 幂等：每次运行先清除旧补丁块，再追加新块，重复执行结果一致
- 只改 CSS，不改任何可执行文件

## 原理

Wallpaper Engine 的界面是 CEF（Chromium）渲染的网页，皮肤样式位于：

```
<安装目录>\ui\dist\styles\*.css
```

原始设计里有两处配合，导致文字必然压在图上：

```css
/* 1. 预览图底部被强制淡出 */
.previewImage { mask-image: linear-gradient(to bottom, #000 45%, rgba(0,0,0,.2) 65%, transparent 85%) }

/* 2. 元数据被负边距上拉，叠到图片底部 */
.browseWallpaperDetailsMetadata { margin-top: calc(-100% + var(--browse-wallpaper-details-metadata-position) + ...) }
```

脚本向每个皮肤 CSS 末尾追加覆盖规则：

```css
.browseWallpaperDetailsMetadata { margin-top: 0 !important; margin-bottom: 0 !important }
.previewImage { -webkit-mask-image: none !important; mask-image: none !important }
.browseWallpaperDetailsViewInner { overflow: visible !important }
```

## 注意事项

- **Steam 更新或"验证文件完整性"会覆盖这些 CSS**，补丁失效，重新运行一次即可
- 如果 Steam 装在 `C:\Program Files (x86)\Steam` 这类受保护目录，写入样式会失败：右键 `.bat` → **以管理员身份运行**
- 双击 `.bat` 时如果 Windows SmartScreen 或杀软拦截，选"仍要运行"；脚本只读取和追加 CSS，可自行打开源码核对
- 部分杀软可能对修改 Steam 目录敏感，如被拦截请手动放行
- 该界面选择器随 Wallpaper Engine 版本可能变化（开发基于 2.8.x），若某次更新后失效，需要重新定位类名
- 脚本会自动检测壁纸引擎是否在运行，并提示重启

## 环境

- Windows 10 / 11
- PowerShell 5.1（系统自带）
- Wallpaper Engine 2.8.x

## English

A local CSS fix for **Wallpaper Engine**: the details panel no longer covers the preview image with title / author / resolution / tags.

**Usage**

1. Click **Code → Download ZIP** and extract anywhere.
2. Double-click `小红车预览图还原为旧版.bat`.
3. Quit Wallpaper Engine from the system tray, then launch it again.

**Restore**

```
小红车预览图还原为旧版.bat -Restore
```

Tested on Wallpaper Engine 2.8.x, Windows 10/11, PowerShell 5.1. Only local CSS files are modified — no executable, no DRM, no Steam account involved. Steam file verification or a game update will revert the change; just run the script again.

## 免责声明

本项目只修改**本地 UI 样式表**，不包含、不分发任何 Wallpaper Engine 资源文件，不涉及 DRM、联机、Steam 账号或创意工坊内容。修改前请自行备份；因版本更新或误操作导致的问题请用 `-Restore` 还原。

## License

[MIT](LICENSE)