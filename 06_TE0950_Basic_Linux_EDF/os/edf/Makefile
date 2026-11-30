#
# Copyright (C) 2026, Florent Werbrouck. All rights reserved.
# SPDX-License-Identifier: MIT
#

# =========================================================
# PROJECT SETTINGS
# =========================================================
VIVADO_PROJECT_NAME  ?= TE0950_basic_DDR
XSA_FILE             ?= $(VIVADO_PROJECT_NAME).xsa
# Custom machine generated from the SDT: used ONLY to build BOOT.BIN (PDI, PLM, PSM, TF-A,
# U-Boot and device tree). The Linux disk image is built for the generic EDF machine of the
# device family, as intended by AMD (the generic image is also the one supported by EDF)
MACHINE_NAME         ?= versal-te0950-sdt-basic
IMAGE_MACHINE        ?= amd-cortexa72-common
IMAGE                ?= edf-linux-disk-image

# AMD EDF release (branch of https://github.com/Xilinx/yocto-manifests)
YOCTO_URL            := https://github.com/Xilinx/yocto-manifests.git
YOCTO_REL            ?= rel-v2026.2
YOCTO_MANIFEST       ?= default-edf.xml
REPO_URL             := https://storage.googleapis.com/git-repo-downloads/repo

# Yocto must NOT be built on NFS: sources, build and tmp live on a local disk.
WORK_DIR             ?= /tmp/yocto-${USER}/TE0950_basic_linux_edf
EDF_ROOT             := ${WORK_DIR}/edf
BUILD_DIR            := ${EDF_ROOT}/build
LOCAL_CONF           := ${BUILD_DIR}/conf/local.conf
YOCTO_TMPDIR         := ${WORK_DIR}/tmp
YOCTO_DL_DIR         := ${WORK_DIR}/downloads
YOCTO_SSTATE_DIR     := ${WORK_DIR}/sstate-cache
BOOT_DEPLOY_DIR      := ${YOCTO_TMPDIR}/deploy/images/${MACHINE_NAME}
DEPLOY_DIR           := ${YOCTO_TMPDIR}/deploy/images/${MACHINE_NAME}
IMAGE_DEPLOY_DIR     := ${YOCTO_TMPDIR}/deploy/images/${IMAGE_MACHINE}
WIC_NAME             := ${IMAGE}-${IMAGE_MACHINE}.rootfs.wic
REPO                 := ${WORK_DIR}/bin/repo
BUILDTOOLS_ENV       := ${EDF_ROOT}/sources/openembedded-core/buildtools/environment-setup-x86_64-pokysdk-linux

# Primary boot mode written in the machine configuration:
# 5 = SD1 (v2.0), the TE0950 SD card slot. Other values: see gen-machine-conf docs
BOOT_MODE            ?= 5

# =========================================================
# SOURCE / OUTPUT DIRECTORIES
# =========================================================
CURR_DIR             := $(shell pwd)
XSA_PATH             := ${CURR_DIR}/../../vivado/build/${XSA_FILE}
SDT_DIR              := ${CURR_DIR}/sdt
LAYER_DIR            := ${CURR_DIR}/src/meta-te0950
IMAGES_DIR           := ${CURR_DIR}/images

# Yocto, gen-machine-conf and Vivado/Vitis environments must never be
# mixed: every Yocto command runs in an empty environment (only proxies are kept).
YOCTO_SH             := env -i HOME=$$HOME USER=$$USER LANG=C.UTF-8 TERM=$$TERM PATH=/usr/bin:/bin \
                        $${http_proxy:+http_proxy=$$http_proxy} $${https_proxy:+https_proxy=$$https_proxy} \
                        $${no_proxy:+no_proxy=$$no_proxy} bash -c
YOCTO_INIT           := cd ${EDF_ROOT} && . ./edf-init-build-env > /dev/null
BUILDTOOLS_INIT      := . ${BUILDTOOLS_ENV}

##############
# Build Flow #
##############
.PHONY: all sdt edf_sources buildtools add_layer machineconf build bootbin wic_bootbin images clean help

all: sdt edf_sources buildtools machineconf build bootbin wic_bootbin images

help:
	@echo "Targets:"
	@echo "  sdt          Generate the System Device Tree from the XSA (needs Vitis sdtgen)"
	@echo "  edf_sources  Download the AMD EDF Yocto sources with repo"
	@echo "  buildtools   Install the Yocto buildtools (needed by gen-machine-conf)"
	@echo "  machineconf  Add the TE0950 layer and run gen-machine-conf on the SDT"
	@echo "  build        bitbake ${IMAGE} for the generic machine ${IMAGE_MACHINE}"
	@echo "  bootbin      bitbake xilinx-bootbin for the custom machine ${MACHINE_NAME}"
	@echo "  wic_bootbin  Copy BOOT.BIN into the boot partition of the wic image"
	@echo "  images       Copy the SD card image and boot files to ./images"
	@echo "  clean        Remove the SDT, the images and the Yocto work directory"

# 1. System Device Tree (run with the Vivado/Vitis environment sourced)
sdt:
	rm -rf ${SDT_DIR}
	sdtgen -xsa ${XSA_PATH} -dir ${SDT_DIR}

# 2. EDF sources
${REPO}:
	mkdir -p ${WORK_DIR}/bin
	curl -s ${REPO_URL} -o ${REPO}
	chmod a+x ${REPO}

${EDF_ROOT}/edf-init-build-env: ${REPO}
	mkdir -p ${EDF_ROOT}
	${YOCTO_SH} "cd ${EDF_ROOT} && ${REPO} init -u ${YOCTO_URL} -b ${YOCTO_REL} -m ${YOCTO_MANIFEST} </dev/null && ${REPO} sync -j8"

edf_sources: ${EDF_ROOT}/edf-init-build-env

# 3. Buildtools (gen-machine-conf needs a recent host toolchain)
${BUILDTOOLS_ENV}: ${EDF_ROOT}/edf-init-build-env
	${YOCTO_SH} "cd ${EDF_ROOT} && ./sources/openembedded-core/scripts/install-buildtools </dev/null"

buildtools: ${BUILDTOOLS_ENV}

# 4. Machine configuration: custom layer, then gen-machine-conf
add_layer: ${BUILDTOOLS_ENV}
	${YOCTO_SH} "${YOCTO_INIT} && bitbake-layers show-layers | grep -q meta-te0950 || bitbake-layers add-layer ${LAYER_DIR}"

# gen-machine-conf: no -g option because the design has no programmable logic (static PL)
machineconf: add_layer
	test -f ${SDT_DIR}/system-top.dts || $(MAKE) sdt
	${YOCTO_SH} "${YOCTO_INIT} && ${BUILDTOOLS_INIT} && cd ${BUILD_DIR} && \
	  gen-machine-conf parse-sdt --hw-description ${SDT_DIR} -c conf -l ${LOCAL_CONF} \
	  --machine-name ${MACHINE_NAME} --add-config CONFIG_SUBSYSTEM_BOOTMODE_${BOOT_MODE}=y --force"
	sed -i '/^MACHINE = "${MACHINE_NAME}"/d' ${LOCAL_CONF}
	grep -q 'TE0950 project settings' ${LOCAL_CONF} || { \
	  echo '# TE0950 project settings' >> ${LOCAL_CONF}; \
	  echo 'TMPDIR = "${YOCTO_TMPDIR}"' >> ${LOCAL_CONF}; \
	  echo 'DL_DIR = "${YOCTO_DL_DIR}"' >> ${LOCAL_CONF}; \
	  echo 'SSTATE_DIR = "${YOCTO_SSTATE_DIR}"' >> ${LOCAL_CONF}; \
	  echo '# SPDX generation is very heavy (time and memory) and not needed here' >> ${LOCAL_CONF}; \
	  echo 'INHERIT:remove = "create-spdx"' >> ${LOCAL_CONF}; }

# 5. Linux disk image of the generic machine (MACHINE is set per command: the
#    MACHINE line written by gen-machine-conf in local.conf is removed by machineconf)
build:
	${YOCTO_SH} "${YOCTO_INIT} && MACHINE=${IMAGE_MACHINE} bitbake ${IMAGE}"

# 6. BOOT.BIN (PLM, PSM, TF-A, U-Boot and device tree of the custom machine)
bootbin:
	${YOCTO_SH} "${YOCTO_INIT} && MACHINE=${MACHINE_NAME} bitbake xilinx-bootbin"

# 7. Put BOOT.BIN in the first (boot) partition of the wic image
#    (2026.2: wic must be added to the recipe sysroot and run through oe-run-native)
wic_bootbin:
	${YOCTO_SH} "${YOCTO_INIT} && bitbake wic-native -c addto_recipe_sysroot && \
	  oe-run-native wic-native wic cp ${BOOT_DEPLOY_DIR}/boot.bin `readlink -f ${IMAGE_DEPLOY_DIR}/${WIC_NAME}`:1"

# The .wic.xz and .bmap produced by bitbake are generated BEFORE BOOT.BIN is copied into
# the wic, so they are not shipped: a fresh .xz is created from the updated wic instead
images:
	mkdir -p ${IMAGES_DIR}
	cp -L ${IMAGE_DEPLOY_DIR}/${WIC_NAME} ${IMAGES_DIR}/
	cp -L ${BOOT_DEPLOY_DIR}/boot.bin ${IMAGES_DIR}/BOOT.BIN
	rm -f ${IMAGES_DIR}/${WIC_NAME}.xz
	xz -k -f -T0 ${IMAGES_DIR}/${WIC_NAME}
	ls -lh ${IMAGES_DIR}

clean:
	rm -rf ${SDT_DIR} ${IMAGES_DIR} ${WORK_DIR}