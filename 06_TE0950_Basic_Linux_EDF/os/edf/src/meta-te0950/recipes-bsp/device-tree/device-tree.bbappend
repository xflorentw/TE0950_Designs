#
# Copyright (C) 2026, Florent Werbrouck. All rights reserved.
# SPDX-License-Identifier: MIT
#

# TE0950 board specific device tree nodes (eMMC, SD, QSPI, USB, I2C, GPIO names).
# EXTRA_DT_INCLUDE_FILES copies TE0950.dtsi next to the generated Linux domain
# device tree and appends an #include for it, so its &label overrides apply.

FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# Only the custom machine (used to build BOOT.BIN, which carries the device tree) gets the
# TE0950 nodes. The recipe is also built for the PMC/PSM MicroBlaze firmware multiconfigs
# and may be built for the generic machine used for the disk image: their device trees do
# not have these labels (qspi, i2c0, ...) and would fail to compile.
EXTRA_DT_INCLUDE_FILES:append = "${@' TE0950.dtsi' if d.getVar('MACHINE') == 'versal-te0950-sdt-basic' and d.getVar('BB_CURRENT_MC') in (None, '', 'default') else ''}"
