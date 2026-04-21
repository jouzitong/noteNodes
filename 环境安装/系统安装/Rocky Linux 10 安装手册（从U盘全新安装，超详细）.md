# Rocky Linux 10 安装手册（从 U 盘全新安装，超详细）

> 适用场景：把 Rocky Linux 10 安装到一台“裸机/新硬盘/准备重装”的机器上（偏服务器用途：Docker、K8s 学习、Java/Node/MySQL 等）。
>
> 说明：
> - Rocky Linux 10 的安装器叫 **Anaconda**，整体流程与 Rocky 9 类似。
> - 本手册默认你已经做出了可启动 U 盘（ISO 写盘完成），并能从 U 盘启动进入安装界面。
> - 文中凡是涉及“清空磁盘/覆盖写入”的操作，都要再次确认目标设备，避免写错盘。

---

## 目录

- 1. 安装前准备（强烈建议）
- 2. 从 U 盘启动（BIOS/UEFI）
- 3. 进入安装器（Anaconda）后的配置总览
- 4. 本地化设置（语言/键盘/时区/NTP）
- 5. 网络与主机名（DHCP/静态 IP）
- 6. 软件选择（Minimal/Server/是否 GUI）
- 7. 磁盘与分区（重点：为 Docker/K8s 做布局）
- 8. 用户与密码（root + 普通管理员）
- 9. 开始安装与重启
- 10. 首次开机后的必做初始化（安全/更新/SSH）
- 11. 给 Docker/K8s 的系统准备（学习/生产通用）
- 12. 常见问题排查（启动、磁盘、网络、安装源）

---

## 1. 安装前准备（强烈建议）

### 1.1 你需要准备/确认的东西

- 目标机器：键盘 + 显示器（或 IPMI/iDRAC/iLO/KVM 远控）
- 网络：**网线**优先（Wi‑Fi 在服务器上经常不可用/驱动缺失）
- 目标磁盘：明确要装到哪块盘（尤其是多盘机器）
- 规划信息（提前写下来，装机过程中会用到）：
  - 主机名：例如 `rk10-node1`
  - 时区：`Asia/Shanghai`
  - 网络：DHCP 还是静态 IP（静态的话准备：IP/网关/DNS）
  - root 密码
  - 普通用户（建议必须有）+ 密码

### 1.2 Secure Boot / UEFI / Legacy 的建议

- **推荐使用 UEFI 安装**（更现代、更通用）。
- **Secure Boot（安全启动）**
  - 学习/折腾环境：建议先关掉（省去某些驱动/内核模块相关麻烦）。
  - 如果你明确要开启 Secure Boot：也可以，但遇到第三方驱动/自编译内核模块时要更谨慎。

### 1.3 重要提醒（避免后悔）

- 安装到某块硬盘时，如果你选择“重新分区/格式化”，那块盘上数据会消失。
- 如果你未来要学/跑 K8s：**swap 必须关闭**（最好安装时就不创建 swap，或创建后开机立即关闭）。

---

## 2. 从 U 盘启动（BIOS/UEFI）

### 2.1 进入启动菜单

开机时按启动菜单键（常见：`F12` / `F11` / `ESC` / `DEL`，因主板不同而不同），选择 U 盘。

你通常会看到两个类似选项（同一只 U 盘出现两条）：

- `UEFI: <USB名称>`（推荐选它）
- `<USB名称>`（Legacy/CSM）

### 2.2 启动项（GRUB 菜单）怎么选

常见条目：

- `Install Rocky Linux ...`
- `Test this media & install Rocky Linux ...`
- `Troubleshooting -> ...`

建议第一次装机选择：**Test this media & install**  
它会先校验介质，避免 U 盘/ISO 有问题装到一半才发现。

---

## 3. 进入安装器（Anaconda）后的配置总览

进入安装器后大致流程：

1) 选择语言（中文/英文均可）  
2) 进入 `INSTALLATION SUMMARY`（安装摘要页）  
3) 逐项配置：时间、网络、软件、磁盘分区、用户密码等  
4) `Begin Installation` 开始安装  
5) 安装完成后重启

安装摘要页通常分为几块（名称略有差异）：

- **Localization**：Keyboard / Language Support / Time & Date
- **Software**：Installation Source / Software Selection
- **System**：Installation Destination / Network & Hostname / KDUMP / Security Policy（可能存在）

---

## 4. 本地化设置（语言/键盘/时区/NTP）

### 4.1 语言（Language）

- 选你习惯的即可：`中文（简体）` 或 `English`
- 服务器常用英文，方便查资料（但中文也没问题）

### 4.2 键盘（Keyboard）

- 一般选 `English (US)`
- 如果你键盘布局特殊（例如 Mac 键盘接 PC），可以额外添加布局

### 4.3 时间（Time & Date）

建议：

- Region：`Asia`
- City：`Shanghai`
- `Network Time`（NTP）保持 **ON**

如果当下网络未通：

- 先手动设置也行，装完再 `timedatectl set-ntp true`

---

## 5. 网络与主机名（DHCP/静态 IP）

进入 `Network & Hostname`：

### 5.1 启用网卡

- 左侧选择网卡（例如 `eno1` / `ens18` / `enp3s0` 等）
- 右上角开关从 `OFF` 切到 `ON`

### 5.2 DHCP（推荐新手） vs 静态 IP（推荐多节点/长期使用）

**DHCP：**

- 一般只要打开网卡开关即可自动获取地址

**静态 IP：**

1. 点击 `Configure...`
2. `IPv4 Settings`
3. `Method` 选择 `Manual`
4. 添加：
   - Address：`192.168.1.50`（示例）
   - Netmask：`255.255.255.0`
   - Gateway：`192.168.1.1`
   - DNS：`223.5.5.5, 114.114.114.114`（示例）
5. 保存

### 5.3 设置主机名（Hostname）

在 Hostname 输入框填写，例如：

- `rk10-docker-k8s-01`

然后点 `Apply`。

---

## 6. 软件选择（Minimal/Server/是否 GUI）

进入 `Software Selection`：

### 6.1 服务器推荐选项（适合 Docker/K8s）

- Base Environment：建议选 `Minimal Install` 或 `Server`
- Additional software：按需勾选
  - `Standard`（常用工具集合，推荐）
  - `Development Tools`（你需要编译/开发环境时再选；学习阶段也可选）

### 6.2 是否安装图形界面（GNOME）

不推荐服务器装 GUI：

- 占用资源更多（尤其内存）
- 攻击面更大
- 远程管理用 SSH 就够了

如果你就是装到桌面机当工作站用，可以再考虑 Workstation/GNOME。

---

## 7. 磁盘与分区（重点：为 Docker/K8s 做布局）

进入 `Installation Destination`（安装目标磁盘）。

### 7.1 第一步：选对盘（非常关键）

你会看到一块或多块硬盘（NVMe/SATA/SSD/HDD）。

- **只勾选你要安装系统的那块盘**
- 多盘机器：谨慎到你可以把序列号/容量对上

### 7.2 分区方式：自动（新手推荐） vs 自定义（更稳的服务器布局）

#### 方案 A：自动分区（快速、省心）

- 选择 `Automatic`
- 优点：少踩坑、安装快
- 缺点：不便于按 Docker/K8s 习惯隔离目录（比如 `/var`）

适合：学习环境/临时机器/不想纠结分区的人。

#### 方案 B：自定义分区（推荐长期跑容器/数据库）

选择 `Custom` 并 `Done` 进入手动分区。

**推荐布局（UEFI，单盘，LVM）：**

1) **EFI 分区**（UEFI 必需）
- 挂载点：`/boot/efi`
- 大小：`600MiB`（500MiB 也可，建议 600MiB）
- 类型：`EFI System Partition`

2) **/boot**
- 挂载点：`/boot`
- 大小：`1GiB`
- 文件系统：`ext4`

3) **根分区 /**
- 挂载点：`/`
- 大小：`50–100GiB`（建议 80GiB 左右，按磁盘大小调）
- 文件系统：`xfs`（Rocky 默认，推荐）

4) **/var（强烈建议单独分出来）**
- 挂载点：`/var`
- 大小：`100–300GiB`（看你的盘多大；学习环境至少 50–100GiB）
- 文件系统：`xfs`

为什么强烈建议 `/var` 单独分区：
- Docker/容器镜像、容器层、日志常在 `/var`（如 `/var/lib/docker`、`/var/lib/containerd`、`/var/log`）
- K8s 也会用 `/var/lib/kubelet`、`/var/log/pods` 等
- 单独分区能避免容器/日志把根分区写满导致系统不可用

5) **/home（可选）**
- 如果你会在本机放大量代码/数据，可以单独分
- 否则也可以都放在 `/` 或 LVM 里

6) **swap（K8s 建议不建）**
- K8s 要求 swap 关闭
- 最省事：**安装时不要创建 swap**
- 如果你强烈想要 swap：可以建一个小 swap（例如 1–2GiB），但之后仍要 `swapoff -a` 并改 `/etc/fstab`

> 小贴士：如果你不确定怎么分配空间，可以先用自动分区把系统装上；学习一段时间后再考虑重装按“/var 独立”来做。

### 7.3 文件系统建议

- `/boot`：`ext4`
- 其他（`/`、`/var`、`/home`）：`xfs` 推荐

---

## 8. 用户与密码（root + 普通管理员）

### 8.1 Root Password（root 密码）

设置一个强密码。

如果提示弱密码，通常需要重复确认一次才能继续。

### 8.2 User Creation（创建普通用户，强烈推荐）

创建一个普通用户（例如 `zhou` / `dev`），并勾选：

- `Make this user administrator`（让该用户可 sudo）

长期使用请避免“只用 root”，习惯用普通用户 + sudo。

---

## 9. 开始安装与重启

回到摘要页检查是否还有警告项（常见未配置项：磁盘/网络/用户）。

点击 `Begin Installation` 开始安装。

安装完成后：

- 点击 `Reboot System` 重启
- **拔掉 U 盘**（或改启动顺序），避免再次进入安装器

---

## 10. 首次开机后的必做初始化（安全/更新/SSH）

### 10.1 登录后先确认版本

```bash
cat /etc/rocky-release
uname -r
```

### 10.2 更新系统（推荐）

```bash
sudo dnf -y update
sudo reboot
```

### 10.3 设置时区 + NTP（如果安装时没弄）

```bash
sudo timedatectl set-timezone Asia/Shanghai
sudo timedatectl set-ntp true
timedatectl
```

### 10.4 启用 SSH（通常默认已装，但建议确认）

```bash
sudo systemctl enable --now sshd
systemctl status sshd --no-pager
```

### 10.5 防火墙（建议保留开启，按需放行端口）

```bash
sudo systemctl enable --now firewalld
sudo firewall-cmd --list-all
```

### 10.6 SELinux（建议保持 Enforcing）

```bash
getenforce
```

学习 K8s/Docker 不要求必须关闭 SELinux；多数情况下保持默认更安全。

---

## 11. 给 Docker/K8s 的系统准备（学习/生产通用）

> 这一章不是“Rocky 安装必需”，但你目标是 Docker/K8s/Java/Node/MySQL，所以强烈建议装完就按此准备，能少踩很多坑。

### 11.1 关闭 swap（K8s 必做）

先看有没有 swap：

```bash
swapon --show
free -h
```

如果有 swap：

```bash
sudo swapoff -a
sudo cp -a /etc/fstab /etc/fstab.bak
sudo sed -i '/\\sswap\\s/d' /etc/fstab
```

### 11.2 内核模块与 sysctl（容器网络常用）

```bash
cat <<'EOF' | sudo tee /etc/modules-load.d/k8s.conf
br_netfilter
EOF

cat <<'EOF' | sudo tee /etc/sysctl.d/k8s.conf
net.bridge.bridge-nf-call-iptables=1
net.bridge.bridge-nf-call-ip6tables=1
net.ipv4.ip_forward=1
EOF

sudo modprobe br_netfilter
sudo sysctl --system
```

### 11.3 时间同步（集群强依赖）

```bash
timedatectl status
```

确保 NTP 是启用状态，否则集群证书/节点时间漂移会出各种诡异问题。

### 11.4 容器运行时与安装策略（建议）

学习阶段你有两条最稳路线：

- **路线 A（更贴近标准）**：containerd + kubeadm
- **路线 B（更省心）**：k3s（自带很多东西，单机/小集群上手快）

你先把 Rocky 装稳、网络打通、SSH 能连，再选路线会轻松很多。

---

## 12. 常见问题排查（启动、磁盘、网络、安装源）

### 12.1 从 U 盘进不去安装界面

检查点：

- 是否选了 `UEFI: <USB>` 启动项
- BIOS 里是否禁用了 USB Boot
- Secure Boot 是否导致某些启动失败（尝试关闭）

### 12.2 安装器里看不到硬盘

常见原因：

- BIOS 里磁盘模式：`RAID` / `Intel RST`（某些机器需要改为 `AHCI`）
- 某些 RAID 卡/特殊控制器需要额外驱动

### 12.3 安装器里网络不通

常见原因：

- 网卡未开 `ON`
- 静态 IP 信息填错（网关/DNS）
- 交换机/路由 DHCP 未分配到地址

安装器里一般能看到当前 IP；装完后也可用：

```bash
ip a
ip r
ping -c 3 223.5.5.5
ping -c 3 rockylinux.org
```

### 12.4 安装源/软件包选择不可用

通常意味着：

- U 盘镜像没识别成功
- 或 ISO 写盘不完整

解决：
- 换一个 U 盘/接口
- 重新制作启动盘（建议先校验 ISO 的 SHA256）

---

## 你现在是 Rocky 10：我建议你下一步做什么

你当前目标是 Docker、K8s、Java17+、Node22+、MySQL8。建议按顺序推进：

1) 装完系统后先做第 10 章（更新、SSH、时间、防火墙）  
2) 然后做第 11 章（swap、sysctl）  
3) 再选择 K8s 路线：`k3s`（上手快）或 `kubeadm+containerd`（更标准）  
4) Node22+/MySQL8 学习阶段优先走容器镜像（减少宿主机依赖与兼容问题）

