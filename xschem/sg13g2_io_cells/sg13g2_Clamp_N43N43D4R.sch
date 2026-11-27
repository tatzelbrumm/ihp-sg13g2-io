v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
E {}
C {iopin.sym} 60 -300 0 0 {name=p_pad lab=pad}
C {iopin.sym} 60 -150 0 0 {name=p_gate lab=gate}
C {iopin.sym} 60 0 0 0 {name=p_iovss lab=iovss}
C {sg13g2_pr/sg13_hv_nmos.sym} 400 -150 0 0 {name=N0[1:172] w=4.4u l=600.0n ng=1 m=1 ad=1.496e-12 as=1.496e-12 pd=9.48e-06 ps=9.48e-06 model=sg13_hv_nmos spiceprefix=X
format="@spiceprefix@name @pinlist @model w=@w l=@l ng=@ng ad=@ad as=@as pd=@pd ps=@ps m=@m"}
T {N0[1:172]: 172 devices in parallel (IHP: XN0[1] ... XN0[172])} 200 40 0 0 0.25 0.25 {}
N 60 -300 420 -300 {lab=pad}
N 420 -300 420 -180 {lab=pad}
N 60 -150 380 -150 {lab=gate}
N 60 0 600 0 {lab=iovss}
N 420 -120 420 0 {lab=iovss}
C {sg13g2_pr/dantenna.sym} 250 -90 0 0 {name=D0 l=480n w=480n m=1 model=dantenna spiceprefix=X
format="@spiceprefix@name @pinlist @model l=@l w=@w m=@m"}
N 250 -120 250 -150 {lab=gate}
N 250 -60 250 -30 {lab=sub!}
C {lab_pin.sym} 250 -30 0 1 {name=l_13 lab=sub!}
C {sg13g2_pr/ptap1.sym} 560 -50 2 0 {name=R0 R=9.999 w=8.1000e-06 l=8.1000e-06 model=ptap1 spiceprefix=X
format="@spiceprefix@name @pinlist @model R=@R"}
N 560 -20 560 0 {lab=iovss}
N 420 -150 560 -150 {lab=sub!}
N 560 -150 560 -80 {lab=sub!}
N 560 -150 600 -150 {lab=sub!}
C {lab_pin.sym} 600 -150 0 1 {name=l_19 lab=sub!}
