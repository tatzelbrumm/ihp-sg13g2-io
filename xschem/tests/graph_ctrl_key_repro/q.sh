#!/bin/bash
# q.sh '<tcl>' : runs tcl inside the running xschem, prints the result
cd "$(dirname "$0")"; : > out.txt; printf '%s\n' "$1" > cmd.tcl
for i in $(seq 50); do [ -e cmd.tcl ] || break; sleep 0.1; done; sleep 0.1; cat out.txt
