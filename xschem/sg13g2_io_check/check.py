#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Christoph Maier
# SPDX-License-Identifier: Apache-2.0
"""Compares xschem netlists of IHP's sg13g2_io schematics (libs.ref/sg13g2_io/sch/xschem, PDK of IIC-OSIC-TOOLS
2026.11) with IHP's netlist libs.ref/sg13g2_io/spice/sg13g2_io.spice, cell by cell and device by device: port order,
model, terminals (ports by name, internal nets through a one-to-one map), parameters by value (m=1 is the default and
may be absent). Netlist a pad with  xschem -n -s -q -x --tcl 'set top_is_subckt 1' -o <dir> <pad>.sch
usage: check.py <sg13g2_io.spice> <xschem netlist> [<xschem netlist> ...] ; exit 1 on a difference"""Compares xschem's netlist of these sheets with IHP's sg13g2_io.spice, subcircuit by subcircuit and device by
device: port order, model, terminals (ports by name, internal nets through a one-to-one map), parameters by value
(m=1 is the default and may be absent). usage: check.py <sg13g2_io.spice> <xschem netlist> [<xschem netlist> ...] ; exit 1 on a difference"""Compares xschem netlists of IHP's sg13g2_io schematics (libs.ref/sg13g2_io/sch/xschem, PDK of IIC-OSIC-TOOLS
2026.11) with IHP's netlist libs.ref/sg13g2_io/spice/sg13g2_io.spice, cell by cell and device by device: port order,
model, terminals (ports by name, internal nets through a one-to-one map), parameters by value (m=1 is the default and
may be absent). Netlist a pad with  xschem -n -s -q -x --tcl 'set top_is_subckt 1' -o <dir> <pad>.sch
usage: check.py <sg13g2_io.spice> <xschem netlist> [<xschem netlist> ...] ; exit 1 on a difference"""
import re, sys
CELLS = ['sg13g2_IOPadAnalog', 'sg13g2_Clamp_P20N0D', 'sg13g2_Clamp_N20N0D', 'sg13g2_DCNDiode', 'sg13g2_DCPDiode',
         'sg13g2_SecondaryProtection', 'sg13g2_IOPadIOVdd', 'sg13g2_Clamp_N43N43D4R', 'sg13g2_RCClampResistor',
         'sg13g2_RCClampInverter']
SUF = {'f': 1e-15, 'p': 1e-12, 'n': 1e-9, 'u': 1e-6, 'm': 1e-3, 'k': 1e3, 'meg': 1e6, 'g': 1e9}

def num(v):
    m = re.fullmatch(r'([-+]?[\d.]+(?:e[-+]?\d+)?)(meg|[fpnumkg])?', v.lower())
    return float(m.group(1)) * SUF.get(m.group(2), 1) if m else v

def parse(path):
    cells, cur = {}, None
    for line in open(path):
        t = line.split()
        if not t or t[0].startswith('*'): continue
        if t[0].lower() == '.subckt': cur = t[1]; cells[cur] = {'ports': t[2:], 'dev': {}}
        elif t[0].lower() == '.ends': cur = None
        elif cur and t[0][0] in 'Xx':
            pos = [w for w in t[1:] if '=' not in w]
            par = {k.lower(): num(v) for k, v in (w.split('=', 1) for w in t[1:] if '=' in w)}
            if par.get('m') == 1: del par['m']
            cells[cur]['dev'][t[0]] = (pos[-1], pos[:-1], par)
    return cells

src, sch = parse(sys.argv[1]), {}
for f in sys.argv[2:]: sch.update(parse(f))
bad = 0
for c in CELLS:
    a, b = src.get(c), sch.get(c)
    if not a or not b: print(f'{c}: missing in', 'source' if not a else 'xschem'); bad += 1; continue
    if a['ports'] != b['ports']: print(f'{c}: ports {a["ports"]} != {b["ports"]}'); bad += 1
    if set(a['dev']) != set(b['dev']):
        print(f'{c}: devices only in source {set(a["dev"]) - set(b["dev"])}, only in xschem {set(b["dev"]) - set(a["dev"])}')
        bad += 1
    fwd, rev = {}, {}
    for n in sorted(set(a['dev']) & set(b['dev'])):
        (ma, na, pa), (mb, nb, pb) = a['dev'][n], b['dev'][n]
        if ma != mb: print(f'{c} {n}: model {ma} != {mb}'); bad += 1
        if len(na) != len(nb): print(f'{c} {n}: {len(na)} terminals != {len(nb)}'); bad += 1; continue
        for x, y in zip(na, nb):
            glob = x in a['ports'] or x.endswith('!') or y in b['ports'] or y.endswith('!')
            if glob and x != y: print(f'{c} {n}: terminal {x} != {y}'); bad += 1
            if not glob and (fwd.setdefault(x, y) != y or rev.setdefault(y, x) != x):
                print(f'{c} {n}: internal net {x} -> {y} not one-to-one'); bad += 1
        if pa.keys() != pb.keys() or any(
                (abs(pa[k] - pb[k]) > 1e-9 * abs(pa[k])) if isinstance(pa[k], float) else pa[k] != pb[k] for k in pa):
            print(f'{c} {n}: params {pa} != {pb}'); bad += 1
    print(f'{c}: {len(a["dev"])} devices, ports {" ".join(a["ports"])}, internal nets {fwd or "-"}')
print('PASS' if not bad else f'FAIL ({bad} differences)')
sys.exit(1 if bad else 0)
