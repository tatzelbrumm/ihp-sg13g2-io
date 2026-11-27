v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
E {}
C {iopin.sym} 60 -500 0 0 {name=p_vdd lab=vdd}
C {iopin.sym} 60 -400 0 0 {name=p_iovdd lab=iovdd}
C {iopin.sym} 60 0 0 0 {name=p_iovss lab=iovss}
C {iopin.sym} 60 100 0 0 {name=p_vss lab=vss}
T {vdd: port only, not connected inside (IHP netlist)} 200 -515 0 0 0.3 0.3 {}
N 60 -400 640 -400 {lab=iovdd}
N 60 0 640 0 {lab=iovss}
C {sg13g2_io_cells/sg13g2_RCClampResistor.sym} 200 -260 0 0 {name=XI3}
N 200 -320 200 -400 {lab=iovdd}
N 200 -200 340 -200 {lab=net1}
C {sg13g2_io_cells/sg13g2_RCClampInverter.sym} 400 -200 0 0 {name=XI2}
N 400 -260 400 -400 {lab=iovdd}
N 400 -140 400 0 {lab=iovss}
N 460 -200 580 -200 {lab=net4}
C {sg13g2_io_cells/sg13g2_Clamp_N43N43D4R.sym} 640 -200 0 0 {name=XI1}
N 640 -260 640 -400 {lab=iovdd}
N 640 -140 640 0 {lab=iovss}
C {sg13g2_pr/ptap1.sym} 200 130 0 0 {name=R0 R=22.472 w=4.9000e-06 l=4.9000e-06 model=ptap1 spiceprefix=X
format="@spiceprefix@name @pinlist @model R=@R"}
N 60 100 200 100 {lab=vss}
C {sg13g2_pr/ptap1.sym} 300 30 0 0 {name=R1 R=453.388m w=4.4535e-05 l=4.4535e-05 model=ptap1 spiceprefix=X
format="@spiceprefix@name @pinlist @model R=@R"}
N 200 160 200 180 {lab=sub!}
N 200 180 340 180 {lab=sub!}
N 300 60 300 180 {lab=sub!}
C {lab_pin.sym} 340 180 0 1 {name=l_23 lab=sub!}
