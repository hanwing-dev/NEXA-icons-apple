# NEXA Apple icon pack tooling

适用于 [NEXA](https://github.com/hanwing-dev/NEXA) 的独立图标包清单和离线打包工具。

**本仓库不包含苹果应用图片，也不自动下载图片。** `catalog.json` 是历史来源与哈希元数据，不构成分发许可。Apple 及各应用图标、商标权利归其权利人；本仓库的 MIT 只适用于工具代码和原创文档。

准备你已获授权使用的 PNG，按 `catalog.json` 中的 `Id` 命名，例如 `finder.png`。然后运行：

```sh
python build_pack.py --icons /path/to/authorized-pngs --output my-pack.zip
```

在 NEXA 的设置 → 圆盘内容 → 选择图标 → 导入图标包中导入输出 ZIP。你也可以仅使用自己的原创图片，修改对应的显示名称和别名。
