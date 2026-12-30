#!/usr/bin/env bash
# Build the exercise in a new private directory on every run.
set -eu
umask 077
here=$(cd -- "$(dirname -- "$0")" && pwd -P)
work=$(mktemp -d -- "/tmp/pavan-notes.XXXXXXXX")
cp -- "$here/check.sh" "$work/check.sh"
cd "$work"
mkdir notes
printf '%s\n' 'Pavan Khatekar' 'Linux practice on Ubuntu' > notes/pavan.txt
ln -s notes/pavan.txt current.txt
tar -czf notes.tar.gz notes/pavan.txt

# Only this freshly created practice file is removed. Its link stays behind.
rm -- notes/pavan.txt

printf 'Practice folder created. Run these commands in your terminal.\n\n'
printf 'cd %q\n' "$work"
printf 'ls -l current.txt\ncat current.txt\n\n'
printf 'Repair the missing file, set its mode to 640, then run bash check.sh\n'
