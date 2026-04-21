# Rocky Linux 9 安装 U 盘制作手册（macOS，纯命令行）

> 注意：本流程会**清空 U 盘整盘数据**（不可恢复），请先备份。

## 官网与下载地址

- 官网：[Rocky Linux](https://rockylinux.org/)
- 下载页（入口页）：[Download - Rocky Linux](https://rockylinux.org/download)
- Rocky Linux 9 ISO 目录（官方镜像站目录）：
  - x86_64：<https://dl.rockylinux.org/pub/rocky/9/isos/x86_64/>
  - aarch64：<https://dl.rockylinux.org/pub/rocky/9/isos/aarch64/>
  - 其他架构入口：<https://dl.rockylinux.org/pub/rocky/9/isos/>
- 校验文件（SHA256 列表）：<https://dl.rockylinux.org/pub/rocky/9/isos/x86_64/CHECKSUM>

## 前提

- U 盘容量 ≥ 8GB（推荐 16GB+）
- 需要管理员权限（`sudo`）
- Rocky Linux 9 的 ISO 已下载到本机

---

## 1) 下载 ISO 并校验（强烈建议）

1. 进入你存放 ISO 的目录（示例：Downloads）：

```bash
cd ~/Downloads
```

2. 下载 ISO（示例：x86_64 Minimal / DVD / Boot 三选一）：

```bash
# 示例：下载 minimal（推荐使用 `Rocky-9-latest-...` 这种“最新小版本”文件名）
curl -LO https://dl.rockylinux.org/pub/rocky/9/isos/x86_64/Rocky-9-latest-x86_64-minimal.iso
```

3. 校验 SHA256：

到 Rocky 官方下载页找到对应 ISO 的 `sha256sum` 值，然后执行：

```bash
shasum -a 256 Rocky-9*.iso
```

对比输出是否一致。

也可以用官方 `CHECKSUM` 文件来校验（推荐）：

```bash
curl -LO https://dl.rockylinux.org/pub/rocky/9/isos/x86_64/CHECKSUM
shasum -a 256 -c CHECKSUM --ignore-missing
```

---

## 2) 找到 U 盘对应的磁盘号（最关键）

插入 U 盘后执行：

```bash
diskutil list
```

你会看到类似：

- 内置磁盘：`/dev/disk0`
- 外置 U 盘：通常是 `/dev/disk2` 或 `/dev/disk3`（显示 `external, physical`）

**记下 U 盘的整盘号**：例如 `/dev/disk2`  
（不要写成分区号 `disk2s1`，我们要的是整盘 `disk2`。）

---

## 3) 卸载 U 盘（不是 eject）

把上一步的磁盘号替换进去：

```bash
diskutil unmountDisk /dev/disk2
```

---

## 4) 用 `dd` 把 ISO 写入 U 盘

仍在 ISO 所在目录下执行（把 `disk2` 和 ISO 文件名换成你的）：

```bash
sudo dd if=Rocky-9*.iso of=/dev/rdisk2 bs=1m status=progress
```

说明：

- `of=/dev/rdisk2` 使用 `rdisk` 通常更快（原始设备）
- `status=progress` 显示进度
- 过程可能持续几分钟到十几分钟（取决于 U 盘速度）

写入完成后会回到命令提示符。

---

## 5) 刷新缓存并安全弹出

```bash
sync
diskutil eject /dev/disk2
```

到这里 U 盘就制作完成了。

---

## 6) 启动安装（简述）

- 把 U 盘插到目标机器
- 在 BIOS/UEFI 启动菜单中选择 U 盘启动

---

## 常见问题排查

### `diskutil unmountDisk` 失败

- 先关闭 Finder 中正在打开的 U 盘窗口再重试
- 或执行：

```bash
diskutil unmountDisk force /dev/disk2
```

### 写完后 macOS 弹出“无法读取此磁盘”

正常现象（因为 U 盘被写成 Linux 启动盘格式），点“忽略”即可。

---

## 执行前的安全确认（推荐）

为了避免写错盘，建议你在执行前确认这两条输出：

```bash
diskutil list
ls -lh ~/Downloads/Rocky-9*.iso
```
