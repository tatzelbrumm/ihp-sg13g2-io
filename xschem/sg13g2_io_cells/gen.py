#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Christoph Maier
# SPDX-License-Identifier: Apache-2.0
"""Writes xschem schematics and symbols of IHP sg13g2_IOPadAnalog and sg13g2_IOPadIOVdd and their subcells, drawn from
libs.ref/sg13g2_io/spice/sg13g2_io.spice (IHP-Open-PDK, iic-jku fork, df4c5054, port order of the 2026-05-19 IO
update). Device instances carry a format override so that xschem's netlist reproduces IHP's lines, including R= and
ad/as/pd/ps, which the sg13g2_pr symbols don't write. Cells reference each other as sg13g2_io_cells/<cell>.sym, so the
project xschemrc (which puts xschem/ on the library path) is enough.  usage: gen.py [outdir]"""
import os, sys
OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.dirname(os.path.abspath(__file__))
LIB = 'sg13g2_io_cells'
HDR = 'v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\n'
F_MOS = '@spiceprefix@name @pinlist @model w=@w l=@l ng=@ng ad=@ad as=@as pd=@pd ps=@ps m=@m'
F_RPPD = '@spiceprefix@name @pinlist @body @model R=@R l=@l w=@w'
F_PTAP = '@spiceprefix@name @pinlist @model R=@R'
F_DIO = '@spiceprefix@name @pinlist @model l=@l w=@w m=@m'

def num(v):
    for k, f in (('K', 1e3), ('k', 1e3), ('m', 1e-3)):
        if v.endswith(k): return float(v[:-1]) * f
    return float(v)

class Sheet:
    def __init__(s): s.l = []
    def wire(s, *pts, lab=''):
        for (x1, y1), (x2, y2) in zip(pts, pts[1:]):
            s.l.append(f'N {x1} {y1} {x2} {y2} {{lab={lab}}}')
    def port(s, n, x, y, flip=0):
        s.l.append(f'C {{iopin.sym}} {x} {y} 0 {flip} {{name=p_{n} lab={n}}}')
    def label(s, n, x, y, flip=1):
        s.l.append(f'C {{lab_pin.sym}} {x} {y} 0 {flip} {{name=l_{len(s.l)} lab={n}}}')
    def inst(s, sym, x, y, rot, flip, props):
        s.l.append(f'C {{{sym}}} {x} {y} {rot} {flip} {{{props}}}')
    def text(s, t, x, y, size=0.3):
        s.l.append(f'T {{{t}}} {x} {y} 0 0 {size} {size} {{}}')
    def mos(s, kind, name, x, y, w, l, ng, ad, as_, pd, ps, rot=0, flip=0):
        s.inst(f'sg13g2_pr/sg13_hv_{kind}.sym', x, y, rot, flip,
               f'name={name} w={w} l={l} ng={ng} m=1 ad={ad} as={as_} pd={pd} ps={ps} model=sg13_hv_{kind} '
               f'spiceprefix=X\nformat="{F_MOS}"')
    def rppd(s, name, x, y, rot, R, l, w, body):
        s.inst('sg13g2_pr/rppd.sym', x, y, rot, 0,
               f'name={name} R={R} l={l} w={w} model=rppd body={body} spiceprefix=X\nformat="{F_RPPD}"')
    def ptap(s, name, x, y, rot, R):
        # The ptap1 symbol displays R computed from w/l; IHP's netlist gives only R. w = l = a is the square tap
        # for which the PDK formula R = 1/(w*l/9.8e-10 + 2*(w+l)/9.8e-4) gives that R, so drawing and netlist agree.
        g = 1 / num(R); A, B = 1 / 9.8e-10, 4 / 9.8e-4
        a = (-B + (B * B + 4 * A * g) ** 0.5) / (2 * A)
        s.inst('sg13g2_pr/ptap1.sym', x, y, rot, 0, f'name={name} R={R} w={a:.4e} l={a:.4e} model=ptap1 spiceprefix=X'
               f'\nformat="{F_PTAP}"')
    def dio(s, kind, name, x, y, l, w):
        s.inst(f'sg13g2_pr/{kind}.sym', x, y, 0, 0, f'name={name} l={l} w={w} m=1 model={kind} spiceprefix=X\nformat="{F_DIO}"')
    def sub(s, cell, name, x, y):
        s.inst(f'{LIB}/{cell}.sym', x, y, 0, 0, f'name={name}')
    def save(s, cell):
        open(os.path.join(OUT, cell + '.sch'), 'w').write(HDR + '\n'.join(s.l) + '\n')

def symbol(cell, pins, title):
    """pins: list of (name, side[, offset along the edge]) in .subckt port order; side in top/bottom/left/right.
    Box 80x80, pins 20 out."""
    pos = {'top': (0, -60), 'bottom': (0, 60), 'left': (-60, 0), 'right': (60, 0)}
    lead = {'top': (0, -40), 'bottom': (0, 40), 'left': (-40, 0), 'right': (40, 0)}
    txt = {'top': (5, -58), 'bottom': (5, 42), 'left': (-58, -15), 'right': (42, -15)}
    L = ['v {xschem version=3.4.8RC file_version=1.3}', 'G {}',
         'K {type=subcircuit\nformat="@name @pinlist @symname"\ntemplate="name=x1"\n}', 'V {}', 'S {}', 'E {}',
         'L 4 -40 -40 40 -40 {}', 'L 4 40 -40 40 40 {}', 'L 4 40 40 -40 40 {}', 'L 4 -40 40 -40 -40 {}']
    for n, side, *o in pins:
        d = o[0] if o else 0
        dx, dy = (d, 0) if side in ('top', 'bottom') else (0, d)
        (x, y), (lx, ly) = (pos[side][0] + dx, pos[side][1] + dy), (lead[side][0] + dx, lead[side][1] + dy)
        L.append(f'L 7 {x} {y} {lx} {ly} {{}}')
        L.append(f'B 5 {x-2.5} {y-2.5} {x+2.5} {y+2.5} {{name={n} dir=inout}}')
        tx, ty = txt[side]
        L.append(f'T {{{n}}} {tx + dx} {ty + dy} 0 0 0.2 0.2 {{}}')
    L.append(f'T {{{title}}} -38 -12 0 0 0.2 0.2 {{}}')
    L.append('T {@name} -38 -35 0 0 0.2 0.2 {}')
    open(os.path.join(OUT, cell + '.sym'), 'w').write('\n'.join(L) + '\n')

# ======================= sg13g2_IOPadAnalog and its subcells =======================

# ---- sg13g2_DCNDiode anode cathode guard ----
s = Sheet()
s.port('anode', 60, -120); s.port('cathode', 60, -200); s.port('guard', 60, -300)
s.text('guard: not connected inside (IHP netlist)', 260, -315)
s.wire((60, -200), (400, -200), lab='cathode')
s.dio('dantenna', 'D1', 300, -140, '27.78u', '1.26u'); s.dio('dantenna', 'D0', 400, -140, '27.78u', '1.26u')
s.wire((300, -200), (300, -170), lab='cathode'); s.wire((400, -200), (400, -170), lab='cathode')
s.wire((300, -110), (300, -20), lab='sub!'); s.wire((400, -110), (400, -20), lab='sub!')
s.wire((200, -60), (200, -20), (480, -20), lab='sub!'); s.label('sub!', 480, -20)
s.ptap('R0', 200, -90, 0, '5.191'); s.wire((60, -120), (200, -120), lab='anode')
s.save('sg13g2_DCNDiode')
symbol('sg13g2_DCNDiode', [('anode', 'bottom'), ('cathode', 'top'), ('guard', 'right')], 'DCNDiode')

# ---- sg13g2_DCPDiode anode cathode guard ----
s = Sheet()
s.port('guard', 60, -280); s.port('cathode', 60, -200); s.port('anode', 60, -60)
s.wire((60, -200), (400, -200), lab='cathode')
s.dio('dpantenna', 'D1', 300, -140, '27.78u', '1.26u'); s.dio('dpantenna', 'D0', 400, -140, '27.78u', '1.26u')
s.wire((300, -200), (300, -170), lab='cathode'); s.wire((400, -200), (400, -170), lab='cathode')
s.wire((300, -110), (300, -60), lab='anode'); s.wire((400, -110), (400, -60), lab='anode')
s.wire((60, -60), (400, -60), lab='anode')
s.ptap('R0', 560, -140, 0, '17.289'); s.wire((60, -280), (560, -280), (560, -170), lab='guard')
s.wire((560, -110), (560, -80), lab='sub!'); s.label('sub!', 560, -80)
s.save('sg13g2_DCPDiode')
symbol('sg13g2_DCPDiode', [('anode', 'bottom'), ('cathode', 'top'), ('guard', 'right')], 'DCPDiode')

# ---- sg13g2_SecondaryProtection core minus pad plus ----
s = Sheet()
s.port('plus', 60, -400); s.port('pad', 60, -200); s.port('minus', 60, -120); s.port('core', 600, -200, flip=1)
s.rppd('R0', 200, -200, 3, '586.899', '2u', '1u', 'sub!')
s.wire((60, -200), (170, -200), lab='pad'); s.wire((230, -200), (600, -200), lab='core')
s.dio('dpantenna', 'D0', 400, -260, '4.98u', '640n')
s.wire((400, -230), (400, -200), lab='core'); s.wire((60, -400), (400, -400), (400, -290), lab='plus')
s.dio('dantenna', 'D1', 480, -140, '3.1u', '640n')
s.wire((480, -170), (480, -200), lab='core'); s.wire((480, -110), (480, 0), lab='sub!')
s.ptap('R1', 300, -90, 0, '46.556'); s.wire((60, -120), (300, -120), lab='minus')
s.wire((300, -60), (300, 0), (560, 0), lab='sub!'); s.label('sub!', 560, 0)
s.save('sg13g2_SecondaryProtection')
symbol('sg13g2_SecondaryProtection', [('core', 'right'), ('minus', 'bottom'), ('pad', 'left'), ('plus', 'top')],
       'SecProt')

# ---- sg13g2_Clamp_N20N0D iovss pad ----
s = Sheet()
s.port('pad', 60, -300); s.port('iovss', 60, 0)
s.mos('nmos', 'N0', 400, -150, '88.000u', '600.0n', 20, '1.672e-11', '1.804e-11', '9.56e-05', '0.000105')
s.wire((60, -300), (420, -300), (420, -180), lab='pad')
s.wire((60, 0), (600, 0), lab='iovss'); s.wire((420, -120), (420, 0), lab='iovss')
s.rppd('R0', 300, -90, 2, '1.959K', '3.54u', '500n', 'sub!')
s.wire((300, -120), (300, -150), (380, -150), lab='net2'); s.wire((300, -60), (300, 0), lab='iovss')
s.ptap('R1', 560, -50, 2, '11.438'); s.wire((560, -20), (560, 0), lab='iovss')
s.wire((420, -150), (560, -150), (560, -80), lab='sub!'); s.wire((560, -150), (600, -150), lab='sub!')
s.label('sub!', 600, -150)
s.save('sg13g2_Clamp_N20N0D')
symbol('sg13g2_Clamp_N20N0D', [('iovss', 'bottom'), ('pad', 'top')], 'Clamp_N')

# ---- sg13g2_Clamp_P20N0D iovdd iovss pad ----
s = Sheet()
s.port('iovdd', 60, -400); s.port('pad', 60, -100); s.port('iovss', 60, 0)
s.wire((60, -400), (560, -400), lab='iovdd')
for n, x in (('P1', 300), ('P0', 500)):
    s.mos('pmos', n, x, -300, '133.2u', '600.0n', 20, '2.531e-11', '2.731e-11', '0.0001408', '0.0001547')
    s.wire((x + 20, -400), (x + 20, -330), lab='iovdd')
    s.wire((x + 20, -300), (x + 60, -300), (x + 60, -400), lab='iovdd')
    s.wire((x + 20, -270), (x + 20, -100), lab='pad')
    s.wire((x - 20, -300), (x - 20, -220), lab='net2')
s.wire((180, -220), (480, -220), lab='net2')
s.wire((60, -100), (520, -100), lab='pad')
s.rppd('R0', 180, -300, 2, '6.768K', '12.9u', '500n', 'iovdd')
s.wire((180, -330), (180, -400), lab='iovdd'); s.wire((180, -270), (180, -220), lab='net2')
s.ptap('R1', 300, 30, 0, '9.826'); s.wire((60, 0), (300, 0), lab='iovss')
s.wire((300, 60), (300, 90), lab='sub!'); s.label('sub!', 300, 90)
s.save('sg13g2_Clamp_P20N0D')
symbol('sg13g2_Clamp_P20N0D', [('iovdd', 'top'), ('iovss', 'right'), ('pad', 'bottom')], 'Clamp_P')

# ---- sg13g2_IOPadAnalog pad padres vdd vss iovdd iovss ----
s = Sheet()
s.port('vdd', 60, -500); s.port('iovdd', 60, -400); s.port('pad', 60, -200); s.port('iovss', 60, 0)
s.port('vss', 60, 100); s.port('padres', 1180, -200, flip=1)
s.text('vdd: port only, not connected inside (IHP netlist)', 200, -515)
s.wire((60, -400), (1040, -400), lab='iovdd'); s.wire((60, 0), (1040, 0), lab='iovss')
s.wire((60, -200), (980, -200), lab='pad')
s.sub('sg13g2_Clamp_P20N0D', 'XI0', 200, -260); s.wire((200, -320), (200, -400), lab='iovdd')
s.wire((260, -260), (290, -260), lab='iovss'); s.label('iovss', 290, -260)
s.sub('sg13g2_DCPDiode', 'XI2', 440, -260); s.wire((440, -320), (440, -400), lab='iovdd')
s.wire((500, -260), (530, -260), lab='iovss'); s.label('iovss', 530, -260)
s.sub('sg13g2_Clamp_N20N0D', 'XI4', 640, -140); s.wire((640, -80), (640, 0), lab='iovss')
s.sub('sg13g2_DCNDiode', 'XI5', 820, -140); s.wire((820, -80), (820, 0), lab='iovss')
s.wire((880, -140), (910, -140), lab='iovdd'); s.label('iovdd', 910, -140)
s.sub('sg13g2_SecondaryProtection', 'XI3', 1040, -200)
s.wire((1100, -200), (1180, -200), lab='padres')
s.wire((1040, -260), (1040, -400), lab='iovdd'); s.wire((1040, -140), (1040, 0), lab='iovss')
s.ptap('R0', 200, 130, 0, '22.579'); s.wire((60, 100), (200, 100), lab='vss')
s.ptap('R1', 300, 30, 0, '214.8m')
s.wire((200, 160), (200, 180), (340, 180), lab='sub!'); s.wire((300, 60), (300, 180), lab='sub!')
s.label('sub!', 340, 180)
s.save('sg13g2_IOPadAnalog')
symbol('sg13g2_IOPadAnalog', [('pad', 'left'), ('padres', 'right'), ('vdd', 'top', -20),
                              ('vss', 'bottom', -20), ('iovdd', 'top', 20), ('iovss', 'bottom', 20)], 'IOPadAnalog')

# ======================= sg13g2_IOPadIOVdd (RC-triggered clamp) and its subcells =======================

# ---- sg13g2_Clamp_N43N43D4R gate iovss pad: 172 x sg13_hv_nmos 4.4u/0.6u in parallel (one vector instance) ----
s = Sheet()
s.port('pad', 60, -300); s.port('gate', 60, -150); s.port('iovss', 60, 0)
s.mos('nmos', 'N0[1:172]', 400, -150, '4.4u', '600.0n', 1, '1.496e-12', '1.496e-12', '9.48e-06', '9.48e-06')
s.text('N0[1:172]: 172 devices in parallel (IHP: XN0[1] ... XN0[172])', 200, 40, 0.25)
s.wire((60, -300), (420, -300), (420, -180), lab='pad')
s.wire((60, -150), (380, -150), lab='gate')
s.wire((60, 0), (600, 0), lab='iovss'); s.wire((420, -120), (420, 0), lab='iovss')
s.dio('dantenna', 'D0', 250, -90, '480n', '480n')
s.wire((250, -120), (250, -150), lab='gate'); s.wire((250, -60), (250, -30), lab='sub!'); s.label('sub!', 250, -30)
s.ptap('R0', 560, -50, 2, '9.999'); s.wire((560, -20), (560, 0), lab='iovss')
s.wire((420, -150), (560, -150), (560, -80), lab='sub!'); s.wire((560, -150), (600, -150), lab='sub!')
s.label('sub!', 600, -150)
s.save('sg13g2_Clamp_N43N43D4R')
symbol('sg13g2_Clamp_N43N43D4R', [('gate', 'left'), ('iovss', 'bottom'), ('pad', 'top')], 'Clamp_N43')

# ---- sg13g2_RCClampResistor pin1 pin2: 26 x rppd 5.239k (20u/1u) in series, as a meander ----
s = Sheet()
s.port('pin1', 60, -300); s.port('pin2', 60, -60)
P = 160                                  # pitch
xs = [200 + P * k for k in range(13)]   # row 1 left to right: R0..R12 (rot 3: P left, M right)
for k, x in enumerate(xs):
    s.rppd(f'R{k}', x, -300, 3, '5.239K', '20u', '1u', 'sub!')
    s.wire((x + 30, -300), (x + P - 30, -300) if k < 12 else (x + 80, -300))
s.wire((60, -300), (170, -300), lab='pin1')
xe = xs[-1] + 80
s.wire((xe, -300), (xe, -60))
for k, x in enumerate(reversed(xs)):     # row 2 right to left: R13..R25 (rot 1: P right, M left)
    s.rppd(f'R{13 + k}', x, -60, 1, '5.239K', '20u', '1u', 'sub!')
    s.wire((x + 30, -60), (x + P - 30, -60) if k else (xe, -60))
s.wire((60, -60), (170, -60), lab='pin2')
s.text('26 x rppd 5.239k in series, pin1 = R0 ... R25 = pin2; bodies on sub!', 200, -440, 0.3)
s.save('sg13g2_RCClampResistor')
symbol('sg13g2_RCClampResistor', [('pin1', 'top'), ('pin2', 'bottom')], 'RC_R')

# ---- sg13g2_RCClampInverter out in iovss supply ----
s = Sheet()
s.port('supply', 60, -400); s.port('in', 60, -250); s.port('iovss', 60, 0); s.port('out', 900, -225, flip=1)
s.wire((60, -400), (520, -400), lab='supply'); s.wire((60, 0), (800, 0), lab='iovss')
s.mos('pmos', 'P0', 500, -300, '350.000u', '500.0n', 50, '6.65e-11', '6.86e-11', '0.000369', '0.0003836')
s.wire((520, -400), (520, -330), lab='supply'); s.wire((520, -300), (540, -300), (540, -370), (520, -370), lab='supply')
s.mos('nmos', 'N3', 500, -150, '54.000u', '500.0n', 6, '1.026e-11', '1.296e-11', '5.628e-05', '7.488e-05')
s.mos('nmos', 'N2', 700, -150, '54.000u', '500.0n', 6, '1.026e-11', '1.296e-11', '5.628e-05', '7.488e-05')
s.wire((520, -270), (520, -180), lab='out'); s.wire((520, -225), (900, -225), lab='out')
s.wire((720, -180), (720, -225), lab='out')
s.wire((520, -120), (520, 0), lab='iovss'); s.wire((720, -120), (720, 0), lab='iovss')
s.wire((520, -150), (540, -150), (540, -90), lab='sub!'); s.label('sub!', 540, -90)
s.wire((720, -150), (740, -150), (740, -60), lab='sub!'); s.label('sub!', 740, -60)
s.wire((480, -300), (440, -300), (440, -60), lab='in'); s.wire((440, -150), (480, -150), lab='in')
s.wire((440, -60), (650, -60), (650, -150), (680, -150), lab='in')
s.wire((60, -250), (440, -250), lab='in')
for n, x in (('N1', 160), ('N0', 300)):  # MOS capacitors: gate on in, drain and source on iovss
    s.mos('nmos', n, x, -150, '63.000u', '9.5u', 7, '1.332e-11', '1.332e-11', '7.496e-05', '7.496e-05')
    s.wire((x - 20, -150), (x - 20, -250), lab='in')
    s.wire((x + 20, -180), (x + 20, -210), lab='iovss'); s.label('iovss', x + 20, -210)
    s.wire((x + 20, -120), (x + 20, 0), lab='iovss')
    s.wire((x + 20, -150), (x + 40, -150), (x + 40, -60), lab='sub!'); s.label('sub!', x + 40, -60)
s.text('N0, N1: MOS capacitors (gate on in)', 100, -470, 0.25)
s.ptap('R0', 800, 30, 0, '9.59'); s.wire((800, 60), (800, 90), lab='sub!'); s.label('sub!', 800, 90)
s.save('sg13g2_RCClampInverter')
symbol('sg13g2_RCClampInverter', [('out', 'right'), ('in', 'left'), ('iovss', 'bottom'), ('supply', 'top')], 'RC_Inv')

# ---- sg13g2_IOPadIOVdd vdd vss iovdd iovss ----
s = Sheet()
s.port('vdd', 60, -500); s.port('iovdd', 60, -400); s.port('iovss', 60, 0); s.port('vss', 60, 100)
s.text('vdd: port only, not connected inside (IHP netlist)', 200, -515)
s.wire((60, -400), (640, -400), lab='iovdd'); s.wire((60, 0), (640, 0), lab='iovss')
s.sub('sg13g2_RCClampResistor', 'XI3', 200, -260); s.wire((200, -320), (200, -400), lab='iovdd')
s.wire((200, -200), (340, -200), lab='net1')
s.sub('sg13g2_RCClampInverter', 'XI2', 400, -200)
s.wire((400, -260), (400, -400), lab='iovdd'); s.wire((400, -140), (400, 0), lab='iovss')
s.wire((460, -200), (580, -200), lab='net4')
s.sub('sg13g2_Clamp_N43N43D4R', 'XI1', 640, -200)
s.wire((640, -260), (640, -400), lab='iovdd'); s.wire((640, -140), (640, 0), lab='iovss')
s.ptap('R0', 200, 130, 0, '22.472'); s.wire((60, 100), (200, 100), lab='vss')
s.ptap('R1', 300, 30, 0, '453.388m')
s.wire((200, 160), (200, 180), (340, 180), lab='sub!'); s.wire((300, 60), (300, 180), lab='sub!')
s.label('sub!', 340, 180)
s.save('sg13g2_IOPadIOVdd')
symbol('sg13g2_IOPadIOVdd', [('vdd', 'top', -20), ('vss', 'bottom', -20), ('iovdd', 'top', 20),
                             ('iovss', 'bottom', 20)], 'IOPadIOVdd')
