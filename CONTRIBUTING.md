# 贡献客户端、后端或 Stub

## 1. 先确认兼容性

组件必须兼容 Anyinstaller Protocol v1。协议文档：

<https://github.com/Anyinstaller/aip>

- **前端 / client**：由 stub 启动，使用命名管道与 stub 通讯。
- **后端 / backend**：由 stub 启动，执行 AIP 安装事务。
- **stub**：AIP 包入口。非官方 stub 必须明确说明差异和安全影响。

## 2. 构建 Windows x64 制品

要求 Windows 10/11 x64。Rust 组件使用 MSVC toolchain。

### 前端 ZIP

ZIP 根目录必须是：

```text
client.exe
assets\
  ...运行所需文件...
```

前端不得在运行时下载或执行未声明内容。

### 后端 ZIP

```text
backend.exe
```

后端不得执行 payload 中的程序、脚本或 DLL。

### Stub ZIP

```text
stub.exe
```

发布 stub 必须明确说明签名验证与包格式策略。

## 3. 计算 SHA-256

```powershell
Get-FileHash .\my-component-windows-x64.zip -Algorithm SHA256
```

将小写或大写的 64 位十六进制值写入 `sha256`。

## 4. 创建 GitHub Release

1. 在你的 GitHub 仓库创建 Release 标签，例如 `v1.2.0`。
2. 上传 ZIP 资产，例如 `my-client-windows-x64.zip`。
3. 确认 Release 和资产无需登录即可下载。
4. 记录仓库名、标签和资产文件名。

下载地址必须能被构造成：

```text
https://github.com/<owner>/<repo>/releases/latest/download/<asset>
```

## 5. 添加目录条目

在 `catalog.toml` 的 `[[components]]` 中追加：

```toml
[[components]]
id = "your-client"
name = "Your Client"
kind = "client"
repository = "your-name/your-client"
asset = "my-client-windows-x64.zip"
checksum_asset = "SHA256SUMS.txt"
license = "MIT"
homepage = "https://github.com/your-name/your-client"
source_repository = "your-name/your-client"
executable = "client.exe"
# assets_dir = "assets"  # 可选：仅需要外部运行时资源的客户端
official = false
description = "AIP v1 compatible client."
```

单文件客户端省略 `assets_dir`；需要外部资源目录的客户端保留该字段。后端将 `kind` 改为 `backend`，`executable` 改为 `backend.exe`，并删除 `assets_dir`。

## 6. 提交 PR

请确保：

- `id` 不与现有组件冲突。
- ZIP 资产名在后续 Release 中保持稳定。
- `SHA256SUMS.txt` 包含当前 ZIP 的正确 SHA-256；GitHub Release 必须是最新 Release。
- 许可证真实有效，并允许再分发二进制。
- 描述不包含误导性“官方”声明；只有 Anyinstaller 维护者可以设置 `official = true`。
- 制品不含路径穿越、加密条目、符号链接或设备文件。
- 客户端/后端的安装行为符合 AIP v1 强制安全要求。

维护者会校验 Release 可下载性、ZIP 布局、许可证和 SHA-256。
