# Milk-V Duo Clean Buildroot Workspace

This repository is an ongoing effort to create a **clean, production-ready, and decoupled Buildroot environment** for the Milk-V Duo (SG2002/CV1800B) series, completely free from the vendor's monolithic SDK mess.

Instead of hacking the Buildroot source tree directly, this project strictly adheres to embedded Linux best practices by utilizing the official `BR2_EXTERNAL` mechanism.

## 🏗️ Architecture

All custom logic, board support files, and configurations are completely isolated from the build system:

* **`buildroot/`** — Pristine, unmodified Buildroot upstream environment (integrated as a Git submodule).
* **`duo-external/`** — Our dedicated external layer containing target defconfigs, rootfs overlays, and board-specific files.
* **Decoupled Toolchain** — Uses a streamlined GCC 10 + glibc toolchain hosted in an isolated repository to prevent multi-gigabyte vendor repository downloads.
* **Clean Kernel Mirror** — Uses a dedicated Linux 5.10 repository containing only the necessary patches and device trees for Sophgo chips.

---

## 🚀 Quick Start

### 1. Clone the repository with submodules
```bash
git clone --recursive [https://github.com/YOUR_USERNAME/YOUR_REPO_NAME.git](https://github.com/YOUR_USERNAME/YOUR_REPO_NAME.git)
cd YOUR_REPO_NAME
```

### 2. Initialize the Board Configuration

This step creates an out-of-tree build/ directory and generates a local configuration:
```bash
make -C buildroot BR2_EXTERNAL=$(pwd)/duo-external O=$(pwd)/build milkv_duo256_defconfig
```

### 3. Build the System

Once initialized, you can manage the entire workflow directly from the build/ directory without any global flags:

```bash
cd build
make menuconfig       # Configure Buildroot packages
make linux-menuconfig # Configure Linux Kernel
make savedefconfig    # Safely update your duo-external defconfig
make                  # Compile the rootfs and kernel
```

## 🎯 Project Goals

    [x] Isolate vendor code into a clean BR2_EXTERNAL structure.

    [x] Decouple the massive host-tools repository into a lightweight download.

    [x] Maintain clean out-of-tree (O=) build directory separation.

    [ ] Integrate genimage.cfg for automatic bootable SD-card .img generation.

    [ ] Mainline kernel experimentation (future step).