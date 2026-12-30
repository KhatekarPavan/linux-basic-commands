# Is my backup really a separate file?

[Linux commands](../README.md) · [Try the missing file exercise](../lab/README.md)

A second filename looks reassuring until an edit changes both files. Here's how I check what I actually made.

## A copy, a hard link and a symbolic link

Start in a new temporary folder. Use the same Bash window for the rest of the page.

```bash
work=$(mktemp -d) && cd "$work"
pwd
printf '%s\n' 'Pavan Khatekar' 'Ubuntu' > pavan.txt
cp pavan.txt backup.txt
ln pavan.txt hard.txt
ln -s pavan.txt shortcut.txt
ls -li
```

Look at the first number on each line. That's the **inode number**. On this filesystem, `pavan.txt` and `hard.txt` share it. The copy and the symbolic link each have their own.

```bash
printf '%s\n' 'AWS EC2' >> pavan.txt
wc -l pavan.txt backup.txt hard.txt shortcut.txt
readlink shortcut.txt
realpath shortcut.txt
stat -c '%n  inode=%i  links=%h  bytes=%s' pavan.txt hard.txt
```

| Filename | Lines | Why |
| --- | ---: | --- |
| `pavan.txt` | 3 | The append added the third line. |
| `backup.txt` | 2 | `cp` made an independent copy. |
| `hard.txt` | 3 | `ln` gave the same file another name. |
| `shortcut.txt` | 3 | `ln -s` made a link that follows the path `pavan.txt`. |

`readlink` prints the stored path. `realpath` gives the resolved absolute path here. The two lines from `stat` should have the same inode and a link count of 2.

## Why a rename matters

```bash
mv pavan.txt renamed.txt
ls -l shortcut.txt
cat hard.txt
test -L shortcut.txt && echo "The link exists"
test -e shortcut.txt || echo "The target is missing"
mv renamed.txt pavan.txt
```

The hard link still reads all three lines. The symbolic link still points to the old name. Moving the file back repairs it.

## See exactly what changed

```bash
diff -u backup.txt pavan.txt
```

Look for `+AWS EC2`. A leading `+` marks a line present only in the second version. `diff` returns 0 for identical files, 1 for differences and a larger value for an error.

```bash
sed -n '2,3p' pavan.txt
sed 's/Ubuntu/Ubuntu Server/' pavan.txt | tee preview.txt
cmp -s pavan.txt hard.txt && echo "Same content"
```

The first `sed` prints lines 2 and 3. The second replaces a word in its output. `tee` shows the result and writes it to `preview.txt`. Check `cat pavan.txt` to see that the original still says `Ubuntu`. The `cmp` command checks the bytes of both files quietly.

## Make a backup and test the restore

```bash
tar -czf notes.tar.gz pavan.txt backup.txt
tar -tzf notes.tar.gz
mkdir restored
tar -xzf notes.tar.gz -C restored
cmp pavan.txt restored/pavan.txt && echo "Restore matched"
```

| Flag | Job |
| --- | --- |
| `-c` / `-t` / `-x` | Create, list or extract. Choose one. |
| `-z` | Use gzip compression. |
| `-f` | Use the archive filename that follows. |
| `-C restored` | Extract into the directory named `restored`. |

The archive listing confirms the name. The last command compares the recovered bytes. A successful run prints `Restore matched`.

For a ZIP file, if `zip` and `unzip` are installed, try the same check in a different folder.

```bash
zip -q notes.zip pavan.txt backup.txt
unzip -l notes.zip
unzip -q notes.zip -d from-zip
cmp pavan.txt from-zip/pavan.txt && echo "ZIP restore matched"
```

## Finding files without opening each one

| Command | What to look for |
| --- | --- |
| `file notes.tar.gz` | Identifies the file format from its contents. |
| `find . -type f -iname '*.TXT'` | Finds regular files with a matching extension regardless of case. |
| `find . -type f -mmin -10` | Lists files modified in the last ten minutes. |
| `find . -type f -size +1M` | Lists files larger than 1 MiB. An empty result is normal here. |
| `find . -type f -name '*.txt' -exec wc -l {} +` | Passes batches of filenames directly to `wc`, including names with spaces. |
| `grep -in 'ubuntu' pavan.txt` | Ignores case and shows matching line numbers. |
| `less pavan.txt` | Opens a pager. Search with `/Ubuntu`, press Enter, then `n` for the next match and `q` to leave. |

## Delete just the practice copy

```bash
mkdir empty
rmdir empty
rm -i preview.txt
```

`rmdir` only removes an empty directory. `rm -i` asks for confirmation before it removes the named file. The original and both archives remain in the temporary directory.
