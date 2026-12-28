---
name: unity-project-analysis
description: Inspect a Unity project's editor version, render pipeline package sources, global pipeline, and per-quality overrides in read-only mode. Use for project onboarding, URP configuration checks, or comparing quality levels.
---

<!--
中文说明：只读检查 Unity 工程，查明编辑器版本、渲染包来源，以及每个画质档位使用的管线资产。
示例：$unity-project-analysis 请对比各画质档位的渲染管线，列出资产路径和判断依据。
-->

Read the specified Unity project without modifying it. Cite project-relative paths and preserve the exact spelling of quality levels and asset paths.

## Editor and packages

- Read `m_EditorVersion` from `ProjectSettings/ProjectVersion.txt`.
- Compare render pipeline dependencies in `Packages/manifest.json` with their sources and versions in `Packages/packages-lock.json`. For an embedded package, match its `package.json` under `Packages/` by `name` and read `version`. Report the declared and verified versions separately.

## Pipeline assignments

Resolve the skill directory's junction or symlink before going up two directories to the TA-Agent-Kit root. From there, run this in PowerShell 7 with the absolute Unity project path:

```powershell
./tools/Get-UnityPipeline.ps1 -ProjectPath '<absolute project path>'
```

If the tool is unavailable or a mapping needs verification, inspect `m_CustomRenderPipeline` in `ProjectSettings/GraphicsSettings.asset` and each level's `customRenderPipeline` in `ProjectSettings/QualitySettings.asset`. An empty override inherits the global pipeline. If both references are empty, the level uses the built-in pipeline. Match each GUID to the `guid` field in an asset's `.meta` file. Keep unresolved GUIDs in the report.

Report the global pipeline and a table of quality levels, assignment sources, and asset paths. Folder names alone cannot establish the rendering path. For runtime questions, check the active quality level and `GraphicsSettings.currentRenderPipeline` on the target platform if available. Identify any runtime state that remains unverified.
