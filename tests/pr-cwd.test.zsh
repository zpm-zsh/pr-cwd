#!/usr/bin/env zsh
source "${PROMPT_BUILDER:?set PROMPT_BUILDER to a zpm-zsh/prompt-builder checkout}/ci/harness.zsh"

load_plugin colors
load_plugin helpers

# the harness' plain() strips OSC 8 links ending in ST, helpers ends them with BEL
hyperlink-file-pr() { print -r -- "$1" }

local tmp="$(mktemp -d)"
trap 'chmod -R u+w "$tmp"; command rm -rf "$tmp"' EXIT

local home="$tmp/home"
mkdir -p "$home/proj" "$home/plain" "$tmp/ro"
print -r -- "~/proj|work" >| "$tmp/bookmarks"
export HOME="$home" ZPM_BOOKMARKS_FILE="$tmp/bookmarks"

local bookmark_icon=$'\xef\x91\xa1' lock_icon=$'\xef\x80\xa3'

cd "$home"
load_plugin pr-cwd

run_hooks
assert_eq ' ~' "$(plain "$pr_cwd")" 'home directory is shown as ~'

cd "$home/proj"
run_hooks
assert_eq " $bookmark_icon work" "$(plain "$pr_cwd")" 'bookmarked directory shows the default icon and the bookmark name'

PR_CWD_BOOKMARK_SYMBOL='B'
run_hooks
assert_eq ' B work' "$(plain "$pr_cwd")" 'PR_CWD_BOOKMARK_SYMBOL set after load is used on the next prompt'

cd "$home/plain"
run_hooks
assert_eq ' ~/plain' "$(plain "$pr_cwd")" 'regular directory under home'

pr_cwd='stale'
run_hooks
assert_eq 'stale' "$pr_cwd" 'precmd skips the recompute when nothing changed'

if (( EUID != 0 )) {
  chmod 555 "$tmp/ro"
  cd "$tmp/ro"
  run_hooks
  assert_match "^ ${lock_icon} " "$(plain "$pr_cwd")" 'read-only directory starts with the default lock icon'

  PR_CWD_LOCK_SYMBOL='L'
  run_hooks
  assert_match '^ L ' "$(plain "$pr_cwd")" 'PR_CWD_LOCK_SYMBOL set after load is used on the next prompt'
}

harness_finish
