vlib work
vlog *.v
vsim work.processor_tb
    add wave -divider "=== SYSTEM ==="
    add wave -color Yellow /processor_tb/uut/clk
    add wave -radix hexadecimal /processor_tb/uut/pc
    add wave -radix hexadecimal /processor_tb/uut/instruc

    add wave -divider "=== ALU & FLAGS ==="
    add wave -radix hexadecimal /processor_tb/uut/sum 
    add wave -color Red -radix binary /processor_tb/uut/status_Z
    add wave -color Red -radix binary /processor_tb/uut/status_N
    add wave -color Red -radix binary /processor_tb/uut/status_V

    add wave -divider "=== MEMORY & REGISTER ==="
    add wave -radix hexadecimal /processor_tb/uut/registerfile
    add wave -radix hexadecimal /processor_tb/uut/datmem
view wave
wave zoom full
run 400ns