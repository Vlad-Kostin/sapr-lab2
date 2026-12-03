# Графическое моделирование демонстрационного режима: vsim -do scripts/wave.do
transcript on
if {![file exists work]} {vlib work}
vmap work work
vlog +incdir+tb -sv rtl/apb_master.sv rtl/apb_slave.sv rtl/apb_top.sv tb/apb_tb.sv tb/apb_patterns_tb.sv
vsim -voptargs=+acc -gDEMO_MODE=1 work.apb_tb
add wave -divider {APB bus}
add wave sim:/apb_tb/pclk sim:/apb_tb/presetn
add wave sim:/apb_tb/psel sim:/apb_tb/penable sim:/apb_tb/pready
add wave sim:/apb_tb/pwrite sim:/apb_tb/paddr
add wave sim:/apb_tb/pwdata sim:/apb_tb/prdata sim:/apb_tb/pslverr
add wave -divider {Slave registers}
add wave sim:/apb_tb/slave/register_with_some_name
add wave sim:/apb_tb/slave/date_value
add wave sim:/apb_tb/slave/surname
add wave sim:/apb_tb/slave/given_name
add wave -divider {Result}
add wave sim:/apb_tb/passed
run 700 ns
wave zoom full
