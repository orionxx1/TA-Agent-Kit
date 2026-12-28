---
name: unity-project-analysis
description: 只读分析 Unity 工程的编辑器版本、渲染包来源、默认管线与各画质档位的管线覆盖。适用于接手项目、调查 URP 配置或比较画质档位。
---

从用户指定的工程根目录读取文件。使用相对路径给出证据，保留画质档位和目录的原始拼写。

1. 从 ProjectSettings/ProjectVersion.txt 读取 m_EditorVersion。
2. 对照 Packages/manifest.json 和 Packages/packages-lock.json 中的渲染包。若来源是 embedded，读取 Packages 下对应包的 package.json，按 name 匹配并报告 version。分别列出声明版本和实际可核实的版本。
3. 在工具库根目录用 PowerShell 7 执行 `./tools/Get-UnityPipeline.ps1 -ProjectPath '<工程根目录>'`。若从用户级链接进入，先解析链接目标再向上两级定位工具库。
4. 也可直接读取 ProjectSettings/GraphicsSettings.asset 的 m_CustomRenderPipeline 和 QualitySettings.asset 各档的 customRenderPipeline。空引用继承全局配置，两处均为空时使用内置管线。用 .meta 的 guid 反查资产，未解析的引用保留 GUID。
5. 输出版本、全局配置、画质档位与资产路径对照表。若用户询问运行时状态，说明还需在目标平台核实当前画质和 GraphicsSettings.currentRenderPipeline。仅凭目录名无法判定实际渲染路径。
