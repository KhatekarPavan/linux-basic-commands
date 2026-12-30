#!/usr/bin/env bash
# Check the practice files without changing them.
set -eu
cd -- "$(dirname -- "$0")"

fail() {
    printf 'Try again. %s\n' "$1" >&2
    exit 1
}

[[ -L current.txt && $(readlink current.txt) == notes/pavan.txt ]] ||
    fail 'Keep current.txt as a symbolic link to notes/pavan.txt.'
[[ -d notes && ! -L notes && -f notes/pavan.txt && ! -L notes/pavan.txt ]] ||
    fail 'The original file belongs at notes/pavan.txt. Check tar -tzf notes.tar.gz.'
printf 'PASS  current.txt points to a regular file\n'

printf '%s\n' 'Pavan Khatekar' 'Linux practice on Ubuntu' |
    cmp -s - notes/pavan.txt ||
    fail 'The text differs from the original. Compare it with the archived file.'
printf 'PASS  Both lines match the original\n'

[[ $(stat -c '%a' notes/pavan.txt) == 640 ]] ||
    fail 'Check the owner, group and other permissions with ls -l notes/pavan.txt.'
printf 'PASS  The file mode is 640\n'
