#!/bin/bash
# SPDX-FileCopyrightText: 2026 Christoph Maier
# SPDX-License-Identifier: Apache-2.0
#
# Drives xschem's graph commands with xdotool under Xvfb and reads the graph's x1/x2/y1/y2 back after each gesture.
# Needs: xschem, ngspice, Xvfb, xdotool. Runs in a temporary copy of this directory; touches no xschem install.
#   ./repro.sh stock      xschem defaults (graph_use_ctrl_key 0)
#   ./repro.sh iic        emulates IIC-OSIC-TOOLS 2026.10: a project xschemrc appends
#                         `set graph_use_ctrl_key 1` to postinit_commands, as its system-wide xschemrc does
#   ./repro.sh override   as iic, then the user's own `append postinit_commands { set graph_use_ctrl_key 0 }`
#   ./repro.sh userfix    only the user's own line, for an install whose system-wide xschemrc already sets 1
#                         (run it inside the IIC-OSIC-TOOLS 2026.10 container: `stock` shows 1 there, `userfix` 0)
# Screen positions (plot area x=600, left of the Y axis x=100) assume the 1280x900 Xvfb screen and the zoom_full view.
set -e
MODE=${1:-stock}
SRC=$(cd "$(dirname "$0")" && pwd)
W=$(mktemp -d); cp "$SRC"/{rc.spice,g.sch,drv.tcl,q.sh} "$W"/; cd "$W"
export HOME=$W/home DISPLAY=:${XDISP:-99}; mkdir -p "$HOME"
case $MODE in
  stock)    : ;;
  iic)      echo 'append postinit_commands { set graph_use_ctrl_key 1 }' > xschemrc ;;
  override) printf '%s\n' 'append postinit_commands { set graph_use_ctrl_key 1 }' \
                          'append postinit_commands { set graph_use_ctrl_key 0 }' > xschemrc ;;
  userfix)  echo 'append postinit_commands { set graph_use_ctrl_key 0 }' > xschemrc ;;
  *) echo "usage: $0 stock|iic|override|userfix" >&2; exit 1 ;;
esac
ngspice -b rc.spice > ng.log 2>&1
Xvfb $DISPLAY -screen 0 1280x900x24 > /dev/null 2>&1 & XPID=$!; sleep 1
xschem --script drv.tcl g.sch > xs.log 2>&1 & SPID=$!; sleep 4
trap 'kill $SPID $XPID 2>/dev/null; rm -rf "$W"' EXIT
R='list x1 [xschem getprop rect 2 0 x1] x2 [xschem getprop rect 2 0 x2] y1 [xschem getprop rect 2 0 y1] y2 [xschem getprop rect 2 0 y2]'
mv_() { xdotool mousemove $1 $2; sleep 0.2; xdotool mousemove $(( $1 + 3 )) $(( $2 + 2 )); sleep 0.3; }
show() { printf '%-36s %s\n' "$1" "$(./q.sh "$R")"; }
rdrag() { # rdrag <ctrl|plain> x0 y0 x1 y1 : right-button drag
  mv_ $2 $3; [ $1 = ctrl ] && xdotool keydown ctrl; sleep 0.1; xdotool mousedown 3
  for k in 1 2 3 4 5 6 7 8 9 10; do xdotool mousemove $(( $2 + ($4-$2)*k/10 )) $(( $3 + ($5-$3)*k/10 )); sleep 0.05; done
  xdotool mouseup 3; sleep 0.1; [ $1 = ctrl ] && xdotool keyup ctrl; sleep 0.5; }
reset() { ./q.sh 'foreach {k v} {x1 0 x2 2e-07 y1 3.5 y2 18} {xschem setprop rect 2 0 $k $v fast}; xschem redraw; return ok' > /dev/null; }
./q.sh 'xschem raw_read rc.raw tran; xschem zoom_full; return ok' > /dev/null
echo "mode=$MODE  graph_use_ctrl_key=$(./q.sh 'set ::graph_use_ctrl_key')  xschem=$(xschem --version 2>&1 | head -1)"
show "start"
mv_ 600 500; xdotool key f;      sleep 0.5; show "f, plot area"
mv_ 100 500; xdotool key f;      sleep 0.5; show "f, left of Y axis"
mv_ 600 500; xdotool key Up;     sleep 0.5; show "Up, plot area"
reset
mv_ 600 500; xdotool key ctrl+f; sleep 0.5; show "Ctrl+f, plot area"
mv_ 100 500; xdotool key ctrl+f; sleep 0.5; show "Ctrl+f, left of Y axis"
mv_ 600 500; xdotool key ctrl+Up; sleep 0.5; show "Ctrl+Up, plot area"
mv_ 600 500; xdotool key ctrl+f; sleep 0.5
rdrag plain 100 400 100 600;               show "right-drag, left of Y axis"
rdrag plain 400 500 550 500;               show "right-drag, plot area"
mv_ 600 500; xdotool key ctrl+f; mv_ 100 500; xdotool key ctrl+f; mv_ 600 500; xdotool key f; mv_ 100 500; xdotool key f; sleep 0.5
rdrag ctrl 100 400 100 600;                show "Ctrl+right-drag, left of Y axis"
rdrag ctrl 400 500 550 500;                show "Ctrl+right-drag, plot area"
