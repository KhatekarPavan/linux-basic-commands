# Linux commands

**Pavan Khatekar**  
Ubuntu on AWS EC2

When I ran `sudo apt update` on my EC2 instance, the last line said **4 packages can be upgraded**. So what did I just update? The package list. The four packages were still waiting.

These are my notes on the commands I use in Ubuntu and the parts of the output I check first.

## What am I looking at in `top`?

```bash
top
```

The first few lines describe the whole machine. The rows below them describe individual processes. I start with the `id` value on the CPU line. If it reads `92.0 id`, the CPUs spent about 92% of that interval idle. Then I check which processes used CPU time.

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

## How much room is left?

```bash
free -h
df -h /
du -sh .
lsblk -o NAME,SIZE,TYPE,MOUNTPOINTS
```

| Question | Where I look |
| --- | --- |
| Can another program fit in RAM? | In `free -h`, **available** estimates how much memory applications can use without swapping. Linux can reclaim some of its cache, so **free** alone can be misleading. |
| Is the root filesystem nearly full? | In `df -h /`, read **Avail** and **Use%** on the row mounted at `/`. |
| How much space does this directory take? | `du -sh .` adds up the disk usage of the current directory and its contents. |
| Which device holds the root filesystem? | In `lsblk`, find `/` in **MOUNTPOINTS** and follow the tree back to its disk. |

One useful difference on EC2 is that a volume can grow before the filesystem does. If the sizes look different, compare the disk and partition in `lsblk` with the filesystem in `df`.

## What did I log in to?

```bash
uname -r
nproc
uptime
```

- `uname -r` prints the running kernel release. For the Ubuntu version, use `grep '^PRETTY_NAME=' /etc/os-release`.
- `nproc` counts the processing units available to the current process.
- `uptime` shows how long the system has been running. The last three numbers are load averages over 1, 5 and 15 minutes. They include runnable tasks and tasks in uninterruptible sleep. A load of 1.00 does not mean 1% CPU.

## Where did I put that file?

| Command | What it does |
| --- | --- |
| `whoami` | Prints the effective username. |
| `pwd` | Prints the full path of the current directory. |
| `ls -la` | Shows hidden entries, permissions, owner, size and modification time. |
| `mkdir -p ~/linux-practice/logs` | Creates the directory and any missing parents. Running it again keeps existing files. |
| `cd ~/linux-practice` | Moves into the practice directory. The tilde stands for the home directory. |
| `cd ..` | Moves up one directory. |
| `cd -` | Returns to the previous working directory. |
| `find . -type f -name '*.log'` | Searches below the current directory for log files. Quotes let `find` handle the wildcard. |

## What changed after the package update?

Here is the line from my Ubuntu session.

```text
4 packages can be upgraded. Run 'apt list --upgradable' to see them.
```

| Command | Effect |
| --- | --- |
| `sudo apt update` | Refreshes the local package index from the configured repositories. |
| `apt list --upgradable` | Lists the installed packages for which newer versions are available. |
| `apt show nginx` | Shows package details, including its version and dependencies. |
| `sudo apt upgrade` | Installs available upgrades. Review the proposed changes before confirming. |

The number four came from that session. Another run can show a different count.

## Is the service responding?

For an Ubuntu machine running Nginx under systemd, these checks answer three different questions.

```bash
systemctl is-active nginx
curl -sS -o /dev/null -w 'HTTP %{http_code}\n' --max-time 5 http://127.0.0.1/
journalctl -u nginx -n 20 --no-pager
```

1. `systemctl` reports the service state. An `active` service can still serve the wrong page.
2. `curl` makes a local request to port 80, discards the body and prints the HTTP status. A 404 means a web server answered but could not find the requested page.
3. `journalctl` shows the last 20 entries you can read for the unit. For a specific request, check the Nginx access and error logs too.

For more detail, open `man top`, `man free` or `man apt`. The [top manual](https://man7.org/linux/man-pages/man1/top.1.html) and [Ubuntu package guide](https://ubuntu.com/server/docs/how-to/software/package-management/) are also available online.
