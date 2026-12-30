# A file I can see but cannot open

[Back to Linux commands](../README.md)

`ls -l current.txt` shows the file. `cat current.txt` says **No such file or directory**. Can you get the original text back without replacing the link?

## Start the exercise

If you need a local copy, run these two commands once in your Ubuntu terminal.

```bash
git clone https://github.com/KhatekarPavan/linux-basic-commands.git
cd linux-basic-commands
```

From the repository root, run the setup in Bash. You can read [the setup](start.sh) and [the checks](check.sh) first.

```bash
bash lab/start.sh
```

The script makes a fresh private directory under `/tmp` and prints a `cd` command. Copy that line into your terminal. Each run has a different path. No installation or `sudo` is needed.

```bash
ls -l current.txt
cat current.txt
```

The error is intentional. The setup created a two-line file, saved it in an archive and removed the practice copy.

## What to fix

1. Keep `current.txt` as a symbolic link.
2. Recover the original two lines from `notes.tar.gz` at the path the link expects.
3. Give the owner read and write access, the group read access and everyone else no access.

Check your work from inside the practice folder. You can repeat this command after each attempt.

```bash
bash check.sh
```

<details>
<summary>Hint 1 — Follow the path</summary>

```bash
readlink current.txt
namei -l current.txt
ls -la notes
```

`readlink` prints the stored path even if the target is missing. `namei -l` follows each part of the path. The link is still there, but the last part of the path is missing.

</details>

<details>
<summary>Hint 2 — Look inside the backup</summary>

```bash
tar -tzf notes.tar.gz
tar -xOzf notes.tar.gz notes/pavan.txt
```

The first command lists the archived path. Uppercase `O` in the second sends the text to the terminal. Neither command restores the file.

</details>

<details>
<summary>Solution and expected result</summary>

Use this in the fresh practice directory.

```bash
tar -xzf notes.tar.gz notes/pavan.txt
chmod 640 notes/pavan.txt
stat -c '%A %a %n' notes/pavan.txt
cat current.txt
bash check.sh
```

```text
-rw-r----- 640 notes/pavan.txt
Pavan Khatekar
Linux practice on Ubuntu
PASS  current.txt points to a regular file
PASS  Both lines match the original
PASS  The file mode is 640
```

The path in the archive already matches the path in the link. As soon as that file exists again, `cat current.txt` works. Changing permissions alone could never create the missing file.

</details>

## One more thing to try

After all three checks pass, run `chmod 600 notes/pavan.txt` and check again. The link and text still pass. Only the permissions check fails. Restore mode `640` and rerun the check.

[More examples with links, copies and archives](../practice/files.md)
