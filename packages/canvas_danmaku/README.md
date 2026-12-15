# canvas_danmaku 0.3.4, vendored

[Predidit/canvas_danmaku](https://github.com/Predidit/canvas_danmaku) 0.3.4 (MIT, see LICENSE), copied here so the
player's comments cost less per frame. They mattered most at a held 2x, where the comments come twice as fast while
mpv decodes twice the frames. What differs from 0.3.4:

- The painters fade each comment with the paint's alpha (as Flutter's `paintImage` does) instead of an `Opacity`
  around the whole layer, which drew it offscreen on every frame below 100% opacity.
- The painters draw onto the canvas they are given; 0.3.4 recorded every comment into a second `PictureRecorder`
  once more than 10 were on screen.
- A comment that no track can take returns before its text is laid out (0.3.4 laid it out first and then dropped
  it). A scroll track is taken whatever the width while its last comment is still coming in.
- `addDanmaku` takes the share of its way a comment has behind it (`elapsed`), so that a seek, paused or not, can
  bring back the comments on screen at the new time.
- A top or bottom comment wider than the picture scrolls; standing still, it was cut off at both ends.
- A dark comment is outlined in white.
- The area always holds at least one track.

To move to a newer canvas_danmaku, start from its release and make these changes again.
