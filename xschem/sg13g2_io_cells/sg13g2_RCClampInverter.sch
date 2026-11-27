v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
E {}
C {iopin.sym} 60 -400 0 0 {name=p_supply lab=supply}
C {iopin.sym} 60 -250 0 0 {name=p_in lab=in}
C {iopin.sym} 60 0 0 0 {name=p_iovss lab=iovss}
C {iopin.sym} 900 -225 0 1 {name=p_out lab=out}
N 60 -400 520 -400 {lab=supply}
N 60 0 800 0 {lab=iovss}
C {sg13g2_pr/sg13_hv_pmos.sym} 500 -300 0 0 {name=P0 w=350.000u l=500.0n ng=50 m=1 ad=6.65e-11 as=6.86e-11 pd=0.000369 ps=0.0003836 model=sg13_hv_pmos spiceprefix=X
format="@spiceprefix@name @pinlist @model w=@w l=@l ng=@ng ad=@ad as=@as pd=@pd ps=@ps m=@m"}
N 520 -400 520 -330 {lab=supply}
N 520 -300 540 -300 {lab=supply}
N 540 -300 540 -370 {lab=supply}
N 540 -370 520 -370 {lab=supply}
C {sg13g2_pr/sg13_hv_nmos.sym} 500 -150 0 0 {name=N3 w=54.000u l=500.0n ng=6 m=1 ad=1.026e-11 as=1.296e-11 pd=5.628e-05 ps=7.488e-05 model=sg13_hv_nmos spiceprefix=X
format="@spiceprefix@name @pinlist @model w=@w l=@l ng=@ng ad=@ad as=@as pd=@pd ps=@ps m=@m"}
C {sg13g2_pr/sg13_hv_nmos.sym} 700 -150 0 0 {name=N2 w=54.000u l=500.0n ng=6 m=1 ad=1.026e-11 as=1.296e-11 pd=5.628e-05 ps=7.488e-05 model=sg13_hv_nmos spiceprefix=X
format="@spiceprefix@name @pinlist @model w=@w l=@l ng=@ng ad=@ad as=@as pd=@pd ps=@ps m=@m"}
N 520 -270 520 -180 {lab=out}
N 520 -225 900 -225 {lab=out}
N 720 -180 720 -225 {lab=out}
N 520 -120 520 0 {lab=iovss}
N 720 -120 720 0 {lab=iovss}
N 520 -150 540 -150 {lab=sub!}
N 540 -150 540 -90 {lab=sub!}
C {lab_pin.sym} 540 -90 0 1 {name=l_20 lab=sub!}
N 720 -150 740 -150 {lab=sub!}
N 740 -150 740 -60 {lab=sub!}
C {lab_pin.sym} 740 -60 0 1 {name=l_23 lab=sub!}
N 480 -300 440 -300 {lab=in}
N 440 -300 440 -60 {lab=in}
N 440 -150 480 -150 {lab=in}
N 440 -60 650 -60 {lab=in}
N 650 -60 650 -150 {lab=in}
N 650 -150 680 -150 {lab=in}
N 60 -250 440 -250 {lab=in}
C {sg13g2_pr/sg13_hv_nmos.sym} 160 -150 0 0 {name=N1 w=63.000u l=9.5u ng=7 m=1 ad=1.332e-11 as=1.332e-11 pd=7.496e-05 ps=7.496e-05 model=sg13_hv_nmos spiceprefix=X
format="@spiceprefix@name @pinlist @model w=@w l=@l ng=@ng ad=@ad as=@as pd=@pd ps=@ps m=@m"}
N 140 -150 140 -250 {lab=in}
N 180 -180 180 -210 {lab=iovss}
C {lab_pin.sym} 180 -210 0 1 {name=l_34 lab=iovss}
N 180 -120 180 0 {lab=iovss}
N 180 -150 200 -150 {lab=sub!}
N 200 -150 200 -60 {lab=sub!}
C {lab_pin.sym} 200 -60 0 1 {name=l_38 lab=sub!}
C {sg13g2_pr/sg13_hv_nmos.sym} 300 -150 0 0 {name=N0 w=63.000u l=9.5u ng=7 m=1 ad=1.332e-11 as=1.332e-11 pd=7.496e-05 ps=7.496e-05 model=sg13_hv_nmos spiceprefix=X
format="@spiceprefix@name @pinlist @model w=@w l=@l ng=@ng ad=@ad as=@as pd=@pd ps=@ps m=@m"}
N 280 -150 280 -250 {lab=in}
N 320 -180 320 -210 {lab=iovss}
C {lab_pin.sym} 320 -210 0 1 {name=l_42 lab=iovss}
N 320 -120 320 0 {lab=iovss}
N 320 -150 340 -150 {lab=sub!}
N 340 -150 340 -60 {lab=sub!}
C {lab_pin.sym} 340 -60 0 1 {name=l_46 lab=sub!}
T {N0, N1: MOS capacitors (gate on in)} 100 -470 0 0 0.25 0.25 {}
C {sg13g2_pr/ptap1.sym} 800 30 0 0 {name=R0 R=9.59 w=8.3048e-06 l=8.3048e-06 model=ptap1 spiceprefix=X
format="@spiceprefix@name @pinlist @model R=@R"}
N 800 60 800 90 {lab=sub!}
C {lab_pin.sym} 800 90 0 1 {name=l_50 lab=sub!}
