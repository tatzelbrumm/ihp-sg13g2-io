v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
E {}
C {iopin.sym} 60 -400 0 0 {name=p_plus lab=plus}
C {iopin.sym} 60 -200 0 0 {name=p_pad lab=pad}
C {iopin.sym} 60 -120 0 0 {name=p_minus lab=minus}
C {iopin.sym} 600 -200 0 1 {name=p_core lab=core}
C {sg13g2_pr/rppd.sym} 200 -200 3 0 {name=R0 R=586.899 l=2u w=1u model=rppd body=sub! spiceprefix=X
format="@spiceprefix@name @pinlist @body @model R=@R l=@l w=@w"}
N 60 -200 170 -200 {lab=pad}
N 230 -200 600 -200 {lab=core}
C {sg13g2_pr/dpantenna.sym} 400 -260 0 0 {name=D0 l=4.98u w=640n m=1 model=dpantenna spiceprefix=X
format="@spiceprefix@name @pinlist @model l=@l w=@w m=@m"}
N 400 -230 400 -200 {lab=core}
N 60 -400 400 -400 {lab=plus}
N 400 -400 400 -290 {lab=plus}
C {sg13g2_pr/dantenna.sym} 480 -140 0 0 {name=D1 l=3.1u w=640n m=1 model=dantenna spiceprefix=X
format="@spiceprefix@name @pinlist @model l=@l w=@w m=@m"}
N 480 -170 480 -200 {lab=core}
N 480 -110 480 0 {lab=sub!}
C {sg13g2_pr/ptap1.sym} 300 -90 0 0 {name=R1 R=46.556 w=3.0050e-06 l=3.0050e-06 model=ptap1 spiceprefix=X
format="@spiceprefix@name @pinlist @model R=@R"}
N 60 -120 300 -120 {lab=minus}
N 300 -60 300 0 {lab=sub!}
N 300 0 560 0 {lab=sub!}
C {lab_pin.sym} 560 0 0 1 {name=l_sub!_560_0 lab=sub!}
