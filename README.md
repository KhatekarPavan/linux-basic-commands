![Linux commands by Pavan Khatekar. Ubuntu on AWS EC2.](assets/linux-commands.svg)

I use one file, `pavan.txt`, to practise the commands below. It starts empty. By the end it has two lines, a backup and a set of permissions I can read from `ls -l`.

[Files and folders](#files-and-folders) · [Nano and vi](#editing-with-nano-and-vi) · [Permissions](#permissions-and-ownership) · [Reading top](#reading-top) · [Server and log practice](practice/README.md)

## Files and folders

### Where am I?

```bash
whoami
pwd
ls
ls -l
ls -a
```

| Command | What I check |
| --- | --- |
| `whoami` | Which user am I running commands as? |
| `pwd` | What is the full path of my current directory? |
| `ls` | Which files and folders are visible here? |
| `ls -l` | Who owns each entry, which permissions does it have and how big is it? |
| `ls -a` | Are there any hidden names starting with a dot? Combine both options as `ls -la`. |

### Make a directory inside a directory

Use a fresh practice directory so the examples leave your other files alone.

```bash
mkdir -p ~/linux-practice/notes
cd ~/linux-practice/notes
pwd
```

On Ubuntu, if I log in as `ubuntu` with the usual home directory, the last line reads `/home/ubuntu/linux-practice/notes`.

`mkdir notes` creates one directory under the current path. The `-p` option creates any missing parents too. Running the same `mkdir -p` command again keeps the existing files.

To go up one level, use `cd ..`. Use `cd -` to come back. The shortcut `cd ~` takes you home.

### Create an empty file

```bash
touch pavan.txt
ls -l pavan.txt
cat pavan.txt
```

For a new file, the size is **0 bytes**. `cat` prints the contents, so the prompt comes straight back. Running `touch` again updates timestamps and keeps any text already in the file.

**Why did my file disappear after `touch .txt`?** The whole filename is `.txt`. A leading dot hides it from plain `ls`. Run `ls -a` to see it. In `pavan.txt`, the dot is in the middle, so the file is visible.

### Write a line and add another

Use a new practice file here. The first line replaces any existing contents.

```bash
echo "My name is Pavan Khatekar." > pavan.txt
echo "I am practising Linux on Ubuntu." >> pavan.txt
cat -n pavan.txt
```

```text
     1  My name is Pavan Khatekar.
     2  I am practising Linux on Ubuntu.
```

`echo` prints text. The shell sends that text to a file with `>` or appends it with `>>`. If I use a single `>` twice, only the second line survives. The line numbers come from `cat -n` and stay out of the file.

## Editing with nano and vi

Pick either editor. Both can open an existing file or create a new one when you save.

| | Nano | vi |
| --- | --- | --- |
| Open | `nano pavan.txt` | `vi pavan.txt` |
| Start typing | Move with the arrow keys and type. | Press `i` to enter insert mode. |
| Save and exit | Press **Ctrl + O**, then **Enter**, then **Ctrl + X**. | Press **Esc**, type `:wq` and press **Enter**. |
| Discard unsaved edits | Press **Ctrl + X**, then **N** if prompted. | Press **Esc**, type `:q!` and press **Enter**. |

Try changing `Ubuntu` to `Ubuntu on EC2` on line 2. After saving, run `cat pavan.txt` to check the change.

### Keep a backup and find it

```bash
cp -i pavan.txt pavan-copy.txt
mv -i pavan-copy.txt pavan-backup.txt
find . -type f -name 'pavan*.txt'
grep -n 'Ubuntu' pavan.txt
```

`cp` makes a copy. `mv` renames the copy here. With `-i`, both ask before replacing an existing destination. `find` searches filenames from the current directory down. `grep -n` searches the text inside a file and prints matching line numbers.

## Permissions and ownership

```bash
chmod 640 pavan.txt
ls -l pavan.txt
```

Here is the start of an example line from `ls -l` for a file owned by the Ubuntu user.

```text
-rw-r----- 1 ubuntu ubuntu
```

| Part | Meaning |
| --- | --- |
| `-` | A regular file. A directory starts with `d`. |
| `rw-` | The owner can read and write. That gives 4 + 2 = 6. |
| `r--` | The group can read. That gives 4. |
| `---` | Others have no permissions. That gives 0. |
| `1` | One hard link points to this file. |
| `ubuntu ubuntu` | The first name is the owner. The second is the group. |

I check two different parts of the line when I see **Permission denied**.

- **`chmod` changes permissions.** For example, `chmod 600 pavan.txt` leaves read and write access with the owner only. `chmod u+x script.sh` adds execute permission for the owner of an existing script.
- **`chown` changes ownership.** If I accidentally created this practice file as root and the intended user and group are both `ubuntu`, I can run `sudo chown ubuntu:ubuntu pavan.txt`. To change just the owner, use `sudo chown ubuntu pavan.txt`. Check the account with `whoami` and its groups with `id` first.

Run `ls -l pavan.txt` again. If the ownership is already correct, skip `chown`.

## Reading top

```bash
top
```

The CPU and memory lines in the default view describe the whole machine. The rows below them describe individual processes. I start with the `id` value on the CPU line. If it reads `92.0 id`, the CPUs spent about 92% of that interval idle. Then I check which processes used CPU time.

| In the process list | What to look for |
| --- | --- |
| `PID` and `COMMAND` | The process ID and name. Two processes can have the same name, so use the PID to follow one of them. |
| `S` | The state column. An `R` means running or ready to run. An `S` means the process is waiting and can be interrupted. |
| `%CPU` | CPU use since the last refresh. Watch a few refreshes to see if a spike lasts. |
| `RES` and `%MEM` | How much physical memory the process occupies and its share of total RAM. |
| `TIME+` | CPU time the process has accumulated. A process can stay open for hours and use very little CPU time. |

While `top` is open, press **Shift + P** to sort by CPU, **Shift + M** to sort by memory, **1** to switch between the combined and individual CPU views, or **q** to quit.

### Can a process be alive and use almost no CPU?

Run these three lines together in Bash.

```bash
sleep 15 &
pid=$!
top -b -n 2 -d 1 -p "$pid"
```

- `&` starts `sleep` in the background. Bash puts its process ID in `$!`.
- `-p` follows that PID. The CPU and memory summaries still cover the whole machine.
- `-b` prints plain text. `-n 2` gives two readings, and `-d 1` puts one second between them.

Find **sleep** in the second reading. Its state should be `S` and its CPU use should be near zero. It is waiting for a timer. The `sleep` process finishes on its own after 15 seconds.

For a one-time list, run `ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6`. The CPU percentage in `ps` is a lifetime average, so it can look different from the latest reading in `top`.

## More Ubuntu practice

On my EC2 instance, `sudo apt update` ended with **4 packages can be upgraded**. Why were all four still waiting? I had refreshed the package list. Installing the upgrades was a separate step.

- [Check system load, memory and disk space](practice/README.md#1-check-the-kernel-and-load)
- [Find the most frequent server error in a sample log](practice/README.md#4-which-page-failed-most-often)
- [Read the package update message and check Nginx](practice/README.md#5-check-packages-and-services)
