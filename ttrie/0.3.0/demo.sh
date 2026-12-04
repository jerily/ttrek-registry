#!/bin/sh
set -eu
for tcl_shell in "$PROJECT_INSTALL_DIR/bin/tclsh" "$PROJECT_INSTALL_DIR"/bin/tclsh9.* "$PROJECT_INSTALL_DIR/bin/tclsh8.6"; do
    if [ -x "$tcl_shell" ]; then break; fi
done
if [ ! -x "$tcl_shell" ]; then
    echo "No Tcl shell found in $PROJECT_INSTALL_DIR/bin" >&2
    exit 1
fi
exec "$tcl_shell" <<'TCL'
try {
    lappend auto_path [file join $::env(PROJECT_INSTALL_DIR) lib]
    package require ttrie 0.3.0

    set trie [::ttrie::create_counted names {tcl tcl tclx tk}]
    try {
        puts "Exact lookup for tcl: [$trie contains tcl]"
        puts "Exact search: [$trie search tcl 0]"
        $trie insert tjson
        puts "Occurrences of tcl: [$trie count tcl]"
        $trie rename tcl tjson
        $trie remove tjson
        puts "After rename and removal: tcl=[$trie count tcl], tjson=[$trie count tjson]"
        puts "Within one edit of tcl: [$trie search tcl 1]"
        if {[package vsatisfies [info patchlevel] 9]} {
            $trie insert café
            puts "Within one code point of cafe: [$trie search cafe 1 -unit codepoint]"
        }
        puts "Within two edits of tcl (distance, then name):"
        foreach match [$trie search tcl 2] {
            puts "  [dict get $match name]: distance [dict get $match distance]"
        }
        puts "Missing key: [$trie contains missing]"
        # Persist these bytes with a binary channel during the application build.
        set bytes [$trie serialize]
        set restored [::ttrie::load restored $bytes]
        try {
            puts "Snapshot search: [$restored search tcl]"
        } finally {
            $restored destroy
        }
    } finally {
        $trie destroy
    }
} on error {message options} {
    puts stderr $message
    exit 1
}
TCL
