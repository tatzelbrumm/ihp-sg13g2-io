# polls for cmd.tcl, sources it, writes results; lets an outside script drive and query xschem
proc poll {} {
  if {[file exists cmd.tcl]} {
    set f [open out.txt a]
    if {[catch {source cmd.tcl} r]} { puts $f "ERR $r" } else { puts $f $r }
    close $f; file delete cmd.tcl
  }
  after 200 poll
}
after 500 poll
