# CES_Agent_Demo

CES trade-show demo: voice AI agent with a Claude-style light UI, reactive particle orb, typewriter captions, settings and multi-language UI on Raspberry Pi 1024x600 touch screen.

Embedded firmware scaffolded from `TuyaOpenSDK/tools/app_template/base` into `source/embedded/`. Build with `cd source/embedded && tos.py build`.

## Layout

```
CES_Agent_Demo/
├── .tuyaopen/              # IDE + AI metadata (read by AI agents)
│   ├── project.json        # canonical project descriptor
│   ├── status.json         # lifecycle / build / flash state
│   └── architecture.json   # per-surface architecture
├── source/
│   ├── embedded/           # firmware (`tos.py build` runs here)
│   └── miniapp/            # mini-app / panel (Panel SDK scaffolds here)
├── .vscode/
│   └── settings.json       # CMake source + build directory
├── .agents/skills/         # AI agent skill catalogue
├── .gitignore
├── AGENTS.md               # AI agent instructions
├── CLAUDE.md               # references AGENTS.md
├── tuyaopen.project.ini    # legacy human-readable mirror
└── README.md
```

## Surfaces

- **Embedded firmware** — `source/embedded/`. Build & flash via `tos.py` once the TuyaOpen SDK is installed.
- **Mini app (panel)** — `source/miniapp/`. Scaffold the panel project there with the Tuya Panel App SDK; see `source/miniapp/README.md`.

## 涂鸦平台产品快照

TuyaOpen IDE 会将当前项目绑定的涂鸦平台产品数据缓存到：

```
.tuyaopen/platform/product-<pid>.json
```

此文件由 IDE「项目详情」页面自动写入和刷新，**请勿手动编辑**。

**当前绑定的产品**：查看 `tuyaopen.project.ini` → `[product]` → `pid`。

**功能点（DP）**：以快照中 `dpSchema.dps[]` 里未显式标记 `selected === false` 的条目为准；
显式未选中的条目属于平台备选项，不在当前产品上激活。

若快照文件缺失或 `fetchError` 字段非空，请在 IDE 项目详情页面触发一次刷新，
不要凭空编造产品或功能点数据。

### 给 AI 助手的说明

如需了解快照格式、字段解析规则及 DP 变更方式，请参阅项目根目录 `AGENTS.md`（英文）。
若已安装「Tuya IoT Platform」技能，可在
`.agents/skills/tuyaopen-cloud/ops/product.md` 与 `ops/manage-dp.md`
查阅详细字段说明（可选，不安装不影响日常开发）。
