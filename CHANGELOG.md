# 更新日志

本文件记录本项目所有值得关注的变更。

格式基于 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/)，
并遵循 [语义化版本](https://semver.org/lang/zh-CN/)。

## [Unreleased]

## [1.0.0] - 2026-08-27

### 新增

- 原生 macOS 菜单栏常驻应用与顶部灵动岛式提醒。
- 原创水滴助手“小滴”与喝水、走动、肩颈放松轮换话术。
- 提醒间隔、生效星期和每日时段设置。
- 跟随系统、浅色和深色三种外观。
- 完成提醒、延后 10 分钟、自动收起与本地配置持久化。
- 锁屏、息屏和整机睡眠感知，以及回来后 30 分钟内的一次智能补提醒。
- 中英文项目文档、真实界面截图与可安装 Release 包。

### 变更

- 无。

### 修复

- 提醒时间改为锚定生效起点的固定时间槽，避免测试、完成或延后操作把后续提醒整体顺延。
- 测试预览与正式排期隔离；超过 30 分钟的旧提醒会跳过且不会积压。

[Unreleased]: https://github.com/prozacLaputa/standup-island/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/prozacLaputa/standup-island/releases/tag/v1.0.0
