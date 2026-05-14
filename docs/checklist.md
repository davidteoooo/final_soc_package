Comparison checklist

1. Generate input and golden
   - Run matlab/make_image_and_golden.m
   - It creates:
     - image_in.mem
     - image_golden.mem
     - image_in.png
     - image_golden.png

2. Build accelerator firmware
   - Compile firmware/startup.S + firmware/main_accel.c
   - Convert ELF to Verilog memory:
     - firmware.mem

3. Build software-only firmware
   - Compile firmware/startup.S + firmware/main_sw.c
   - Convert ELF to Verilog memory:
     - firmware.mem

4. Simulate the SoC
   - Make sure these files are in the simulator working directory:
     - firmware.mem
     - image_in.mem
     - image_golden.mem

5. Check the transcript
   - The testbench prints:
     - first time output frame matched golden
     - PASS/FAIL
     - all output frame values

6. Compare accelerator vs software
   - Use the same input image
   - Use the same output base (0x100)
   - Compare:
     - output frame values
     - simulator time when the frame first matches golden
     - number of mismatches (must be 0)

7. Expected memory layout
   - input image: RAM[0..24]
   - output frame: RAM[64..88]
   - valid Sobel outputs occupy the top-left 3x3 region of that 5x5 frame
