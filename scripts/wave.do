# Графическое моделирование: vsim -do scripts/wave.do
transcript on
if {![file exists work]} {
    vlib work
}
vmap work work
vlog -sv rtl/apb_master.sv rtl/apb_slave.sv rtl/apb_top.sv tb/tb_apb.sv
vsim -voptargs=+acc work.tb_apb

add wave -divider {Command interface}
add wave sim:/tb_apb/pclk sim:/tb_apb/presetn sim:/tb_apb/start
add wave sim:/tb_apb/write sim:/tb_apb/addr sim:/tb_apb/wdata
add wave sim:/tb_apb/busy sim:/tb_apb/done sim:/tb_apb/rdata sim:/tb_apb/slverr
add wave -divider {APB bus}
add wave sim:/tb_apb/dut/psel sim:/tb_apb/dut/penable sim:/tb_apb/dut/pready
add wave sim:/tb_apb/dut/pwrite sim:/tb_apb/dut/paddr
add wave sim:/tb_apb/dut/pwdata sim:/tb_apb/dut/prdata sim:/tb_apb/dut/pslverr
add wave -divider {Slave registers}
add wave sim:/tb_apb/dut/slave_inst/register_with_some_name
add wave sim:/tb_apb/dut/slave_inst/date_register
add wave sim:/tb_apb/dut/slave_inst/surname_register
add wave sim:/tb_apb/dut/slave_inst/name_register

run -all
wave zoom full
