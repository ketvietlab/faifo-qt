# Dialog and toast above a native child on X11

Pictures of the screen, taken outside the program. The window holds a native child window
(blue) as a chat view or web view does, and has just opened a `faifo::Dialog` or a
`faifo::Toast`. `x11` is Xvfb with KWin and no compositing; `xwayland` is a KWin Wayland session.

- `before-*.png`: nothing shows, although the overlay is open and mapped.
- `after-*.png`: the overlay shows, with the native child behind it.

`tst_x11_overlays` checks the same on Xvfb.
