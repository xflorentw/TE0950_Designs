# Minimal Linux System on Trenz TE0950 Board using the AMD Embedded Development Framework (EDF)

In this example we are using the same design as <a href="../03_TE0950_Basic_Linux/">03_TE0950_Basic_Linux</a> and building Linux for this platform with **EDF** (Yocto based) 2026.2 / EDF release 26.11, instead of PetaLinux.

## 0. Requirements

| Item | Requirement |
|---|---|
| Vivado / Vitis | 2026.2 (Vivado to build the design, Vitis for `sdtgen`) |
| Board files | Trenz TE0950 board part **1.2** installed in your board repository with the workaround mentioned in [02_TE0950_basic_DDR](../02_TE0950_basic_DDR) |
| Host | Linux host supported by Yocto (see the [EDF documentation](https://edf.docs.amd.com/en/latest/downloads.html#supported-linux-host-distributions)), `git`, `python3`, `curl`, `xz` and the other [Yocto host packages](https://edf.docs.amd.com/en/latest/yocto/setting-up-the-yocto-environment.html) |
| Network | Access to `github.com`, `storage.googleapis.com` and `edf.amd.com` (EDF sources, the `repo` tool, the downloads and the shared state cache mirrors) |
| Disk | About 50 GB for a build reusing the AMD shared state cache. A local disk is required (**not NFS**) |
| Time | The first build takes a long time (sources and packages), the next ones reuse the cache |

Important point when building :

1. **Do not mix environments.** Vivado/Vitis and Yocto environments must not be sourced in the same shell. The Makefile in `os/edf` runs all the Yocto commands in an empty environment (`env -i`), so you can still run `make all` from a shell where Vivado/Vitis is sourced.


## 1. Vivado Project

For steps to create the Vivado Design manually, refer to <a href="../02_TE0950_basic_DDR/">02_TE0950_DDR</a>.

> Note: The Vivado project can be created by running `make vivado` from the 06_TE0950_Basic_Linux_EDF folder (Vivado 2026.2 environment sourced).

## 2. EDF Project

To build the EDF project, we start be generating a **System Device Tree (SDT)** using sdtgen tools which is provided as part of the Vitis tools. From the SDT we can create a machine configuration and then build the linux image from it.

```
XSA --sdtgen--> SDT --gen-machine-conf--> Yocto machine --bitbake--> BOOT.BIN + Linux disk image
```

> Note: The complete flow described below can be run with `make all` from the 06_TE0950_Basic_Linux_EDF folder, or step by step with `make sdt` then `make edf`. The individual targets of `os/edf` are listed by `make help`.

1. Generate the System Device Tree from the XSA (Vitis 2026.2 environment sourced)

   `sdtgen -xsa ../../vivado/build/TE0950_basic_DDR.xsa -dir sdt`

   (`make sdt` from the `os/edf` folder)

2. In a **new shell without any Vivado/Vitis environment**, download the EDF sources with the `repo` tool

   ```
   mkdir -p /tmp/yocto-$USER/TE0950_basic_linux_edf/edf && cd /tmp/yocto-$USER/TE0950_basic_linux_edf/edf
   repo init -u https://github.com/Xilinx/yocto-manifests.git -b rel-v2026.2 -m default-edf.xml
   repo sync
   ```

   Then install the Yocto buildtools needed by `gen-machine-conf`

   `./sources/openembedded-core/scripts/install-buildtools`

   (`make edf_sources buildtools`)

3. Create the build environment and add the TE0950 layer

   ```
   source edf-init-build-env
   bitbake-layers add-layer <path_to>/06_TE0950_Basic_Linux_EDF/os/edf/src/meta-te0950
   ```

   The layer `meta-te0950` only contains the board device tree file `TE0950.dtsi` (eMMC, SD, QSPI, USB, I2C and GPIO names). It is added to the Linux device tree with the variable `EXTRA_DT_INCLUDE_FILES`, only for the Linux build (the PMC and PSM firmware builds do not have these nodes).

4. Generate the machine configuration file from the SDT (with the buildtools environment sourced)

   ```
   source sources/openembedded-core/buildtools/environment-setup-x86_64-pokysdk-linux
   cd build
   gen-machine-conf parse-sdt --hw-description <path_to>/os/edf/sdt -c conf -l conf/local.conf \
       --machine-name versal-te0950-sdt-basic --add-config CONFIG_SUBSYSTEM_BOOTMODE_5=y
   ```

   > Notes:
   > - The option `-g` is not used because the design has no programmable logic.
   > - `CONFIG_SUBSYSTEM_BOOTMODE_5` selects the SD card (SD1 v2.0) as boot mode.
   > - `-l` writes `MACHINE = "versal-te0950-sdt-basic"` in `local.conf`. **Remove this line**: the machine is selected on the command line of each `bitbake` command below (a `MACHINE` set in `local.conf` would override it).

   (`make machineconf` removes this line, sets the work directories and disables SPDX generation which is heavy and not needed here)

   > Note: the generated machine `versal-te0950-sdt-basic` is **only used to build `BOOT.BIN`**. As intended by AMD, the Linux image is built for the generic machine of the device family, `amd-cortexa72-common`, which is the machine supported by the EDF images.

5. Build the Linux disk image for the generic machine

   `MACHINE=amd-cortexa72-common bitbake edf-linux-disk-image`

6. Build `BOOT.BIN` for the custom machine (PDI, PLM, PSM firmware, TF-A, U-Boot and device tree with the board settings)

   `MACHINE=versal-te0950-sdt-basic bitbake xilinx-bootbin`

7. Copy `BOOT.BIN` in the first partition of the wic image. With EDF 2026.2, `wic` has to be added to the recipe sysroot and started with `oe-run-native`

   ```
   bitbake wic-native -c addto_recipe_sysroot
   oe-run-native wic-native wic cp tmp/deploy/images/versal-te0950-sdt-basic/boot.bin \
       tmp/deploy/images/amd-cortexa72-common/edf-linux-disk-image-amd-cortexa72-common.rootfs.wic:1
   ```

   (`make build bootbin wic_bootbin`; then `make images` copies the result and a compressed copy to `os/edf/images`)

   > Note: the `.wic.xz` and `.wic.bmap` files produced by `bitbake` are created **before** `BOOT.BIN` is copied, so they do not contain it. Use the `.wic` file, or the `.wic.xz` created by `make images`.

The wic image has 3 partitions: the first one (FAT) contains `BOOT.BIN`, the kernel `Image` and the `systemd-boot` configuration, the third one is the root file system. Unlike the PetaLinux project, no root device has to be configured: the kernel command line uses the `PARTUUID` of the root partition.

## 3. Run on the board

1. On Windows, use a tool to write SD Card such as Win32DiskImager (or `dd` / `bmaptool` on Linux) and burn the SD Card using the file `edf-linux-disk-image-amd-cortexa72-common.rootfs.wic` which is located under `os/edf/images`

2. Insert the SD Card in the TE0950 board and ensure the boot mode is set to SD card
   - S2 [1:3] - [OFF, ON, OFF] - SD Boot

3. Power On the TE0950 board

4. Open a UART terminal (for example Tera Term) and connect to the COM port corresponding to the TE0950 board with the following settings
- **Speed**: 115200
- **Data**: 8-bit
- **Parity**: None
- **Stop Bits**: 1 bit

U-Boot starts `systemd-boot`, which starts Linux, up to the login prompt. Login using `amd-edf` username.

<p class="sphinxhide" align="center"><sub>Copyright © 2026 Florent Werbrouck</sub></p>
