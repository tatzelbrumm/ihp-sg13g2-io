v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
E {}
C {iopin.sym} 60 -300 0 0 {name=p_pad lab=pad}
C {iopin.sym} 60 0 0 0 {name=p_iovss lab=iovss}
C {sg13g2_pr/sg13_hv_nmos.sym} 400 -150 0 0 {name=N0 w=88.000u l=600.0n ng=20 m=1 ad=1.672e-11 as=1.804e-11 pd=9.56e-05 ps=0.000105 model=sg13_hv_nmos spiceprefix=X
format="@spiceprefix@name @pinlist @model w=@w l=@l ng=@ng ad=@ad as=@as pd=@pd ps=@ps m=@m"}
N 60 -300 420 -300 {lab=pad}
N 420 -300 420 -180 {lab=pad}
N 60 0 600 0 {lab=iovss}
N 420 -120 420 0 {lab=iovss}
C {sg13g2_pr/rppd.sym} 300 -90 2 0 {name=R0 R=1.959K l=3.54u w=500n model=rppd body=sub! spiceprefix=X
format="@spiceprefix@name @pinlist @body @model R=@R l=@l w=@w"}
N 300 -120 300 -150 {lab=net2}
N 300 -150 380 -150 {lab=net2}
N 300 -60 300 0 {lab=iovss}
C {sg13g2_pr/ptap1.sym} 560 -50 2 0 {name=R1 R=11.438 w=7.4699e-06 l=7.4699e-06 model=ptap1 spiceprefix=X
format="@spiceprefix@name @pinlist @model R=@R"}
N 560 -20 560 0 {lab=iovss}
N 420 -150 560 -150 {lab=sub!}
N 560 -150 560 -80 {lab=sub!}
N 560 -150 600 -150 {lab=sub!}
C {lab_pin.sym} 600 -150 0 1 {name=l_sub!_600_-150 lab=sub!}
