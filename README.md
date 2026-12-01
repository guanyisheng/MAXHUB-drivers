# MAXHUB（领效）电脑完整驱动备份

从设备管理器导出的 **完整驱动包**。其他平台打包/压缩后经常残缺，这里是原样完整备份，可直接给 Windows 匹配安装。

## 机器参数

| 项目 | 参数 |
| --- | --- |
| 品牌 / 机型 | MAXHUB（领效） |
| CPU | 第 13 代 Intel Core i5‑13400 2.50 GHz |
| 内存 | 32.0 GB（约 31.7 GB 可用） |
| 显卡 | NVIDIA GeForce RTX 3060（另含 Intel 核显相关组件） |
| 操作系统 | Windows 10 专业教育版 22H2 |
| 安装日期 | 2025‑08‑29 |
| 系统类型 | 64 位操作系统，基于 x64 的处理器 |

驱动根目录：`drivers/`（约 3.2 GB，共 89 个驱动文件夹）

## 安装方法

### 方式一：设备管理器（单个设备）

1. 打开 **设备管理器**，右键目标设备 → **更新驱动程序**
2. 选 **浏览我的计算机以查找驱动程序**
3. 点 **浏览**，选中本仓库的 `drivers` 文件夹，勾选 **包括子文件夹** → 下一步  
4. Windows 会自动在该目录里找匹配驱动并安装

### 方式二：批量导入（管理员命令行）

点设备管理器一次只能装一个设备。要一次性把备份驱动导入驱动库，用管理员 CMD / PowerShell：

```bat
:: 导入 drivers 目录下全部 INF（递归）
pnputil /add-driver "D:\path\to\MAXHUB-drivers\drivers\*.inf" /subdirs /install
```

或：

```bat
dism /online /add-driver /driver:"D:\path\to\MAXHUB-drivers\drivers" /recurse
```

> 注意：`pnputil` / `dism` 是把驱动加入系统驱动存储并尽量安装；**不是**「点一下就保证每个黄叹号设备都装好」。装完后仍建议在设备管理器里检查未知设备。

## 驱动对照表（按文件夹名）

文件夹命名格式：`<inf名>.inf_amd64_<哈希>`，对照时看前缀即可。

### 核心硬件（建议优先）

| 文件夹前缀 | 说明 |
| --- | --- |
| `nv_dispig` | **NVIDIA 显示驱动**（RTX 3060 主包，体积最大） |
| `nvhda` | NVIDIA HDMI / 数字音频 |
| `nvpcf` / `nvppc` | NVIDIA 平台 / 电源相关 |
| `iigd_ext` | Intel 核显扩展 |
| `cui_dch` | Intel 核显控制面板 / CUI 组件 |
| `igcc_dch` | Intel Graphics Command Center 相关 |
| `netwtw04` / `netwtw08` / `netwtw6e` | **Intel Wi‑Fi** 驱动 |
| `ibtusb` | **Intel 蓝牙** USB |
| `rt25cx21x64` / `rt25dcx21x64` / `rt26cx21x64` / `rt68cx21x64` / `rt68dcx21x64` / `rtots640x64` | **Realtek 有线网卡** 系列 |
| `hdxsstwhite` / `hdx_whiteext_rtk` | Realtek HD 音频（主板/白牌扩展） |
| `realtekapo` / `realtekasio` / `realtekhsa` / `realtekservice` | Realtek 音频效果 / ASIO / 服务 |
| `alderlakesystem` / `alderlakedmasecextension` | Intel Alder Lake 芯片组 / DMA 安全扩展 |
| `raptorlakepch-ssystem` / `raptorlakepch-ssystemlpss` | Intel Raptor Lake PCH 系统 / LPSS（i5‑13400 对应） |
| `ialpss2_gpio2_adl` / `ialpss2_i2c_adl` / `ialpss2_spi_adl` / `ialpss2_uart2_adl` | Intel LPSS：GPIO / I2C / SPI / UART |
| `heci` / `mewmiprov` / `dal` / `iclsclient` | Intel ME / HECI / DAL / iCLS |
| `gna` | Intel GNA（神经网络加速） |
| `intelmvaextension` | Intel Media / 视频加速扩展 |

### Intel Smart Sound / 板载音频总线

| 文件夹前缀 | 说明 |
| --- | --- |
| `intcaudiobus` | Intel 音频总线 |
| `intcbtau` / `intcbtle` | Intel 蓝牙音频相关 |
| `intcdaud` | Intel 数字音频 |
| `intcdmic` | Intel 数字麦克风 |
| `intcoed` | Intel OED 音频固件/拓扑 |
| `intcsdw` / `intcsdwbus` | Intel SoundWire |
| `intcsst` | Intel SST 智能声卡 |
| `intcusb` | Intel USB 音频 |
| `mshdadac` | Microsoft HD 音频 DAC |
| `detectionverificationdrv` | Intel 语音唤醒 / 检测验证驱动 |

### 芯片组 / 杂项硬件

| 文件夹前缀 | 说明 |
| --- | --- |
| `amdfendr` / `amdkmpfd` / `amdxe` | AMD 平台防护相关（系统中残留/共存组件，本机为 Intel CPU） |
| `atihdwt6` | AMD/ATI HD 音频（残留或共存） |
| `arcvdev` | Areca RAID / 存储控制器 |
| `ftdibus` | FTDI USB 转串口 |
| `hdbusext` | HD 总线扩展 |
| `hideventfilter` | HID 事件过滤 |
| `lt6911au` | LT6911 视频桥 / USB 采集相关 |
| `csvad` | 虚拟音频设备类驱动 |
| `iddvmonitor` | 间接显示（IDD）虚拟显示器 |
| `netadapter` / `netbridge` | 网络适配器 / 网桥类 |
| `prnms006` / `prnms009` | Microsoft 打印类驱动 |

### 软件附加驱动（非主板原厂硬件，重装系统可不装）

| 文件夹前缀 | 说明 |
| --- | --- |
| `vboxnetadp6` / `vboxnetlwf` / `vboxusb` | Oracle **VirtualBox** 网络 / USB |
| `vmci` / `vmusb` / `vmonitorbus` / `vmultia` | **VMware** 虚拟机相关 |
| `orayidddriver` / `orayusbvhci` / `orayvgc` | **向日葵** 远程控制相关 |
| `npcap` | Npcap 抓包驱动（Wireshark 等） |
| `virtualcamera` | 虚拟摄像头 |
| `wvmd` | 其它虚拟设备驱动 |

## 目录说明

```text
MAXHUB-drivers/
├── README.md          # 本说明
├── .gitattributes     # Git LFS（大文件）
└── drivers/           # 完整驱动备份（按 INF 分包）
    ├── nv_dispig.inf_amd64_...
    ├── netwtw08.inf_amd64_...
    └── ...
```

## 注意

- 本包为 **Windows 10 x64** 上导出的驱动存储备份，优先用于同配置 MAXHUB / 领效机型重装或修复黄叹号。
- NVIDIA 显示驱动体积很大；仓库使用 **Git LFS** 托管超过约 100 MB 的文件。
- 克隆时请确保已安装 Git LFS：`git lfs install`，再 `git clone`。
