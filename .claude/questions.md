# Questions for Christian

## Open

- **The copy xbar runs is not this one** (raised by Claude while testing, 15 November 2026). xbar's plugins folder holds its own copy of the script (v1.1, 19 June 2025), so the fix will not reach the menu bar until that copy is replaced. ==Say whether to replace it with a link to the script in this folder==, so the two can't drift apart again. The old copy would go to `DELETE/`, not be deleted. The same folder has an empty folder called `church-liturgical-calendar`: ==say whether that can go too==.

- **Not yet seen in the real menu bar** (raised by Claude, 15 November 2026). xbar was not running, so the script was tested only in a terminal and in xbar mode (`BitBar=1`), where its output is identical to the old script's. ==Once the copy above is sorted, open xbar and check the dropdown.==

- **Changes are not committed** (raised by Claude, 15 November 2026). ==Say whether to commit==: the script fix, and the move of `CLAUDE.md` into `.claude/` with the new log and this file.

- **Suggested improvements** (asked by Christian, 15 November 2026). ==Say which, if any, you want.==
  1. *A 'Listen' item.* The page now carries a recording of the prayer; the dropdown could have an item that plays it. The link is temporary, but the hourly refresh would keep it fresh.
  2. *An 'Open churchofengland.org' item* in the dropdown, and perhaps the day's date from the page ('Sunday, 15 November 2026') above the Collect, which would also show at a glance if the page were stale.
  3. *Remember the last good result.* When the laptop is offline or the site serves a page with no prayer (it sometimes does), show the last title and Collect fetched that day instead of the warning.
  4. *The saint's name on lesser festivals.* The page gives the week's name even on a saint's day (6 October read 'The Eighteenth Sunday after Trinity', not William Tyndale), and the prayer that day was the week's Additional Collect, not Tyndale's. Showing the festival would need a second source, such as the Church of England's lectionary pages; worth doing only if you miss it.
  5. *A saved test page in the repository*, with the output expected from it, so that a future change can be checked with one command.
  6. *Install shellcheck* (`brew install shellcheck`), which catches the commoner slips in shell scripts.

- **The Corpus Christi spelling** (raised by Claude, 15 November 2026). The old script looked for 'Instituion of Holy Communion'. I could not tell whether the misspelling was the page's or a slip, so the script now accepts both. ==Nothing to do unless you know which it was==, in which case the comment can be simplified.

- **Where the git directory lives** (raised by Claude, 15 November 2026). Your rule of 9 November puts git directories in `~/git/<project-name>.git`; this project's is still inside its own folder (which is not in Dropbox). ==Say whether to move it to `~/git/church-liturgical-calendar.git`.==

---

## Resolved

*(nothing yet)*
