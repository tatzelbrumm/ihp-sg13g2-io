v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
E {}
C {iopin.sym} 60 -500 0 0 {name=p_vdd lab=vdd}
C {iopin.sym} 60 -400 0 0 {name=p_iovdd lab=iovdd}
C {iopin.sym} 60 -200 0 0 {name=p_pad lab=pad}
C {iopin.sym} 60 0 0 0 {name=p_iovss lab=iovss}
C {iopin.sym} 60 100 0 0 {name=p_vss lab=vss}
C {iopin.sym} 1180 -200 0 1 {name=p_padres lab=padres}
T {vdd: port only, not connected inside (IHP netlist)} 200 -515 0 0 0.3 0.3 {}
N 60 -400 1040 -400 {lab=iovdd}
N 60 0 1040 0 {lab=iovss}
N 60 -200 980 -200 {lab=pad}
C {sg13g2_io_cells/sg13g2_Clamp_P20N0D.sym} 200 -260 0 0 {name=XI0}
N 200 -320 200 -400 {lab=iovdd}
N 260 -260 290 -260 {lab=iovss}
C {lab_pin.sym} 290 -260 0 1 {name=l_13 lab=iovss}
C {sg13g2_io_cells/sg13g2_DCPDiode.sym} 440 -260 0 0 {name=XI2}
N 440 -320 440 -400 {lab=iovdd}
N 500 -260 530 -260 {lab=iovss}
C {lab_pin.sym} 530 -260 0 1 {name=l_17 lab=iovss}
C {sg13g2_io_cells/sg13g2_Clamp_N20N0D.sym} 640 -140 0 0 {name=XI4}
N 640 -80 640 0 {lab=iovss}
C {sg13g2_io_cells/sg13g2_DCNDiode.sym} 820 -140 0 0 {name=XI5}
N 820 -80 820 0 {lab=iovss}
N 880 -140 910 -140 {lab=iovdd}
C {lab_pin.sym} 910 -140 0 1 {name=l_23 lab=iovdd}
C {sg13g2_io_cells/sg13g2_SecondaryProtection.sym} 1040 -200 0 0 {name=XI3}
N 1100 -200 1180 -200 {lab=padres}
N 1040 -260 1040 -400 {lab=iovdd}
N 1040 -140 1040 0 {lab=iovss}
C {sg13g2_pr/ptap1.sym} 200 130 0 0 {name=R0 R=22.579 w=4.8850e-06 l=4.8850e-06 model=ptap1 spiceprefix=X
format="@spiceprefix@name @pinlist @model R=@R"}
N 60 100 200 100 {lab=vss}
C {sg13g2_pr/ptap1.sym} 300 30 0 0 {name=R1 R=214.8m w=6.5575e-05 l=6.5575e-05 model=ptap1 spiceprefix=X
format="@spiceprefix@name @pinlist @model R=@R"}
N 200 160 200 180 {lab=sub!}
N 200 180 340 180 {lab=sub!}
N 300 60 300 180 {lab=sub!}
C {lab_pin.sym} 340 180 0 1 {name=l_34 lab=sub!}
