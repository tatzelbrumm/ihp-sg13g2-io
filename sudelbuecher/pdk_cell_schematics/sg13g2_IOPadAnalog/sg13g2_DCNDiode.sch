v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
E {}
C {iopin.sym} 60 -120 0 0 {name=p_anode lab=anode}
C {iopin.sym} 60 -200 0 0 {name=p_cathode lab=cathode}
C {iopin.sym} 60 -300 0 0 {name=p_guard lab=guard}
T {guard: not connected inside (IHP netlist)} 260 -315 0 0 0.3 0.3 {}
N 60 -200 400 -200 {lab=cathode}
C {sg13g2_pr/dantenna.sym} 300 -140 0 0 {name=D1 l=27.78u w=1.26u m=1 model=dantenna spiceprefix=X
format="@spiceprefix@name @pinlist @model l=@l w=@w m=@m"}
C {sg13g2_pr/dantenna.sym} 400 -140 0 0 {name=D0 l=27.78u w=1.26u m=1 model=dantenna spiceprefix=X
format="@spiceprefix@name @pinlist @model l=@l w=@w m=@m"}
N 300 -200 300 -170 {lab=cathode}
N 400 -200 400 -170 {lab=cathode}
N 300 -110 300 -20 {lab=sub!}
N 400 -110 400 -20 {lab=sub!}
N 200 -60 200 -20 {lab=sub!}
N 200 -20 480 -20 {lab=sub!}
C {lab_pin.sym} 480 -20 0 1 {name=l_sub!_480_-20 lab=sub!}
C {sg13g2_pr/ptap1.sym} 200 -90 0 0 {name=R0 R=5.191 w=1.1885e-05 l=1.1885e-05 model=ptap1 spiceprefix=X
format="@spiceprefix@name @pinlist @model R=@R"}
N 60 -120 200 -120 {lab=anode}
