# Пакетное моделирование в ModelSim/QuestaSim из корня проекта.
transcript on
if {[file exists work]} {
    vdel -lib work -all
}
vlib work
vmap work work

vlog -sv rtl/apb_master.sv rtl/apb_slave.sv rtl/apb_top.sv tb/tb_apb.sv
vsim -c -voptargs=+acc work.tb_apb
run -all
quit -f
