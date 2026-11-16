# dsh-profile-sync

把一台机器上的 **DSH 插件 + 配置 + skills** 打包成可复现的仓库，用于**多台电脑统一管理**。

> 私有仓库。**不含**任何 token / API key / 会话数据 / node_modules。
> 导出基线：DSH `0.2.2-rc.3`，profile `desktop`，2026-11-16。

## 目录结构

```
profile/
  package.json          profile 依赖与 dsh.profile.bundles 清单
  pnpm-lock.yaml        锁文件（保证版本可复现）
  pnpm-workspace.yaml   pnpm 配置（nodeLinker: hoisted 等）
  cordis.patch.yml      配置覆盖层：默认模型、主题、provider、侧栏布局…
skills/                 8 个用户技能（真实文件，已解引用符号链接）
plugins/                本地 link 插件源码（@local/hide-native-stats）
tarballs/               本地 tarball 依赖（dsh-soul-2.1.0.tgz）
manifest.json           机器可读清单：bundle/版本/来源、skills 上游与 commit、排除项
inventory.md            人类可读清单（含来源与说明）
scripts/
  setup.ps1             在新机器应用本仓库
  export.ps1            从本机反向导出（增量同步）
  check.ps1             只读对比，报告差异
```

仓库里的路径都用 `__HOME__` 占位符，`setup.ps1` 会替换成目标机的 `%USERPROFILE%`，
因此不同用户名 / 不同机器路径都能复现。

## 新机器：一次性配置

```powershell
git clone https://github.com/SnowyyWind1998/dsh-profile-sync.git
cd dsh-profile-sync
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\setup.ps1
```

> 本机 PowerShell 执行策略是 `Restricted`，脚本未签名，所以必须带 `-ExecutionPolicy Bypass`
> （只对这一次调用生效，不修改系统设置）。PowerShell 7 可用 `pwsh -File` 代替。

脚本做的事：

1. 备份目标机将被覆盖的 `package.json` / `cordis.patch.yml`（`*.bak-<时间戳>`）
2. 把 `plugins/` 复制到 `~/.dsh/local-plugins/`，`tarballs/` 复制到 `~/.dsh/tarballs/`
3. 渲染 `__HOME__` 后写入 `~/.dsh/profiles/desktop/`
4. 在 profile 目录执行 `pnpm install`（需先 `npm i -g pnpm`）
5. 部署 `skills/*` 到 `~/.dsh/skills/`（已存在的会改名为 `.old-<时间戳>`）

**然后重启 DSH。** 常用参数：`-SkipInstall`（只放配置不装依赖）、`-Force`（skills 直接覆盖不备份）。

## 本机改了插件 / skills 后怎么同步回去

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\export.ps1   # 覆盖仓库中的 profile/ skills/ 并刷新 manifest
git add -A; git commit -m "sync: 新增 xxx 插件"; git push
```

想先看看差多少：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\check.ps1
```

## 已同步的插件（14 个启用）

| 插件 | 版本 | 来源 |
|---|---|---|
| `@deepseek-ai/dsh-base` | 0.2.2-rc.3 | 内置 |
| `@deepseek-ai/dsh-web-app` | 0.2.2-rc.3 | 内置 |
| `dsh-background-by-model` | 0.12.4 | npm |
| `dsh-context` | 0.84.1 | npm |
| `dshmarket` | 1.73.19 | npm |
| `dsh-better-sidebar` | 0.32.1 | npm |
| `@local/hide-native-stats` | 1.0.0 | 本地 link（源码在 `plugins/`） |
| `dsh-ego-browser` | 0.9.14 | npm |
| `dsh-windows-mcp` | 0.2.10 | npm |
| `@linxin666/dsh-client-ui-skill-explorer` | 0.4.18 | npm |
| `dsh-soul` | 2.1.0 | 本地 tarball（`tarballs/`） |
| `@nanmicoder/dsh-agent-teams` | 0.1.30 | npm |
| `dsh-cost-meter` | 1.9.65 | npm |
| `@perrylink/dsh-github` | 0.7.34 | npm |

停用未卸载：`billion-context@0.1.215`、`@deepseek-ai/dsh-experimental-plugin-market-bundle@0.2.1-alpha.4`。

## 已同步的 skills（8 个）

`defuddle` `find-skills` `json-canvas` `knap` `obsidian-bases` `obsidian-cli` `obsidian-headless` `obsidian-markdown`

上游与 commit 见 `manifest.json`；`manage-skills` 只部署在 WorkBuddy，未纳入。
随 DSH 版本自带的内置技能（`dsh-doc`、`office*`、`diagnose-windows-sandbox-acl`）不需要同步。

## 重要说明

- `cordis.patch.yml` 是**整层覆盖**，不是合并。目标机若有自定义配置，先拿 `*.bak-*` 对比再手工合。
- 本仓库只描述“插件与配置”，**不搬运凭据**。每台机器需要各自配置：
  - DeepSeek 账号登录（`ui-settings-account` 走应用内登录）
  - `KIMI_CODING_API_KEY` 等环境变量（见 `cordis.patch.yml` 的 `apiKeyEnv` 引用）
  - GitHub：装 `gh` 后 `gh auth login --web`，或把 token 放进 `~/.dsh/.credentials.yaml` 的 `refs:`
- `dsh-windows-mcp` 的 bridge 配置含本机绝对路径（`__HOME__` 占位），且需要目标机先安装 Windows-MCP toolchain；未装时该行会启动失败，可自行禁用。
- DSH 版本跨大版本时（如 0.3.x），`@deepseek-ai/*` 内置包版本必须与目标机安装包一致，否则 `pnpm install` 可能装出多余副本——升级 DSH 后请重建本仓库基线。
