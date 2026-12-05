# fcr-content

Fake cat repair 的云端内容仓库：App「更多内容」读 `index.json`，
模块用 `fcr profile` 拉 `profiles/<id>/manifest.json`（Ed25519 签名）+ `pack.json`。

## 目录

```
index.json                      App 内容清单（名称/说明/是否需 pro/manifest 链接）
profiles/<id>/pack.json         配置包：config 键 + 可选 threads
profiles/<id>/manifest.json     构建产物：url + sha256 + size
profiles/<id>/manifest.json.sig 构建产物：Ed25519 签名（base64）
tools/build.py                  打包 + 签名 + 回填 index.json
```

## 发一个新内容

1. 建 `profiles/<id>/pack.json`：

```json
{"id":"xxx","note":"说明","pro":true,"config":{"RATE_CAP":"120"},"threads":"0-3\n4-7"}
```

2. 在 `index.json` 的 `items` 里加一项（`id`/`name`/`desc`/`pro`）。
3. 用私钥构建并签名：

```sh
RAW_BASE=https://raw.githubusercontent.com/<你>/fcr-content/main \
PROFILE_KEY=/path/to/profile.key \
python3 tools/build.py
```

4. push 到 GitHub，手机端「更多内容」下拉刷新即可看到。

## 安全

- 私钥**不要**进这个仓库；模块只内置公钥。
- 内容包 sha256 由签名 manifest 绑定，下载内容被改会验签失败。
- `pro: true` 的包要求设备已激活专业版。

## 托管

`RAW_BASE` 用 GitHub raw 即可，例如：

```
https://raw.githubusercontent.com/<你>/fcr-content/main
```
