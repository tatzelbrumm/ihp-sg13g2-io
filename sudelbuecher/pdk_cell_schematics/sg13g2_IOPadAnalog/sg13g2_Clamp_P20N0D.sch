v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
E {}
C {iopin.sym} 60 -400 0 0 {name=p_iovdd lab=iovdd}
C {iopin.sym} 60 -100 0 0 {name=p_pad lab=pad}
C {iopin.sym} 60 0 0 0 {name=p_iovss lab=iovss}
N 60 -400 560 -400 {lab=iovdd}
C {sg13g2_pr/sg13_hv_pmos.sym} 300 -300 0 0 {name=P1 w=133.2u l=600.0n ng=20 m=1 ad=2.531e-11 as=2.731e-11 pd=0.0001408 ps=0.0001547 model=sg13_hv_pmos spiceprefix=X
format="@spiceprefix@name @pinlist @model w=@w l=@l ng=@ng ad=@ad as=@as pd=@pd ps=@ps m=@m"}
N 320 -400 320 -330 {lab=iovdd}
N 320 -300 360 -300 {lab=iovdd}
N 360 -300 360 -400 {lab=iovdd}
N 320 -270 320 -100 {lab=pad}
N 280 -300 280 -220 {lab=net2}
C {sg13g2_pr/sg13_hv_pmos.sym} 500 -300 0 0 {name=P0 w=133.2u l=600.0n ng=20 m=1 ad=2.531e-11 as=2.731e-11 pd=0.0001408 ps=0.0001547 model=sg13_hv_pmos spiceprefix=X
format="@spiceprefix@name @pinlist @model w=@w l=@l ng=@ng ad=@ad as=@as pd=@pd ps=@ps m=@m"}
N 520 -400 520 -330 {lab=iovdd}
N 520 -300 560 -300 {lab=iovdd}
N 560 -300 560 -400 {lab=iovdd}
N 520 -270 520 -100 {lab=pad}
N 480 -300 480 -220 {lab=net2}
N 180 -220 480 -220 {lab=net2}
N 60 -100 520 -100 {lab=pad}
C {sg13g2_pr/rppd.sym} 180 -300 2 0 {name=R0 R=6.768K l=12.9u w=500n model=rppd body=iovdd spiceprefix=X
format="@spiceprefix@name @pinlist @body @model R=@R l=@l w=@w"}
N 180 -330 180 -400 {lab=iovdd}
N 180 -270 180 -220 {lab=net2}
C {sg13g2_pr/ptap1.sym} 300 30 0 0 {name=R1 R=9.826 w=8.1851e-06 l=8.1851e-06 model=ptap1 spiceprefix=X
format="@spiceprefix@name @pinlist @model R=@R"}
N 60 0 300 0 {lab=iovss}
N 300 60 300 90 {lab=sub!}
C {lab_pin.sym} 300 90 0 1 {name=l_sub!_300_90 lab=sub!}
