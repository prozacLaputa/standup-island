# 起身岛 · StandUp Island

[![macOS 13+](https://img.shields.io/badge/macOS-13%2B-000000?logo=apple)](https://www.apple.com/macos/)
[![Swift 6](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)](https://www.swift.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-2ea44f.svg)](LICENSE)

简体中文 | [English](README_EN.md)

> 一只住在 Mac 顶部的小水滴，温柔提醒你喝口水、站起来走一会。

<p align="center">
  <img src="docs/screenshots/settings-light.png" width="820" alt="起身岛浅色设置界面">
</p>

## 简介

起身岛是一款原生 macOS 菜单栏应用。它会在你设定的工作时段内，通过屏幕顶部中央的“灵动岛式”浮层提醒你补水、走动或放松肩颈。

应用完全在本机运行，不联网、不收集数据，也不会修改系统刘海区域。顶部提醒由原生 AppKit 浮层实现，设置界面使用 SwiftUI 构建。

## 功能特性

- 顶部灵动岛式提醒，支持动画展开与可配置的停留方式
- 原创水滴助手“小滴”，提醒时会轻轻探头
- 喝水、走动、肩颈放松三类轮换话术
- 跟随系统、浅色、深色三种外观
- 自定义提醒间隔、生效星期和每日时段
- 默认周一至周五 09:00–21:00，每 60 分钟提醒
- 提醒默认停留 60 秒，可在 15–300 秒之间调整，也可保持显示直到点击
- 提醒锚定在生效起点生成固定时间槽，测试和点击操作不会把下一次提醒顺延
- 支持“完成”和“10 分钟后再提醒”
- 锁屏、息屏或睡眠时保留到期提醒，回来后 30 分钟内智能补一次
- 菜单栏快速暂停、测试提醒和打开设置
- 配置仅保存在本机 UserDefaults

## 截图

| 浅色设置 | 深色设置 |
| --- | --- |
| ![浅色设置](docs/screenshots/settings-light.png) | ![深色设置](docs/screenshots/settings-dark.png) |

![灵动岛提醒](docs/screenshots/island-reminder.png)

## 环境要求

- macOS 13 Ventura 或更高版本
- 当前 Release 提供 Apple Silicon（arm64）版本

## 安装

1. 从 [最新 Release](https://github.com/prozacLaputa/standup-island/releases/latest) 下载 `StandUpIsland-v1.1.0-macos-arm64.zip`。
2. 解压后将“起身岛.app”拖入“应用程序”文件夹。
3. 首次启动时，在 Finder 中右键应用并选择“打开”。

当前公开构建使用 ad-hoc 签名，尚未进行 Apple Developer ID 公证。不要关闭 Gatekeeper；右键“打开”即可保留系统安全提示。

## 使用

1. 打开应用后，菜单栏会出现水滴图标。
2. 点击“打开设置”，选择提醒间隔、停留时间、工作日、起止时间和外观；也可以让提醒一直显示到点击。
3. 点击“测试灵动岛”只预览提醒，不会改变正式排期。
4. 到点后可选择“喝到水啦 / 我动起来了”，或者延后 10 分钟；延后提醒也不会改变下一次正式时间槽。
5. 如果到点时处于锁屏、息屏或睡眠状态，回到电脑前 30 分钟内会补一次提醒；超过 30 分钟则跳过旧提醒。

应用必须保持运行才能提醒。退出应用或重启 Mac 后，需要再次手动打开。

## 快捷键

| 快捷键 | 操作 |
| --- | --- |
| ⌘, | 打开设置 |
| ⌘Q | 退出起身岛 |

## 开发

```sh
./scripts/test.sh
./scripts/build-app.sh
```

构建产物位于 `dist/起身岛.app`。项目使用 Swift Package Manager，不依赖第三方运行库。

## 更新日志

见 [CHANGELOG.md](CHANGELOG.md)。

## 许可证

本项目使用 [MIT License](LICENSE)。
