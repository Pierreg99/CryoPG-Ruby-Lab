package require Tk
set ruby [lindex $argv 0]
set bridge [lindex $argv 1]
set mode [lindex $argv 2]
set commands {}
array set modules {}
foreach spec [lrange $argv 3 end] {
  set fields [split $spec "|"]
  set key [lindex $fields 0]
  lappend commands $key
  set modules($key) [lrange $fields 1 end]
}
set chosen [lindex $commands 0]
wm title . "CryoPG Ruby Software Studio"
wm geometry . 1020x740
ttk::style theme use clam
ttk::frame .main -padding 16
pack .main -fill both -expand 1
ttk::label .main.title -text "CRYOPG | RUBY SOFTWARE STUDIO" -font {TkDefaultFont 17 bold}
pack .main.title -anchor w -pady 8
ttk::label .main.subtitle -text "50 local programs | SQLite + JSON | Ruby engine"
pack .main.subtitle -anchor w
ttk::combobox .main.command -state readonly -values $commands -textvariable chosen
pack .main.command -fill x -pady 8
bind .main.command <<ComboboxSelected>> {refresh_module}
for {set i 1} {$i <= 3} {incr i} {
  ttk::label .main.l$i -text "Argument $i (see command reference)"
  pack .main.l$i -anchor w
  text .main.arg$i -height 3 -wrap word
  pack .main.arg$i -fill x -pady 3
}
proc refresh_module {} {
  global chosen modules
  set meta $modules($chosen)
  .main.title configure -text "CRYOPG | [lindex $meta 0]"
  for {set i 1} {$i <= 3} {incr i} {
    set label [lindex $meta $i]
    .main.arg$i configure -state normal
    .main.arg$i delete 1.0 end
    .main.l$i configure -text $label
    if {$label eq ""} {
      .main.arg$i configure -state disabled
      .main.l$i configure -text "Not used"
    }
  }
}
proc run_command {} {
  global chosen ruby bridge
  lassign [split $chosen ":"] tool action
  set args {}
  for {set i 1} {$i <= 3} {incr i} {
    if {[.main.arg$i cget -state] eq "normal"} {lappend args [.main.arg$i get 1.0 end-1c]}
  }
  while {[llength $args] > 0 && [lindex $args end] eq ""} {
    set args [lrange $args 0 end-1]
  }
  set encoded {}
  foreach arg $args {
    lappend encoded [binary encode base64 -maxlen 0 [encoding convertto utf-8 $arg]]
  }
  # User inputs are sent exclusively through stdin; never interpreted as Tcl exec redirections.
  set payload [join $encoded "\n"]
  set rc [catch {exec -- $ruby $bridge $tool $action << $payload} result]
  .main.output configure -state normal
  .main.output delete 1.0 end
  .main.output insert end $result
  .main.output configure -state disabled
  return $rc
}
ttk::button .main.run -text "Run Ruby program" -command run_command
pack .main.run -fill x -pady 8
text .main.output -height 12 -wrap word -state disabled
pack .main.output -fill both -expand 1
ttk::label .main.footer -text "Local data only. CLI help: ruby exe/cryo-software help"
pack .main.footer -anchor w -pady 6
refresh_module
if {$mode eq "smoke"} {
  update idletasks
  set chosen "textstats:count"
  refresh_module
  .main.arg1 insert end "one two"
  if {[run_command] != 0 || ![string match {*"words": 2*} [.main.output get 1.0 end-1c]]} {
    puts stderr "Desktop smoke failed"
    exit 1
  }
  puts "Desktop Tk widget and Ruby bridge smoke passed"
  exit 0
}
