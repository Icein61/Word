# 策略游戏客户端 · 项目回顾与独立练习

**[下载完整离线包（ZIP）](game-client-interview.zip?raw=true)**　解压后可直接打开网页，包含下方全部学习内容、模拟面试和练习。不用安装游戏或联网。

## 先口述，再核对

- **[在 GitHub 阅读 12 周课程](docs/lessons/README.md)**　每周从一个具体问题展开，附 98 条演算记录、60 次练习的参考判断、48 个面试追问和 12 个迁移案例。[36 页讲义](docs/lessons/handbook.pdf) · [离线交互版](docs/lessons/index.html)
- **[Lua 递归与深拷贝专题（ZIP）](lua-deep-copy.zip?raw=true)**　用一份带循环引用和共享子表的编队数据，完整走完 50 个动作。[18 页讲义](docs/lua-copy/lua-deep-copy.pdf) · [交互回放](docs/lua-copy/lua-deep-copy.html) · [逐步记录](docs/lua-copy/trace.tsv) · [教学脚本](docs/lua-copy/copy_lab.lua) · [使用方法](docs/lua-copy/README.txt)
- 暂时不方便写代码时，直接在解压目录打开 `docs/lessons/index.html`，选择周次后先猜下一步。递归专题建议在第 26、34 步停下，分别猜测下一次会返回哪张表。GitHub 浏览网页源码时请改用上面的在线文字版或 PDF。
- 每周记录与课程可互相跳转。口头答对只表示能解释，独立编码、真实设备和服务交互需要各自验证。案例和数值均为虚构练习。

## 经历与复盘

[项目经历](docs/resume.md) · [一页 Word 版](docs/resume.docx)　｜　[半年工作回顾](docs/work-summary.md) · [回顾 Word 版](docs/work-summary.docx)

这段工作采用 AI 编程助手协作，大部分实现由 Agent 完成，我参与了部分代码审查。项目经历说明职责范围，工作回顾区分已有实践和待验证的能力。练习材料里的技术回答由模拟候选人给出，不能用来证明个人当时的设计或编码贡献。

## 从第一小时开始

1. 打开 [12 周计划](docs/learning-plan.md) 或 [打印版](docs/learning-plan.docx)。先画两支队伍的成员表，预测修改一方会不会影响另一方。
2. 解压后打开 `docs/study.html`。每周做五次练习，分别记录任务进度和独立验收。隔约 48 小时做变式，7 天后复测。
3. 复制 `exercises` 目录作为个人练习区。编辑 [tasks.lua](exercises/tasks.lua) 的本周函数，在该目录中用 Lua 运行 `lua check.lua 1`。数字是周次，`lua check.lua all` 会运行 [全部样例检查](exercises/check.lua)。未填写的函数会提示 TODO。先用很小的输入排查循环，必要时按 Ctrl+C 停止。
4. 通过样例后，自己构造一次失败。记录哪个判断错了、为什么错、换个条件还能否独立修改。配套练习使用虚构数据，不依赖项目源代码。

## 想验证实现时

原 `exercises` 目录保留空白题，想独立作答时无需先看参考实现。以下脚本都只使用练习数据。进入 `solutions` 目录后运行。

| 文件 | 用途 |
| --- | --- |
| [reference.lua](solutions/reference.lua) | 12 道核心题的参考实现，函数与空白练习对应 |
| [replay.lua](solutions/replay.lua) | 运行 `lua replay.lua` 逐周推演，追加 2 等数字只输出对应周次 |
| [verify.lua](solutions/verify.lua) | 运行 `lua verify.lua` 检查边界，包含 8,748 组棋盘与操作、24 种排序输入 |

另可在临时目录中将参考实现复制为 `tasks.lua`，连同原练习的 `check.lua` 执行 `lua check.lua all`。不要覆盖自己的作答。练习已用 Lua 5.1.5 和 5.4.8 运行。界面和协议相关的案例只模拟规则，不包含真实环境的性能结论。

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
