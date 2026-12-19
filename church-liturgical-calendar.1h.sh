#!/usr/bin/env bash

# <xbar.title>Church of England Liturgical Calendar</xbar.title>
# <xbar.version>v1.3</xbar.version>
# <xbar.author>Christian Selvaratnam</xbar.author>
# <xbar.author.github>cselvaratnam</xbar.author.github>
# <xbar.desc>Displays the title of the church season or festival of the day and the Collect of the Day from the Church of England website.</xbar.desc>
# <xbar.image>https://raw.githubusercontent.com/cselvaratnam/images/6c68f941510460f27aca9677389f155f3abe6891/church-liturgical-calendar.png</xbar.image>
# <xbar.dependencies>bash,curl,sed</xbar.dependencies>
# <xbar.abouturl>https://bio.site/selvaratnam</xbar.abouturl>

# Shows the church season or festival in the menu bar and, in the dropdown
# beneath it, the Collect of the Day. Both come from the 'Prayer for the Day'
# panel at the foot of the Church of England's front page, which looks like
# this (November 2026):
#
#   <div class="current-date-week">The Second Sunday before Advent</div>
#   ...
#   <div class="textfill-footer">
#     <p>Heavenly Father,<br />
#     whose blessed Son was revealed<br />
#     ...
#     Amen.</p>
#   </div>
#
# If the page's design changes again, these are the three things to check.

page_url='https://www.churchofengland.org/'
title_class='current-date-week'
collect_class='textfill-footer'

# --- Where is the script running? -------------------------------------------

# xbar sets $BitBar (legacy) and $XBAR_VERSION when it runs a plugin; both
# are unset when the script is run directly, e.g. from a terminal while
# debugging. See https://xbarapp.com/docs/plugins/Dev/Tutorial/is_bitbar.sh.html
if [[ -n $BitBar || -n $XBAR_VERSION ]]; then
  running_in_xbar=1
else
  running_in_xbar=0
fi

# --- Helpers ----------------------------------------------------------------

# 'Refresh' is a clickable xbar menu item, not part of the Collect, and
# there is nothing to click in a terminal, so print it only inside xbar.
refresh_line() {
  if [[ $running_in_xbar -eq 1 ]]; then
    echo 'Refresh | refresh=true'
  fi
}

# Show a warning in the menu bar, with the reason in the dropdown, and stop.
stop_with_warning() {
  echo '⚠️ CofE calendar'
  echo '---'
  echo "$1"
  refresh_line
  exit 0
}

# Print whatever lies between <div class="NAME"> and the next </div> on the
# page, as a single line. Prints nothing if the page has no such div.
div_contents() {
  local name=$1
  printf '%s' "$page" |
    tr '\n' ' ' |                             # a div can span several lines
    sed -n "s|.*<div class=\"$name\">||p" |   # drop everything before it
    sed 's|</div>.*||'                        # drop everything after it
}

# Turn a line lifted from the page into plain text: remove any HTML tags,
# decode the HTML entities most likely to appear (as in All Saints&#039; Day),
# and trim the spaces from both ends.
plain_text() {
  sed -e 's|<[^>]*>||g' \
      -e "s|&#039;|'|g" \
      -e 's|&quot;|"|g' \
      -e 's|&nbsp;| |g' \
      -e 's|&amp;|\&|g' \
      -e 's|^[[:space:]]*||' \
      -e 's|[[:space:]]*$||'
}

# --- 1. Fetch the front page ------------------------------------------------

if ! page=$(curl --fail --silent --show-error --location --max-time 30 "$page_url"); then
  stop_with_warning 'Could not fetch churchofengland.org'
fi

# --- 2. Find the title and the Collect --------------------------------------

full_title=$(div_contents "$title_class" | plain_text)

# Each line of the Collect ends with <br />. xbar shows a literal \r (a
# backslash and an r, not a carriage return) as a line break inside a single
# menu item, whereas a real newline would start a new item. So mark the end
# of each line, and any break between paragraphs, with \r.
collect=$(div_contents "$collect_class" |
  sed -e 's|<br[^>]*>[[:space:]]*|\\r|g' \
      -e 's|</p>[[:space:]]*<p>|\\r|g' |
  plain_text)

if [[ -z $full_title || -z $collect ]]; then
  stop_with_warning 'Could not find the Prayer for the Day (has the page design changed?)'
fi

# --- 3. Shorten the title for the menu bar ----------------------------------

# Drop a leading 'The', abbreviate the Blessed Virgin Mary, and drop anything
# in brackets or after a comma:
#
#   The Second Sunday before Advent                 -> Second Sunday before Advent
#   The Presentation of Christ in the Temple (Candlemas)
#                                                   -> Presentation of Christ in the Temple
#   The Visit of the Blessed Virgin Mary to Elizabeth
#                                                   -> Visit of the BVM to Elizabeth
#   Peter and Paul, Apostles                        -> Peter and Paul
short_title=$(printf '%s\n' "$full_title" |
  sed -e 's/^The //' \
      -e 's/Blessed Virgin Mary/BVM/' \
      -e 's/ (.*//' \
      -e 's/,.*//')

# One title is still too long after that, so give it its familiar name.
# ('Institu' matches both 'Institution' and 'Instituion', the spelling this
# script used to look for, in case the misspelling was the page's own.)
if [[ $full_title == *'Thanksgiving for the Institu'*'of Holy Communion'* ]]; then
  short_title='Corpus Christi'
fi

# --- 4. Print the menu ------------------------------------------------------

printf '%s\n' "$short_title"    # the menu bar
echo '---'                      # everything below is the dropdown
printf '%s\n' "$full_title"
if [[ $running_in_xbar -eq 1 ]]; then
  printf '%s\n' "$collect"
else
  # A terminal would show each \r as two plain characters, so give it real
  # newlines instead.
  newline=$'\n'
  printf '%s\n' "${collect//\\r/$newline}"
fi
refresh_line
