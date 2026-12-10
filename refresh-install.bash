#!/usr/bin/bash
this="${0##*/}"
repo=Emacs-Refresh
dst_name=".emacs.d"
#dst="$HOME/$dst_name"
dst="$HOME/emacs-foo"
purpose="Install $repo into $dst using links"
usage="Usage: Run 'bash ./$this' in $repo Working Directory"
notes=(
    "The installation will use Symbolic Links"
    "Put $repo where you want it to stay BEFORE the install!"
    "Moving or removing $repo afterwards will break the install!"
    "Updating $repo should be fine."
)

# $er is a key subdirectory within the repo!
er='Emacs-Refresh'
# files to install at top level of repo
repo_dirs=("$er")
repo_files=(early-init.el init.el)
# files that need to be present in the repo
expected_dirs=("${repo_dirs[@]}")
er_files=(
    "$er/early-init.el"
    "$er/init.el"
    "$er/refresh-lib.el" )
expected_files=("${repo_files[@]}" "${er_files[@]}")

# error_exit exit-code message...
# Report error and exit script.
# Suggestion Add '|| error_exit exit-code message'
# clauses after any command that  might fail!!!
# Suggestion: Number exit-code values sequentially
# starting with 10 to easily differentiate errors.
error_exit() {
    code="$1"; shift
    >&2 "$this error: $*"
    >&2 echo "For help, run: ./$this help"
    exit "$code"
}

# If we have any arguments, give help and exit!

if [ "$#" -gt 0 ]; then
    >&2 echo "$this: $purpose"
    >&2 echo "$usage"
    for note in "${notes[@]}"; do
	>&2 echo "$note"
    done
    exit 1
fi

# Make sure we've got the required files to install

for d in "${expected_dirs[@]}"; do
  [ -d "$d" ] || error_exit 10 "expected directory $d"
done
for f in "${expected_files[@]}"; do
  [ -f "$f" ] || error_exit 11 "expected file $f"
done

# Delete any Emacs configuration files that are symbolic links

shopt -s dotglob		# include "hidden" files
for f in "$HOME/.emacs" "$dst" "$dst"/*; do
    if [ -L "$f" ]; then
	rm "$f" || error_exit 12 "Can't remove old link $f"
    fi
done

# Save any existing emacs configuration files or directories

# Find any such files or directories
save=()
# what about ~/.config/emacs or ???
for f in "$HOME/.emacs" "$dst"; do
    [ -f "$f" ] &&  save+=($f)
done

# If we found any, move them to a temporary place
if [ "${#save[@]}" -gt 0 ]; then
    temp_save_dir="$HOME/$this-$$"
    mkdir -p "$temp_save_dir" ||
	error_exit 13 "Can't create save directory $temp_save_dir"
    mv "${save[@]}" "$temp_save_dir" ||
	error_exit 14 mv "${save[@]}" "$temp_save_dir"
fi

# Create $dst
mkdir -p "$dst"

# Put anything we saved under $dst
save_name=Old-Emacs-Config
save_dir="$dst/save_name"
if [ -d "$temp_save_dir" ]; then
    mv "$temp_save_dir" "$save_dir" ||
	error_exit 15 mv "$temp_save_dir" "$save_dir"
    echo "Previous configuration $save_dir contains"
    ls -al "$save_dir" || error_exit 16 ls -al "$save_dir"
fi

# Move the repo files and dirs to $dst

for f in "${repo_dirs[@]}" "${repo_files[@]}"; do
    ln -s "$PWD/$f" "$dst" ||
    error_exit 17 ln -s "$PWD/$f" "$dst"
done
