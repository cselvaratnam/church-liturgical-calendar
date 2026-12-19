# church-liturgical-calendar

An [xbar](https://xbarapp.com/) plugin for macOS. It scrapes the front page of
churchofengland.org and shows today's liturgical season/festival and the
Collect of the Day in the menu bar.

## Files

- `church-liturgical-calendar.1h.sh` — the plugin itself. The `.1h.` in the
  filename is xbar's refresh-interval convention (runs hourly); it must stay
  in the filename for xbar to schedule it.
- `church-liturgical-calendar.png`, `xbar.png` — reference screenshots, not
  used by the script at runtime (the `xbar.image` metadata tag in the script
  points to a hosted copy in the `cselvaratnam/images` repo instead).
- `.claude/` — Claude's files: this file, the log (`log/YYYY-MM.md`) and the
  things waiting for Christian (`questions.md`).

## How the script works

Both pieces of text come from the 'Prayer for the Day' panel at the foot of
the front page. Since the redesign of late October or early November 2026 it
looks like this:

```html
<div class="current-date-section">Sunday, 15 November 2026</div>
<div class="current-date-week">The Second Sunday before Advent</div>
<audio controls …>…</audio>
<div class="textfill-footer">
  <p>Heavenly Father,<br />
  whose blessed Son was revealed<br />
  …
  Amen.</p>
</div>
```

1. `curl` fetches `https://www.churchofengland.org/` into `$page`.
2. `div_contents NAME` prints whatever lies between `<div class="NAME">` and
   the next `</div>`. It flattens the page to one line first (`tr '\n' ' '`),
   because the Collect's div spans several lines and `sed` works a line at a
   time; then one `sed` drops everything before the div and another drops
   everything after it.
3. `plain_text` strips any tags, decodes a few HTML entities (titles such as
   `All Saints&#039; Day` arrive encoded) and trims the ends.
4. The title (`full_title`) is the `current-date-week` div; `short_title` is
   the shortened form for the menu bar. The Collect (`collect`) is the
   `textfill-footer` div, with each `<br />` turned into a literal
   two-character `\r`.
5. Prints xbar's plugin format: menu-bar line, `---`, then the dropdown lines.

The three things tied to the page's design are named at the top of the
script: `page_url`, `title_class` and `collect_class`.

**This is HTML-scraping, not an API.** If churchofengland.org changes its
markup again (class names, tag nesting), `div_contents` finds nothing and the
menu bar shows '⚠️ CofE calendar' with 'Could not find the Prayer for the Day
(has the page design changed?)' in the dropdown. If that happens, re-derive
the class names from a fresh `curl` of the page rather than patching blindly.

Three things learned from archived copies of the page (Wayback Machine):

- Until at least 17 October 2026 the title was in a `<small>` tag *after* the
  `textfill-footer` div. The prayer's own markup has not changed.
- The title is the name of the week (the Sunday's name), even on a lesser
  festival: on 6 October 2026 (William Tyndale) it read 'The Eighteenth
  Sunday after Trinity'. On the days sampled the prayer was the week's too
  (its Collect on some days, its Additional Collect on others), not the
  saint's.
- The site sometimes serves a short page with no prayer panel at all (seen
  in the archive at 11–16 KB instead of the usual 43–76 KB); the script then
  shows the warning above, and the next hourly run normally puts it right.

### The `\r` in the Collect text — don't quote-fix this

xbar renders a literal `\r` (backslash + r, not an actual carriage-return
byte) inside one menu item's text as a soft line-break *within that single
item*. That's why `collect` is built with literal `\r` rather than real
newlines — a real newline would start a *new* xbar menu item instead of
wrapping the same one.

Running the script directly in a terminal doesn't get this special
treatment, so the same literal `\r` would just print as visible backslash-r
text. The script detects that case (`$BitBar` / `$XBAR_VERSION` are only
set when xbar itself runs the plugin — see [xbar's own tutorial on
this](https://xbarapp.com/docs/plugins/Dev/Tutorial/is_bitbar.sh.html)) and
swaps `\r` for a real newline only when *not* running inside xbar, so
terminal debugging output reads naturally too. When editing this script,
preserve that branch — don't "simplify" it back to a single unconditional
`printf`, and don't remove the `tr '\n' ' '` from `div_contents` (see point 2
above) or the multi-line Collect will stop matching.

### The trailing "Refresh" line — xbar-only

The last line of xbar output, `Refresh | refresh=true`, defines a clickable
menu item (the `| refresh=true` param makes clicking it re-run the plugin).
It isn't part of the Collect content. A terminal has nothing to click, so
printing it there just adds a stray trailing "Refresh" line after "Amen." —
the `refresh_line()` helper omits it entirely when `$running_in_xbar` is 0,
rather than printing a plain "Refresh" with no `| refresh=true`. Keep using
`refresh_line()` for this rather than a bare `echo`.

### Keep it to the bash that macOS ships

xbar runs the script with `/bin/bash`, which on macOS is version 3.2, and
with the BSD `sed`. Avoid anything newer (`${var,,}`, `mapfile`, associative
arrays, GNU-only `sed` options).

## Permissions

xbar requires the plugin script to be executable, and won't run it otherwise
(this has bitten us before after a fresh clone). The executable bit is
tracked by git as part of the commit, so a clone of this repo should already
be executable — but if xbar reports the plugin isn't running, check first:

```sh
chmod 700 church-liturgical-calendar.1h.sh
```

## Testing changes

Run the script directly — it produces the same text either way, formatted
for the current context (see the `\r`/newline note above):

```sh
./church-liturgical-calendar.1h.sh
```

To sanity-check the xbar-mode branch specifically (real xbar not required):

```sh
BitBar=1 ./church-liturgical-calendar.1h.sh
```

To test against a saved copy of the page (another day's prayer, an old
design, a failed fetch), put a stand-in `curl` first on the `PATH`: a
two-line script that `cat`s the saved file, or exits non-zero. The script
itself needs no test switch.

For UI-visible changes, symlink into xbar's plugin folder and use xbar's
"Refresh all" (or wait for the `.1h.` interval) to confirm it renders
correctly in the actual menu bar dropdown, not just in terminal output —
terminal output can look fine while the xbar rendering differs (this is what
prompted writing this file in the first place).
