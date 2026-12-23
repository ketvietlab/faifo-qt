# Hover card on its first open

Captured from the real `faifo::HoverCard` at 2x with Qt offscreen, by a small program that
opens each card once in a new window. The texts are generic fixtures.

- `before-*.png`: the first card shows a scroll bar that hides "Click to open"; the second is
  taller than its content and runs out of the picture.
- `after-*.png`: both cards are exactly as high as their content.

`tst_chat` checks the layout: `hoverCardsLayOutTheirContent` and `openHoverCardsFollowNewContent`.
