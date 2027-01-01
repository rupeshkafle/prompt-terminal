# Prompt UI/UX design plan

Status: implemented for Phase 1 chrome, palette, settings, workflow section, and fullscreen.

## Product model

Prompt is an operator tool, not a marketing surface. Its primary object is the terminal pane. Chrome exists to make state and actions discoverable without stealing density or focus.

Priority order:

1. Terminal content and shell responsiveness.
2. Current context: pane, tab, split, title, working directory.
3. Recoverability: close confirmations, settings, command menu, fullscreen.
4. Product personality: restrained, native, confident, not toy-like.

## Design principles

- Keyboard first, pointer second.
- Every action must have a keyboard path before it gets a mouse path.
- The terminal should not compete with chrome. Chrome is quiet; the cursor, selection, and active pane carry attention.
- Icons are useful but not sufficient. Narrow widths can use glyph affordances, wide widths should expose labels or accessible labels.
- Native window controls are preferred when available. Prompt's in-window controls are an enhancement, not a replacement for OS decoration behavior.

## Chrome hierarchy

### Titlebar / tab bar

Current height:

```text
normal: 52 pt
quick terminal: 40 pt
Windows caption-aware: 40 pt
```

Layout:

```text
[traffic-light inset / padding] [tab strip or title] [drag space] [action capsule]
```

Action capsule:

```text
[+] new tab
[...] command menu
```

Window controls (close, minimize, maximize) live in the native titlebar, not in
the in-app bar. Fullscreen stays in the command menu, keyboard shortcuts, and
titlebar double-click.

At widths below 520 pt, the capsule collapses to one menu control.

### Pane chrome

Each pane should visibly communicate:

- active/inactive state
- title
- cwd when known
- process running/exited state
- unread/bell state
- progress when reported by OSC 9;4

Split dividers remain visible whenever a tab contains multiple panes.

### Overlays

- Command palette: modal dialog with search field, grouped rows, selected row.
- Settings: modal sheet with sidebar and content pane.
- Confirmations: focused modal with Cancel default and destructive action separated.
- Toasts: transient bottom-right announcements; never block input.

## Visual tokens

Current token direction:

| Token | Use |
|---|---|
| `bg` | terminal ground |
| `bar_ground` | titlebar/tab/action capsule |
| `ch_accent` | active tab, focus tick, progress, unread |
| `ch_quiet` | readable secondary labels |
| `ch_muted` | inactive/faded chrome |
| `ch_line` | hairline borders |
| `ch_panel` | modal sheet surface |
| `card_fill` | grouped settings cards |
| `well_fill` | segmented controls and sliders |
| `focus_tick` | active pane indicator |

State hierarchy:

```text
rest < hover < pressed/focus < active/accent
```

Focus is expressed through:

- pressed/focus fill
- active accent tick
- modal focus rings where supported
- accessible labels on all buttons

## Icon strategy

Linux font/icon sets vary. The old SF Symbol fallback used glyphs like `⌘`, `×`, `◫`, `⊟`, `⤢`, `‹`, and `›` that can render as missing boxes.

New fallback policy:

| Action | Linux fallback | Reason |
|---|---|---|
| New tab | `+` | ASCII, universally rendered |
| Command menu | `...` | reads as menu/options, avoids missing command glyph |
| Fullscreen | `[]` | reads as window expand, avoids special arrows |
| Close | `x` | ASCII fallback for SF Symbol `xmark` |
| Search | `Find` | label fallback if magnifier glyph is unavailable |
| Split controls | kept in palette/settings, not primary top bar until drawable icons exist | avoids ambiguous tofu glyphs |

Future: draw vector controls from primitive boxes or bundle a small Prompt icon font. Do not rely on system SF Symbols on Linux.

## Window controls

Implemented:

- double-click titlebar toggles fullscreen
- window controls (close, minimize, maximize) are left to the native titlebar; the in-app bar no longer duplicates them
- accessible labels: `New Tab` and `Open Command Menu`

Known constraint:

- Blood's public app-facing API currently exposes fullscreen, not native XDG maximize/iconify state.
- GNOME's Wayland compositor exposes no `zxdg_decoration_manager_v1`, so on GNOME Wayland Prompt opens through XWayland when `DISPLAY` is present, which restores the native titlebar and edge resize. KDE Wayland gets the server-side frame directly.
- In-window native-style maximize/minimize buttons should be added only when the host API can report and control those states reliably.

Recommended next API path:

- add `Window.set_maximized`, `Window.minimize`, and `Window.is_maximized` to Blood's public window host.
- then render Windows-style or GNOME-style caption controls.

## Command menu information architecture

The command menu is Prompt's primary menu.

Recommended groups:

```text
Tabs
Panes and Splits
Window
Terminal
Clipboard
Search
Themes
Workflows
Settings
Developer
```

Default order:

1. Tabs
2. Panes and Splits
3. Window
4. Terminal
5. Clipboard
6. Search
7. Themes
8. Workflows
9. Settings
10. Developer

Keyboard shortcuts:

- `Ctrl+Shift+S` or existing palette binding: open command menu
- `Ctrl+Shift+T`: new tab
- `Ctrl+Shift+W`: close tab
- `Ctrl+Shift+D`: split right
- `Ctrl+Alt+D`: split down
- `Ctrl+Shift+F`: find
- `Ctrl+,`: settings

## Responsive rules

- 520 pt and above: full action capsule.
- below 520 pt: command menu only.
- title text truncates before controls.
- tab strip overflows with chevrons.
- settings content switches between wide and narrow layouts at 480 pt content width.

## Acceptance checklist

Every chrome PR must verify:

- no unlabeled button nodes in a11y pack
- no missing-glyph diamonds in screenshots
- action capsule stays right-aligned and inside window edge
- title truncates before overlapping controls
- modal close buttons are reachable by pointer and Escape
- focused pane remains focused after opening/closing overlays
- fullscreen button toggles and updates accessible label
- `blood check`, `blood test`, and `blood build` pass
