# Shiori

The design system of Tabiyomi's interface. Shiori (栞) is Japanese for a
bookmark: the interface marks the page, it does not cover it. Covers, pages
and video have the color and the room; the interface keeps calm neutrals, one
accent, and the numbers a reader uses (unread, progress, chapter).

The code is the package `packages/shiori` (`package:shiori/shiori.dart`): the
tokens (`src/tokens.dart`, `src/alphas.dart`), the `ThemeData` built from them
(`src/theme.dart`) and the components (`src/components/`, each with a comment
that says when to use it). It depends on nothing in the app. `widgetbook/`
shows every component in every look.

> **The one rule.** Read every color, type style, gap, radius and duration
> from Shiori. A literal is the next value someone copies.

## 1. What wins

When two good things get in each other's way: quick and smooth, then easy to
use, then beautiful, then more features.

- **A screen opens on the next thing to do**: Continue at the top of the
  library, the reading button first on a title's page, the search field at the
  top of Browse. Nothing floats over the content but the tabs.
- **Few boxes.** Lines are grouped by space and a quiet label. A card, a
  border, a pill or a badge needs a job a gap can't do.
- **State shows where it acts.** A setting's value is in its row, an active
  filter is a chip over the grid with a cross, a button that has a value shows
  the value in its icon's place.
- **Undo rather than ask.** What is easily taken back happens at once, with
  Undo in its toast for ten seconds, and is written once the toast has gone
  (`afterUndo`). A question is for what can't be taken back.
- **Everything can be reached without its gesture**: a swipe, a hold or a
  hover always has a button, a menu entry or a key beside it.

## 2. Tokens

| Kind | Varies with | Read with |
| --- | --- | --- |
| Color | theme, color set, pure black | `context.shiori.color` |
| Type | density | `context.shiori.text`, `.caption`, `.groupLabel` |
| Density | device | `context.shiori.density` |
| Space, shape, motion, scrims | nothing | `ShioriSpace.s16`, `ShioriShape.cover`, `ShioriMotion.of(context, …)`, `ShioriScrim.onImage` |

### Color

Surfaces are Shiori's own neutrals (`ShioriNeutrals`): an ink slightly towards
blue in the dark, a cool paper in light, black on request. The color set a
person picks drives the accent only, so the neutrals' contrast is tested once
instead of once per set. "Tint backgrounds" in Appearance colors the surfaces
too; code that reads the roles works in both.

| Role | Use |
| --- | --- |
| `ink0` | the page |
| `ink1` | lists, sheets, cards |
| `ink2` | fields, secondary buttons, anything raised off `ink1` |
| `ink3` | the highest surface: menus, the track of a bar |
| `fg`, `fgMuted` | words and icons; the quieter ones |
| `hairline` | rules and connectors |
| `accent`, `onAccent` | fills: the main button, a switch, progress; what lies on them |
| `accentInk` | an icon or a thin mark that says a state is on |
| `chosen` | the ground of the one chosen among several: a segment, a chip |

- **Words are `fg` or `fgMuted`, never the accent.** A button's or a link's
  weight says that it can be tapped; the chosen one is bolder.
- A label on a colored fill is `ShioriColors.onFill(fill)`, never decided by
  the theme's brightness: an accent can be pale in the dark and deep in light.
- `accentInk` is the accent moved towards the foreground until it stands at
  4.5:1; many sets' own accent doesn't.
- Material's `secondaryContainer` is `chosen`, so a tonal button would look
  chosen: use `ShioriButton.secondary`.
- What lies over a page with colors of its own, such as a book's, takes a whole
  theme from them (`buildShioriPageTheme`), never single colors.
- A tint is an alpha of `fg` or `accent` out of `Alphas`; that ladder is
  closed. Over a picture, whose colors are unknown, stands a `ShioriScrim`.
- A status is a `ShioriStatus` pair of ground and words, the same in every set:
  `unread`, `downloaded`, `read`, `offline`, `completed`, `newChapter`,
  `error`.

### Type

The interface is set in Figtree, one variable font in the package; scripts it
lacks fall back to the platform's. The font chosen in a novel's settings is the
book's, not the interface's.

| Role | Size, weight | Use |
| --- | --- | --- |
| `screenTitle` | 28, 800 | a page's own large title |
| `seriesTitle` | 22, 800 | a title on its page |
| `section` | 17, 700 | an app bar, a heading within a page |
| `card` | 14, 600 | a title under or on a cover |
| `body` | 15, 400 | running text |
| `row` | 14, 500 | the main line of a row |
| `meta` | 12, 500 | dates, counts, sources; figures of one width |
| `badge` | 11, 800 | a count in a pill |
| `overline` | 11, 700 | a group's label, in spaced capitals |

Sizes are multiplied by the density's `typeScale`. Styles carry no color.
Material's own text roles are mapped onto these, so `bodySmall` is `meta`.
An app bar's title stands in the middle on a page one goes into; a tab's own
large words stand at the start.

### Space, shape, motion

- Gaps are on a grid of 4: `s4, s8, s12, s16, s24, s32, s48`. A page's margin
  is `s16`; words, icons and tabs start on it.
- Radii: `badge` 4, `cover` 6, `card` 12, `sheet` 20, `pill` for buttons.
- Covers are 2:3 (`coverAspect`): the box is fixed, the picture is cropped.
- Surfaces are told apart by tone. A shadow is for what floats: glass, menus,
  the cover on a title's page.
- `fast` 120 ms for a press or a switch, `standard` 220 ms for movement within
  a page, `enter` 350 ms for sheets and pages, `exitSlow` 500 ms for bars that
  step back. `ShioriMotion.of` makes it nothing with Reduce Motion.

## 3. Components

Reach for these before a raw Material widget; most of them are built on one, so
focus, keys, a remote and semantics come along.

| For | Use |
| --- | --- |
| a button | `ShioriButton` (`.secondary`, `.quiet`, `destructive`) |
| a cover | `CoverViewWidget`, `CoverTile` in a row (`lib/modules/widgets`) |
| a row with a cover | `ShioriListRow`, `ShioriThumbnail` |
| a group's label | `ShioriGroupLabel`; with a count or an action `ShioriSectionHeader` |
| the parts of a page | `ShioriTabBar`; for a TV and for two or three values `ShioriSegmentedControl` |
| settings | `ShioriSettingsGroup` of `ShioriSettingRow`, `ShioriSwitchRow`, `ShioriValueRow`, `ShioriSliderRow` |
| one of several, any of several | `showShioriChoice`, `showShioriMultiChoice` |
| a line of text to type, a question | `showShioriPrompt`, `showShioriConfirm`, `ShioriDialog` |
| a search | `ShioriSearchField`, and `.opens` where a tap leads to the page that searches |
| a sheet, a menu | `showShioriSheet`, with tabs `showTabbedSheet`; `ShioriMenuButton` |
| a bar of buttons with names | `ShioriActionBar`; one a person can arrange: `ChosenActionBar` |
| a surface over a page or a picture | `ShioriGlass`; a label or a value there `ShioriOverlayLabel`, `ShioriOverlayPill`, `ShioriOverlayIconButton` |
| a count, a status | `ShioriBadge`, `ShioriStatusChip` |
| waiting | `ShioriSkeleton…` where the shape is known, else `ShioriLoading`; how far: `ShioriProgressBar` |
| nothing to show, a failure | `ShioriEmptyState`, `ErrorState` |
| a brief message | `botToast()` with a `tone` and actions; its icon stands at the first line |

`lib/modules/widgets` has what is built from these and knows the app:
`ErrorState`, `SelectionAppBar`, `BottomSelectBar`, `WholeText` (a label one has
to read whole gets smaller instead of being cut), `InLibraryBadge`.

Icons are Material Symbols Rounded (`Symbols.*_rounded` out of the package);
`fill: 1` marks the chosen one.

## 4. Patterns

**The kinds are the title.** Manga, Anime and Novel stand as words where other
pages have their title (`KindTitles`), and the one chosen is shared by Library,
Activity and Browse (`currentKindProvider`). The parts of a page (categories;
Updates, History and Upcoming; Sources, Extensions and Discover; a settings
page's tabs) stand under it as words with a line under the one shown
(`ShioriTabBar`).

**A swipe turns the page, the same everywhere** (`KindPager`): one finger goes
to the next part and past the last one to the next kind, two fingers to the
next kind at the part last open there, round at both ends. The page follows the
finger under a title that stands still, and what lies beside it is built
beforehand. A shelf under the finger moves first and hands it on at its end,
and from the screen's edges the page turns whatever lies there. So a line that
has something of its own to swipe takes one direction only (`SwipeToDelete`),
and everything else it offers is behind a hold, in its sheet or in the bar of
the selection it starts. The tabs at the
foot change at once.

**Glass** is for the small surfaces over content: the tab bar, the readers' and
the player's bars. What lies under it is blurred again in every frame, so
several on one screen share the work in a `BackdropGroup`, they come and go by
`ShioriGlass.opacity` (an `Opacity` around it hides the page from the blur),
and it is solid with Reduce Transparency, with more contrast and on a device
that can't keep up. Over a web view only iOS can blur (`overWebView`).

**The bars of the readers and the player** come with a tap and leave with the
next; on a page of sound only, which has nothing to uncover, they stay. At the
top: back, the title with the chapter, bookmark, and in the readers ⋮. At the
foot: the slider, then the buttons with names under their icons, or the value in
the icon's place. A hold on the bar opens the list to choose and order them;
what is off stays in ⋮, or on top of the player's settings sheet. Hidden bars
are out of reach of taps and focus (`ReaderChromeGate`).

**What changes the picture is set beside it**: danmaku, subtitles and filters
open over the bar with nothing darkened (`showOverBar`), so the effect is seen
at once; what the panel would cover steps aside (`ClearOfPanel`).

**Selecting** changes the head to a count with ×, All and ⋮, and puts a bar of
named buttons in the tabs' place. Nothing else moves, not by a point.

**Settings.** The value stands at the row's end, muted; a sentence goes under
the name only where it says what the name doesn't. One sentence there ends
without a period, several keep theirs. A list of what is on, or a path, goes
under the name too, never at the end. A row of several values opens a sheet
where the choice itself closes it, and dismissing is the cancel. Every row is
listed in `settings_index.dart`, which the search reads.

**Failures** say in plain words what is wrong and who isn't answering
(`SourceProblem`, `failureInWords`), with one button to try again and the
technical cause behind Details. **Empty pages** say
why and offer the next step. Both show the app's face (`ShioriFace`): smiling
where nothing is there yet, asleep where nothing is new, searching where
nothing was found, worried where something failed.

**One way to say each thing.** A title in the library is marked by
`InLibraryBadge` wherever covers are listed. A reader's switch is a
`ReaderSwitch`, drawn by one row in the reader's sheet and in Settings.

**Between pages** a cover grows into its title's page and goes back to where it
came from (`CoverFlight`, a tag of its own for each cover shown).
`selectionHaptic()` ticks when something changes under the finger, on phones.

**Layout** follows the content: a list adds `pageBottomInsets(context)` under
its last row, a page keeps clear of the camera and of the tabs at the side of a
phone on its side, margins are `EdgeInsetsDirectional`. A value too wide for
its row goes under the name rather than being cut.

## 5. Density

| | `phone` | `desktop` | `tv` |
| --- | --- | --- | --- |
| Smallest target | 48 | 36 | 56 |
| Row | 56 | 44 | 64 |
| Type | 1 | 0.94 | 1.33 |

On a TV:

- Focus can't be missed: `focusColor` is `accent` at `Alphas.tvFocus`, buttons
  get a ring, and the first item of a list has it from the start.
- `pageInsets` keeps clear of the panel's edge.
- Its own screens (home, a title, the player) are laid out at 1280 px, which
  `AppUiScale` stretches to the panel, and take `ShioriType.reference`; the
  phone's pages shown there take the density's sizes.

## 6. What is checked

`test/core/design/design_literals_test.dart` refuses, in `lib/modules`, a color
literal (but black, white and transparent), `fontSize:`,
`BorderRadius.circular(n)`, an animation's `Duration(milliseconds: n)`, a font
family, and a word in the accent. A literal with a reason says it on its line or
the one above, `// shiori: <reason>`, or once for a file whose every literal
shares it, `// shiori-file: <reason>`.

`test/core/design/accessibility_test.dart` and the package's own tests hold:

- every icon button has a tooltip, which a screen reader reads too;
  `MaterialLocalizations` has the common ones (back, close, more, search);
- a target is never smaller than the density's `minTarget`;
- `fg`, `fgMuted`, `accentInk`, `onFill` and the status pairs keep their
  contrast in every color set, light and dark, tinted or not;
- every component holds text at 200 % on a screen 320 wide.

A new value is added to `tokens.dart` and here first; a new component or
variant gets a use case in `widgetbook/` in the same change. A look at the
screen itself is for what tests can't see: hierarchy, rhythm, and whether the
content still leads.
