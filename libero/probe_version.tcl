# Query the running tool, not the executable's generic Windows file version.
set root [file dirname [file dirname [file normalize [info script]]]]
set output [file join $root build toolchain]
file mkdir $output
set receipt [open [file join $output libero_version.txt] w]
puts $receipt [get_libero_version]
puts $receipt [info nameofexecutable]
close $receipt
puts "LIBERO_RELEASE=[get_libero_release]"
puts "LIBERO_VERSION=[get_libero_version]"
