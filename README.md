# Anyinstaller Client & Backend Marketplace

Anyinstaller 打包器使用的客户端、后端与 stub 市场目录。目录本身通过 **jsDelivr** 分发，组件制品通过 **GitHub Releases** 分发。

- 市场索引：`https://cdn.jsdelivr.net/gh/Anyinstaller/client-backend-marketplace@main/catalog.toml`
- packager 更新清单：`https://cdn.jsdelivr.net/gh/Anyinstaller/client-backend-marketplace@main/packager.toml`
- 发布源：GitHub Release
- 索引格式：TOML
- 完整性：`catalog.toml` 固定每个组件的 `release_tag` 和 `sha256`；`packager.toml` 固定 packager 的 tag、asset 和 sha256
- 许可证：每个组件必须声明 SPDX 许可证表达式

## 官方组件

当前目录包含：

| 组件 | 类型 | 许可证 | 上游仓库 |
| --- | --- | --- | --- |
| Void Client | client | MPL-2.0 | [Anyinstaller/voidclient](https://github.com/Anyinstaller/voidclient) |
| Void Backend | backend | MPL-2.0 | [Anyinstaller/voidbackend](https://github.com/Anyinstaller/voidbackend) |
| Void Stub | stub | MIT | [Anyinstaller/stub](https://github.com/Anyinstaller/stub) |

官方组件分别发布在各自仓库：

- Void Client：<https://github.com/Anyinstaller/voidclient/releases>
- Void Backend：<https://github.com/Anyinstaller/voidbackend/releases>
- Void Stub：<https://github.com/Anyinstaller/stub/releases>

市场通过 jsDelivr 读取固定 `release_tag` 与 SHA-256，不再依赖 GitHub API 查询 latest Release。

## 目录字段

`catalog.toml` 使用 `schema = 1`。每个组件至少包含：

| 字段 | 说明 |
| --- | --- |
| `id` | 全局唯一、稳定的组件标识 |
| `name` | 展示名称 |
| `kind` | `client`、`backend` 或 `stub` |
| `repository` | 组件自己的 GitHub 仓库，格式 `owner/repo` |
| `asset` | Release 中的 ZIP 文件名 |
| `checksum_asset` | Release 中的 SHA-256 清单文件名（兼容字段） |
| `release_tag` | 固定的 Release tag，例如 `v0.3.0` |
| `sha256` | 固定 ZIP 的 SHA-256，用于下载校验 |
| `license` | 开源许可证，例如 `MIT`、`Apache-2.0`、`MPL-2.0` |
| `homepage` | 组件主页 |
| `source_repository` | 源码仓库，格式 `owner/repo` |
| `executable` | ZIP 内可执行文件相对路径 |
| `assets_dir` | client 可选资源目录；其他类型可省略 |
| `official` | 是否官方组件 |
| `description` | 简短中文说明 |

目录固定组件 Release 标签和 SHA-256。下载 URL 使用固定 tag：

```text
https://github.com/{repository}/releases/download/{release_tag}/{asset}
```

发布新 Release 后必须同步更新目录中的 `release_tag` 和 `sha256`。

中国大陆出口 IP 可启用 GitHub 加速前缀，例如：

```text
https://gh.meali.top/https://github.com/.../releases/download/...
```

加速失败时客户端会回退到 GitHub 直连；无论是否加速，客户端都会用 jsDelivr 目录中的固定 SHA-256 校验 ZIP。

## 官方组件打包

```powershell
.\scripts\package-official.ps1 -Version 0.1.0
```

脚本会构建：

- `voidbackend`：`target/release/backend.exe`
- `voidclient`：Rust + Rune 单文件客户端，归档为 `client.exe`
- `stub`：`target/release/stub.exe`

输出位于 `dist/`，并生成 `SHA256SUMS.txt`。把 ZIP 和校验文件上传到对应组件仓库的 Release，然后更新 `catalog.toml` / `packager.toml` 中的 tag 与 SHA-256。

## 贡献

新增前端、后端或 stub 前，请阅读 [CONTRIBUTING.md](CONTRIBUTING.md)。

- 前端（client）必须提供 AIP v1 兼容的 `client.exe`。Rune 等单文件客户端可省略 `assets_dir`；只有需要外部运行时资源的客户端才在 ZIP 根目录提供 `assets/` 并声明该字段。
- 后端（backend）必须提供 AIP v1 兼容的 `backend.exe`。
- 制品必须是普通 ZIP，不允许路径穿越、加密条目或符号链接。
- 组件必须声明实际使用的开源许可证，并保证有权分发二进制。
- 提交修改 `catalog.toml` / `packager.toml`，制品与 `SHA256SUMS.txt` 放在组件自己的 GitHub Release 中。

## 安全

- 市场索引不执行任何代码。
- 客户端只从 GitHub Release 下载 ZIP。
- 下载后必须校验 SHA-256，再安全解压。
- ZIP 中只允许普通文件和目录。
- 市场下载不会删除用户本机已有组件；输入页面始终可以用本机路径覆盖市场选择。
