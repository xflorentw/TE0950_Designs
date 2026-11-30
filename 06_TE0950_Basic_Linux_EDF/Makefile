#
# Copyright (C) 2025 - 2026, Florent Werbrouck. All rights reserved.
# SPDX-License-Identifier: MIT
#

##############
# Build Flow #
##############
.PHONY: clean help all vivado sdt edf

ECHO := @echo

help::
	$(ECHO) "Makefile Usage:"
	$(ECHO) "  make vivado"
	$(ECHO) "      Builds the Vivado project (needs the Vivado 2026.2 environment)"
	$(ECHO) ""
	$(ECHO) "  make sdt"
	$(ECHO) "      Generates the System Device Tree from the XSA"
	$(ECHO) "      * Needs the Vitis 2026.2 environment (sdtgen) and the vivado rule completed"
	$(ECHO) ""
	$(ECHO) "  make edf"
	$(ECHO) "      Downloads EDF, generates the machine and builds the Linux image"
	$(ECHO) "      * Yocto commands run in an isolated (empty) environment automatically"
	$(ECHO) "      * Depends on the sdt rule to be completed"
	$(ECHO) ""
	$(ECHO) "  make all"
	$(ECHO) "      Runs vivado, sdt and edf (Vivado/Vitis 2026.2 environment sourced)"
	$(ECHO) ""
	$(ECHO) "  make clean"
	$(ECHO) "      Command to remove all the generated files."

vivado:
	$(MAKE) all -C vivado

sdt:
	$(MAKE) sdt -C os/edf

edf:
	$(MAKE) edf_sources buildtools machineconf build bootbin wic_bootbin images -C os/edf

all: vivado sdt edf

clean:
	$(MAKE) clean -C vivado
	$(MAKE) clean -C os/edf
