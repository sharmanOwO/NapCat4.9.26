# NapCat 4.9.26 Docker 部署指南

使用 Docker 镜像启动 NapCat，打开 WebUI 扫码登录 QQ，再按需配置 OneBot 接口，连接 AstrBot 等应用。

镜像包含 Linux QQ 3.2.20-40990、FFmpeg 和 Xvfb，无需单独安装这些组件。导入镜像时无需联网，登录 QQ 和收发消息需要网络。此版本将图片消息的发送超时时间设为至少 600 秒。

## 1. 准备环境

- 安装并启动 Docker，确认支持 `linux/amd64` 容器和 Docker Compose v2。Windows 用户请将 Docker Desktop 切换到 Linux 容器模式。
- 保持下载目录结构完整，保留 `napcat-4.9.26-linux-amd64.tar.gz` 原文件，无需手动解压镜像。
- 在本目录打开终端。下文的命令都在这里运行。

如果同一台机器上已有名为 `napcat-stable` 的 Compose 项目，请先检查项目名和数据卷，避免复用已有的 QQ 登录信息。

## 2. 首次启动

按操作系统选择一条命令。脚本会校验文件、导入镜像，并在后台启动 NapCat。

**Windows · PowerShell**

```powershell
.\start.ps1
```

**Linux 或 macOS · 终端**

```sh
sh start.sh
```

如果无法运行脚本，可先对照 `SHA256SUMS` 核对镜像的 SHA-256，再手动启动。

```sh
docker load -i napcat-4.9.26-linux-amd64.tar.gz
docker compose up -d
```

## 3. 登录 WebUI 和 QQ

首次启动会自动生成随机管理令牌。运行以下命令，在输出中找到 `token` 字段。

```sh
docker compose exec napcat cat /app/napcat/config/webui.json
```

1. 打开 [NapCat 管理页](http://127.0.0.1:6099/webui/)。
2. 复制 `token` 的值，不含两侧引号，粘贴到登录页。
3. 用手机 QQ 扫描页面上的二维码，确认登录。

**请勿分享管理令牌、登录二维码或含有这些信息的日志和截图。**

### 部署在远程服务器上

管理页默认仅允许部署机器本机访问。在自己电脑的终端中运行下面的命令，把 `user` 和 `server` 分别换成 SSH 用户名和服务器地址。

```sh
ssh -N -L 6099:127.0.0.1:6099 user@server
```

保持这个终端窗口打开，在自己电脑的浏览器访问同一个[管理页地址](http://127.0.0.1:6099/webui/)。查看令牌的命令仍在服务器上的部署目录执行。

## 4. 连接机器人应用

默认只开放 WebUI。需要连接 AstrBot 等应用时，在 WebUI 的网络配置中添加对方支持的 OneBot 连接，按应用要求填写地址、端口和鉴权信息。

如果 NapCat 主动连接另一个容器，请使用双方都能访问的地址。两个服务在同一个 Docker 网络中时，可以用对方的服务名和容器端口。`127.0.0.1` 在 NapCat 容器里指向它自身。

## 日常管理

| 操作           | 命令                                      |
| ------------ | --------------------------------------- |
| 查看运行状态       | `docker compose ps`                     |
| 查看最近 100 行日志 | `docker compose logs --tail 100 napcat` |
| 重启 NapCat    | `docker compose restart napcat`         |
| 暂停使用         | `docker compose stop`                   |
| 再次启动         | `docker compose up -d`                  |

QQ 登录数据和 NapCat 配置分别保存在 Compose 的 `qq` 和 `config` 数据卷中。日常启停无需重新导入镜像。**`docker compose down -v` 会删除这两个数据卷**，需要保留登录信息和配置时请勿使用。

## 常见问题

**管理页打不开怎么办？** 先运行 `docker compose ps`。如果容器正在重启，查看上表中的日志。如果主机的 6099 端口被占用，可将 `compose.yaml` 中的映射改为 `127.0.0.1:6100:6099`，执行 `docker compose up -d` 后访问 [6100 端口的管理页](http://127.0.0.1:6100/webui/)。远程部署时也要相应调整 SSH 转发端口。

**校验失败怎么办？** 检查下载是否完整，确认文件与 `SHA256SUMS` 来自同一版本。Linux 和 macOS 的启动脚本还会校验说明文档、配置与脚本。若修改过这些文件，请在干净的下载目录中重新校验。

**修改 `runtime/` 里的文件为什么没有生效？** 默认启动的是打包好的镜像。`runtime/` 供查看程序和启动逻辑使用，未挂载到容器。日常配置请通过 WebUI 修改。
