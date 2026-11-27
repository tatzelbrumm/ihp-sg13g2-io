v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
E {}
C {iopin.sym} 60 -280 0 0 {name=p_guard lab=guard}
C {iopin.sym} 60 -200 0 0 {name=p_cathode lab=cathode}
C {iopin.sym} 60 -60 0 0 {name=p_anode lab=anode}
N 60 -200 400 -200 {lab=cathode}
C {sg13g2_pr/dpantenna.sym} 300 -140 0 0 {name=D1 l=27.78u w=1.26u m=1 model=dpantenna spiceprefix=X
format="@spiceprefix@name @pinlist @model l=@l w=@w m=@m"}
C {sg13g2_pr/dpantenna.sym} 400 -140 0 0 {name=D0 l=27.78u w=1.26u m=1 model=dpantenna spiceprefix=X
format="@spiceprefix@name @pinlist @model l=@l w=@w m=@m"}
N 300 -200 300 -170 {lab=cathode}
N 400 -200 400 -170 {lab=cathode}
N 300 -110 300 -60 {lab=anode}
N 400 -110 400 -60 {lab=anode}
N 60 -60 400 -60 {lab=anode}
C {sg13g2_pr/ptap1.sym} 560 -140 0 0 {name=R0 R=17.289 w=5.7900e-06 l=5.7900e-06 model=ptap1 spiceprefix=X
format="@spiceprefix@name @pinlist @model R=@R"}
N 60 -280 560 -280 {lab=guard}
N 560 -280 560 -170 {lab=guard}
N 560 -110 560 -80 {lab=sub!}
C {lab_pin.sym} 560 -80 0 1 {name=l_sub!_560_-80 lab=sub!}
