# Moonlight kernel for Realme Moon (RMX2193)

An ARM64 Android 4.14.186 kernel for running containers in an Alpine chroot on Realme Moon. The chroot shares Android's kernel: Docker needs namespaces, cgroups, and networking support from this build. Tailscale can use the kernel's TUN driver.

**Test status:** The kernel and MT6768 device tree were built in an Ubuntu Codespace. The resulting image has not been boot-tested on Moon; Docker and Tailscale have not been verified on-device. The development phone was running Moonlight 4.14.220.

## Build on Ubuntu 24.04 (x86-64)

Run these commands from the repository root. Install the host tools and ARM cross-binutils:

```sh
sudo apt-get update
sudo apt-get install -y build-essential bc bison flex libssl-dev libelf-dev \
  binutils-aarch64-linux-gnu binutils-arm-linux-gnueabi device-tree-compiler \
  python3 perl curl lz4
```

Use Android Clang **r383902b** (11.0.2). The build script looks for it beside the checkout:

```sh
mkdir -p ../clang-r383902b
curl -fL --retry 3 'https://android.googlesource.com/platform/prebuilts/clang/host/linux-x86/+archive/refs/heads/android11-d1-b-release/clang-r383902b.tar.gz' \
  | tar -xz -C ../clang-r383902b
../clang-r383902b/bin/clang --version
./build-moon-docker.sh
```

The script loads [`moon_defconfig`](arch/arm64/configs/moon_defconfig) and builds with four parallel jobs. Set `CLANG_DIR`, `OUT_DIR`, or `JOBS` to override the toolchain directory, output directory, or parallelism. `CLANG_DIR` should contain `bin/clang`.

The default output is `../moon-docker-out/arch/arm64/boot/Image.gz-dtb`: a compressed kernel with the device tree appended, **not** a flashable `boot.img` or recovery ZIP.

## What the configuration provides

- **Isolation and limits:** IPC, PID, network and user namespaces; device and PID cgroups; CPU bandwidth and block I/O controls.
- **Container storage and networking:** OverlayFS, veth pairs, bridge netfilter, IPv4 NAT, IPVS and VXLAN.
- **Tailscale:** built-in TUN support. Tailscale itself is installed and started from userspace.

Docker still needs a working cgroup mount layout and compatible SELinux policy on Android. Building this kernel does not install or start `dockerd`.
