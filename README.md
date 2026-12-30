# 策略游戏客户端 · 项目回顾与独立练习

**[下载完整离线包（ZIP）](game-client-interview.zip?raw=true)**　包含 15 份资料、2 个 Lua 练习文件和使用说明。

[项目经历](docs/resume.md) · [一页 Word 版](docs/resume.docx)　｜　[半年工作回顾](docs/work-summary.md) · [回顾 Word 版](docs/work-summary.docx)

这段工作采用 AI 编程助手协作，大部分实现由 Agent 完成，我参与了部分代码审查。项目经历说明职责范围，工作回顾区分已有实践和待验证的能力。练习材料里的技术回答由模拟候选人给出，不能用来证明个人当时的设计或编码贡献。

## 从第一小时开始

1. 打开 [12 周计划](docs/learning-plan.md) 或 [打印版](docs/learning-plan.docx)。先画两支队伍的成员表，预测修改一方会不会影响另一方。
2. 解压后打开 `docs/study.html`。每周做五次练习，分别记录任务进度和独立验收。隔约 48 小时做变式，7 天后复测。
3. 复制 `exercises` 目录作为个人练习区。编辑 [tasks.lua](exercises/tasks.lua) 的本周函数，在该目录中用 Lua 运行 `lua check.lua 1`。数字是周次，`lua check.lua all` 会运行 [全部样例检查](exercises/check.lua)。未填写的函数会提示 TODO。先用很小的输入排查循环，必要时按 Ctrl+C 停止。
4. 通过样例后，自己构造一次失败。记录哪个判断错了、为什么错、换个条件还能否独立修改。配套练习使用虚构数据，不依赖项目源代码。

## 离线资料

网页下载后可离线使用。请保留相对目录。GitHub 直接预览 HTML 时会显示源码。

| 入口 | 练习内容 |
| --- | --- |
| [学习记录](docs/study.html) | 12 周、60 次动手练习，附验收项、笔记和导入导出 |
| [项目复盘](docs/project-review.html) | 按主题检索 12 个技术案例，回看设计条件和反例 |
| [交互白板](docs/whiteboard.html) | 单步推演 3 种棋盘、6 种回包场景 |
| [专项题库](docs/practice.html) | 12 个专题、60 组主问与追问，支持遮答、自评与打印 |
| [面试练习](docs/interview-guide.md) | 开场时怎样说明实际分工，怎样把参考回答改成验证题 |
| 第一场　[网页](docs/board-interview.html) · [Word](docs/board-interview.docx) | 29 轮模拟问答，涉及棋盘、选关、投票、昼夜与交付 |
| 第二场　[网页](docs/client-interview.html) · [Word](docs/client-interview.docx) | 34 轮模拟问答，涉及编队、奖池、领奖、治疗、排序、资源与多端适配 |

学习页和题库会尝试使用当前浏览器的本地存储，移动文件或更换设备前请导出。两场模拟面试的笔记仅在当前页面保留。练习记录请保存在个人设备上，避免写入真实项目数据。
