// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   D E C K   S E R V I C E                                                │
// │   edge drops · where a dragged piece would land                          │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯

pragma Singleton

import QtQuick
import Quickshell

// Which screen edge a dragged widget or tray tile would land on.
//
// The desktop sets `receiving` while something is dragged and the spectrum on
// that edge reads it back to light itself. `edgeAt` is the shared test for
// whether a point is against an edge at all, since the grid runs on under a
// dock's band and a square there is not an edge.
Singleton {
    id: root

    // Distance from an edge that still counts as a drop onto it.
    readonly property int reach: 72

    // The edge a point is against, or "". Sides take precedence in corners.
    function edgeAt(x: real, y: real, width: real, height: real): string {
        if (x <= root.reach)
            return "left"
        if (x >= width - root.reach)
            return "right"
        if (y >= height - root.reach)
            return "bottom"
        return ""
    }

    // Edge that would receive the widget or tray tile currently being dragged
    // from the desktop, or "", and the screen that edge is on.
    property string receiving: ""
    property string receivingScreen: ""
}
