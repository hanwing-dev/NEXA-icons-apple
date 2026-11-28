# NEXA 苹果图标包下载工具

## [⬇ 下载 Windows 一键下载工具](https://github.com/hanwing-dev/NEXA-icons-apple/releases/latest/download/NEXA-Apple-Icon-Downloader.zip)

**点链接下载工具 ZIP → 解压 → 双击 `Start-Download.cmd`。** 不需要 Python，不需要管理员权限。

工具会从清单里的原始来源下载 Apple 分类图标，核对 SHA-256，并在“文档 / NEXA-Icon-Packs”生成 **`NEXA-Apple-Icons.zip`**。运行结束会打开该文件夹。然后在 [NEXA](https://github.com/hanwing-dev/NEXA) 的设置 → 圆盘内容 → 选择图标 → 导入图标包中导入。

> 下载入口提供的是**下载工具**，不是仓库镜像托管的图片合集。图片在你运行工具后才从原始来源下载。部分来源可能暂时不可用，工具会生成已通过校验的部分并列出失败项，再次运行可复用已下载文件。

[查看原始图标网站](https://www.macosicongallery.com/) · [下载工具源码](Download-Icons.ps1) · [来源清单](catalog.json)

## 素材与许可

本仓库不托管苹果图片。图标、商标归其各自权利人；这里的 MIT 只适用于工具代码与原创文档，不给素材重新授权。本工具与 Apple 无隶属或背书关系。使用素材前请自行确认适用范围。

下载器仅请求清单中的 HTTPS 原始 CDN 地址，不上传任何文件、不修改系统设置。每个图标核对来源清单中的哈希值。包内附带来源记录。

## 离线打包

准备你已获授权使用的 PNG，按清单 `Id` 命名，例如 `finder.png`：

```sh
python build_pack.py --icons /path/to/authorized-pngs --output my-pack.zip
```

也可以用原创图片和自行编辑的清单制作自己的图标包。[NEXA 图标包格式](https://github.com/hanwing-dev/NEXA/blob/main/docs/ICON-PACKS.md)
