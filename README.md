# TA-Agent-Kit

个人技术美术工作流与工具库。Unity 工程提供场景、材质、参考图与实验参数。

## 第一次使用

在本仓库根目录打开 PowerShell 7。将下面的路径替换为要检查的 Unity 工程根目录。

```powershell
./tools/Get-UnityPipeline.ps1 -ProjectPath 'F:/Unity/Unity project/MyTest'
```

每行显示一个画质档位、管线配置来源和资产路径。工具读取 Unity 文本配置，按 GUID 查找 Assets 和 Packages 下的 .meta 文件。未找到的引用会保留 GUID，方便继续排查包缓存或缺失资源。

## 在 Codex 中使用

将 skills/unity-project-analysis 目录链接到用户目录 ~/.agents/skills/unity-project-analysis 后，在目标 Unity 工程的新会话里输入：

> $unity-project-analysis 请检查 Unity 版本、URP 包来源和各画质档位的管线，并列出依据。

## 以后怎样扩展

- `skills/<任务名>/SKILL.md` 描述排查流程。单个流程私用的脚本和资料放在同目录的 `scripts/` 和 `references/`。
- `tools/` 放可独立运行的工具。新增工具时给出可复现的调用示例。
- 需要调用 UnityEditor API 时，在 `packages/` 下创建 Unity 包。
- 项目专属规则、案例和预期结果跟随各自的 Unity 仓库。
