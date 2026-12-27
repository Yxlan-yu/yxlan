# Yxlan整合模块

Yxlan整合模块（模块 id `yxlan`），适用于 KernelSU / Magisk。

## 目录

- `module/`：模块文件，结构与安装 zip 内完全一致，可自行打包成 zip 安装。
- `module/app/YxlanApp.apk`：原生控制面板（Kotlin + Jetpack Compose + Miuix）。
- `THIRD_PARTY_NOTICES.md`：第三方组件声明。

## 安装

将 `module/` 目录打包为 zip（保持目录内文件在 zip 根目录），在 KernelSU / Magisk 管理器中选择安装，重启后生效。

## 许可

AGPL-3.0，见 `LICENSE`。
