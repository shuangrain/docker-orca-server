# docker-orca-server

自動追蹤 [stablyai/orca](https://github.com/stablyai/orca/releases) 最新 **Stable** Release（`vX.Y.Z`），並建置 multi-arch（`linux/amd64`、`linux/arm64`）Docker image 發布至 GitHub Container Registry（GHCR）。

## 可用映像檔 Tag

- `ghcr.io/shuangrain/orca-server:latest`
- `ghcr.io/shuangrain/orca-server:stable`
- `ghcr.io/shuangrain/orca-server:vX.Y.Z`（對應上游版號，例如 `v1.4.323`，保留 30 天）

## 使用方式

### Docker CLI

```bash
docker run -d \
  --name orca-server \
  --restart unless-stopped \
  -v orca-data:/root/.orca \
  -v /path/to/your/repos:/workspace \
  ghcr.io/shuangrain/orca-server:stable
```

### Docker Compose

```yaml
services:
  orca-server:
    image: ghcr.io/shuangrain/orca-server:stable
    container_name: orca-server
    restart: unless-stopped
    volumes:
      - orca-data:/root/.orca
      - ./workspace:/workspace

volumes:
  orca-data:
```

## 自動化機制

- **排程檢查**：GitHub Actions 每 12 小時檢查一次 `stablyai/orca` 是否有新的 Stable Release（排除 `prerelease`、`draft`、`android-*` 等非伺服器版本）。
- **版本紀錄**：每次成功建置後會同步建立對應的 Git Tag（如 `v1.4.323`）作為已同步紀錄，並推送 `latest`、`stable` 與版號三個映像檔 tag。
- **空間清理**：每次建置完成後自動清理超過 30 天的舊版號 tag（`v*`）與 untagged 映像檔（永久保留 `latest` 與 `stable`）。
