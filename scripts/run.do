onerror {quit -code 1}
onbreak {quit -code 1}
transcript on
if {[file exists work]} {vdel -lib work -all}
vlib work
vmap work work
vlog +incdir+tb -sv rtl/apb_master.sv rtl/apb_slave.sv rtl/apb_top.sv tb/apb_tb.sv tb/apb_patterns_tb.sv
foreach mode {1 0} {
    vsim -voptargs=+acc -gDEMO_MODE=$mode work.apb_tb -wlf lab2-mode$mode.wlf
    log /apb_tb/*
    run 2 us
    if {[examine -radix unsigned /apb_tb/passed] != 1} {quit -code 1}
    puts "PASS: lab2 DEMO_MODE=$mode"
    quit -sim
}
vsim -voptargs=+acc work.apb_patterns_tb -wlf lab2-patterns.wlf
log /apb_patterns_tb/*
run 2 us
if {[examine -radix unsigned /apb_patterns_tb/passed] != 1} {quit -code 1}
puts {PASS: lab2 patterns}
quit -code 0
