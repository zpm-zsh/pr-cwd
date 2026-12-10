#!/usr/bin/env zsh
source "${PROMPT_BUILDER:-$HOME/Projects/GitHub/zpm-zsh/prompt-builder}/ci/harness.zsh"

load_plugin colors
load_plugin helpers

local tmp="$(mktemp -d)"
trap 'chmod -R u+w "$tmp"; command rm -rf "$tmp"' EXIT

local home="$tmp/home"
mkdir -p "$home/proj" "$home/plain" "$tmp/ro"
local bookmarks="$tmp/bookmarks"
print -r -- "~/proj|work" >| "$bookmarks"
export HOME="$home" ZPM_BOOKMARKS_FILE="$bookmarks"

local bookmark_icon=$'\xef\x91\xa1' lock_icon=$'\xef\x80\xa3'

# plain text of the segment without the OSC 8 hyperlink escapes
text() {
  setopt local_options extended_glob
  local out="$(plain "$pr_cwd")"
  print -rn -- "${out//$'\e'\]8;;[^$'\a']#$'\a'/}"
}

cd "$home"
load_plugin pr-cwd

run_hooks
assert_eq ' ~' "$(text)" 'home directory is shown as ~'

cd "$home/proj"
run_hooks
assert_eq " $bookmark_icon work" "$(text)" 'bookmarked directory shows the default icon and the bookmark name'

PR_CWD_BOOKMARK_SYMBOL='B'
run_hooks
assert_eq ' B work' "$(text)" 'PR_CWD_BOOKMARK_SYMBOL set after load is used on the next prompt'

cd "$home/plain"
run_hooks
assert_eq ' ~/plain' "$(text)" 'regular directory under home'

if (( EUID != 0 )) {
  chmod 555 "$tmp/ro"
  cd "$tmp/ro"
  run_hooks
  assert_match "^ ${lock_icon} " "$(text)" 'read-only directory starts with the default lock icon'

  PR_CWD_LOCK_SYMBOL='L'
  run_hooks
  assert_match '^ L ' "$(text)" 'PR_CWD_LOCK_SYMBOL set after load is used on the next prompt'
}

harness_finish
\e'\]8;;[^

run_hooks
assert_eq ' ~' "$(text)" 'home directory is shown as ~'

cd "$home/proj"
run_hooks
assert_eq " $bookmark_icon work" "$(text)" 'bookmarked directory shows the default icon and the bookmark name'

PR_CWD_BOOKMARK_SYMBOL='B'
run_hooks
assert_eq ' B work' "$(text)" 'PR_CWD_BOOKMARK_SYMBOL set after load is used on the next prompt'

cd "$home/plain"
run_hooks
assert_eq ' ~/plain' "$(text)" 'regular directory under home'

if (( EUID != 0 )) {
  chmod 555 "$tmp/ro"
  cd "$tmp/ro"
  run_hooks
  assert_match "^ ${lock_icon} " "$(text)" 'read-only directory starts with the default lock icon'

  PR_CWD_LOCK_SYMBOL='L'
  run_hooks
  assert_match '^ L ' "$(text)" 'PR_CWD_LOCK_SYMBOL set after load is used on the next prompt'
}

harness_finish
\a']#

run_hooks
assert_eq ' ~' "$(text)" 'home directory is shown as ~'

cd "$home/proj"
run_hooks
assert_eq " $bookmark_icon work" "$(text)" 'bookmarked directory shows the default icon and the bookmark name'

PR_CWD_BOOKMARK_SYMBOL='B'
run_hooks
assert_eq ' B work' "$(text)" 'PR_CWD_BOOKMARK_SYMBOL set after load is used on the next prompt'

cd "$home/plain"
run_hooks
assert_eq ' ~/plain' "$(text)" 'regular directory under home'

if (( EUID != 0 )) {
  chmod 555 "$tmp/ro"
  cd "$tmp/ro"
  run_hooks
  assert_match "^ ${lock_icon} " "$(text)" 'read-only directory starts with the default lock icon'

  PR_CWD_LOCK_SYMBOL='L'
  run_hooks
  assert_match '^ L ' "$(text)" 'PR_CWD_LOCK_SYMBOL set after load is used on the next prompt'
}

harness_finish
\a'/}"
}

cd "$home"
load_plugin pr-cwd

run_hooks
assert_eq ' ~' "$(text)" 'home directory is shown as ~'

cd "$home/proj"
run_hooks
assert_eq " $bookmark_icon work" "$(text)" 'bookmarked directory shows the default icon and the bookmark name'

PR_CWD_BOOKMARK_SYMBOL='B'
run_hooks
assert_eq ' B work' "$(text)" 'PR_CWD_BOOKMARK_SYMBOL set after load is used on the next prompt'

cd "$home/plain"
run_hooks
assert_eq ' ~/plain' "$(text)" 'regular directory under home'

if (( EUID != 0 )) {
  chmod 555 "$tmp/ro"
  cd "$tmp/ro"
  run_hooks
  assert_match "^ ${lock_icon} " "$(text)" 'read-only directory starts with the default lock icon'

  PR_CWD_LOCK_SYMBOL='L'
  run_hooks
  assert_match '^ L ' "$(text)" 'PR_CWD_LOCK_SYMBOL set after load is used on the next prompt'
}

harness_finish
