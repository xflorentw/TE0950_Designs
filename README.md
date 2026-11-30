# TE0950 Designs V0.3

This repository contains designs and tutorial running on the Trenz TE0950 board showcasing a Versal Edge VE2302 device.

The following table list the different designs/tutorials and the tool versions they are targetting. Previous versions of the tools might be supported in other branches of the repository.

<table style="width:80%">
 <tr>
    <td width="20%" align="center"><b>Tutorial/Design</b>
    <td width="10%" align="center"><b>Supported Version</b>
    <td width="70%" align="center"><b>Description</b>
 </tr>
 <tr>
    <td align="center"><a href="./01_TE0950_basic/">TE0950 Basic</a></td>
    <td align="center">2026.2</td>
    <td align="center">Basic design (no DDR) running baremetal</td>
 </tr>
  <tr>
    <td align="center"><a href="./02_TE0950_basic_DDR/">TE0950 Basic DDR</a></td>
    <td align="center">2026.2</td>
    <td align="center">Basic design (with DDR) running baremetal</td>
 </tr>
 <tr>
    <td align="center"><a href="./03_TE0950_Basic_Linux/">TE0950 Basic Linux (Petalinux)</a></td>
    <td align="center">2026.2</td>
    <td align="center">Basic design (with DDR) running Linux (built with Petalinux)</td>
 </tr>
 <tr>
    <td align="center"><a href="./04_AMD_Vivado_Custom_Configurable_Example/">AMD Vivado Custom Configurable Example Design</a></td>
    <td align="center">2026.2</td>
    <td align="center">Example of a Custom Configurable Example Design for AMD Vivado which can create
      an extensible platform for custom boards for use in Vitis Acceleration flow</td>
 </tr>
  <tr>
    <td align="center"><a href="./05_TE0950_Basic_Accel/">TE0950 Basic Acceleration</a></td>
    <td align="center">2025.2</td>
    <td align="center">Example of a Vitis Acceleration on TE0950 including AIE + PS + HLS kernels</td>
 </tr>
   <tr>
    <td align="center"><a href="./06_TE0950_Basic_Linux_EDF/">TE0950 Basic Linux (Yocto)</a></td>
    <td align="center">2026.2</td>
    <td align="center">Basic design (with DDR) running Linux (built with EDF)</td>
 </tr>
 </table>

 
<p class="sphinxhide" align="center"><sub>Copyright © 2025 - 2026 Florent Werbrouck</sub></p>
