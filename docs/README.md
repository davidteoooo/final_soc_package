Final FPGA SoC package

Files:
- rtl/: custom RTL modules
- firmware/: source for two firmware modes
- matlab/: script to generate test image + golden reference
- tb/: self-checking testbench
- docs/: checklist and run order

Important:
- Keep your existing VexRiscv_min.v in the project.
- This package expects two data files at simulation time:
  - image_in.mem
  - image_golden.mem
- Firmware is loaded through:
  - firmware.mem

Build flow:
1) Run MATLAB script to generate image_in.mem and image_golden.mem
2) Compile firmware_accel or firmware_sw into firmware.mem
3) Simulate tb_soc
