# Ubuntu terminal practice

[Back to the command notes](../README.md)

Run each block in the same Bash session. The first three work independently. The log exercise uses a new temporary directory and a small sample file. You can run the exercises without `sudo`.

## 1. Check the kernel and load

```bash
clear
uname -r
nproc
uptime
```

- `uname -r` prints the running kernel release. For the Ubuntu version, use `grep '^PRETTY_NAME=' /etc/os-release`.
- `nproc` counts the processing units available to the current process.
- `uptime` shows how long the system has been running. The last three numbers are load averages over 1, 5 and 15 minutes. They include runnable tasks and tasks in uninterruptible sleep. A load of 1.00 does not mean 1% CPU.

If the one-minute average is higher than the fifteen-minute average, the recent load is above the longer average. Use `top` to see what is running now.

## 2. Check memory and disk space

```bash
clear
free -h
df -h /
```

Find **available** on the `Mem:` row, then **Avail** on the row for `/`. The first is an estimate of usable RAM. The second is space on the root filesystem.

To dig further, run `du -sh .` and `lsblk -o NAME,SIZE,TYPE,MOUNTPOINTS`.

| Question | Where I look |
| --- | --- |
| Can another program fit in RAM? | In `free -h`, **available** estimates how much memory applications can use without swapping. Linux can reclaim some of its cache, so **free** alone can be misleading. |
| Is the root filesystem nearly full? | In `df -h /`, read **Avail** and **Use%** on the row mounted at `/`. |
| How much space does this directory take? | `du -sh .` adds up the disk usage of the current directory and its contents. |
| Which device holds the root filesystem? | In `lsblk`, find `/` in **MOUNTPOINTS** and follow the tree back to its disk. |

One useful difference on EC2 is that a volume can grow before the filesystem does. If the sizes look different, compare the disk and partition in `lsblk` with the filesystem in `df`.

## 3. Follow one process in top

```bash
clear
sleep 15 &
pid=$!
top -b -n 2 -d 1 -p "$pid"
```

Compare the PID in the two readings. In the second reading, look for the following three columns. The exact numbers can vary.

```text
S  %CPU  COMMAND
S   0.0  sleep
```

The first `S` is the state heading. The `S` below it means the process is sleeping.

To try the live view, run `top` on its own and press `q` to come back. For a snapshot, use this command.

```bash
ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6
```

The first line is a heading, followed by up to five processes. The CPU percentage from `ps` is an average over each process's lifetime, so it can differ from a recent reading in `top`.

## 4. Which page failed most often?

The sample below has four fields per line. They are the time, method, path and HTTP status. Try to find which page returned the most server errors and when it last returned 200.

### Make a small log

```bash
lab=$(mktemp -d) && cd "$lab" && mkdir -p logs &&
cat > logs/requests.log <<'LOG'
09:10:00 GET /health 200
09:10:15 GET /reports 503
09:10:16 GET /health 200
09:10:30 GET /favicon.ico 404
09:11:15 GET /reports 503
09:11:20 GET /export 500
09:11:45 GET /reports 200
09:12:00 GET /health 200
LOG
pwd
ls -l logs
```

`mktemp -d` makes a fresh directory for each run. `cat` takes the lines between the two `LOG` markers and writes them to the file through `>`. The times belong to the example.

### Inspect the file

```bash
find . -type f -name '*.log'
wc -l logs/requests.log
head -n 2 logs/requests.log
tail -n 2 logs/requests.log
grep -n ' /reports ' logs/requests.log
```

`wc -l` counts lines. `head` and `tail` show the beginning and end. `grep -n` prints each matching line with its line number. Look for the last status on the reports page.

### Count server errors by path

```bash
awk '$4 ~ /^5[0-9][0-9]$/ {print $3}' logs/requests.log | sort | uniq -c | sort -nr
```

`awk` checks the fourth field for a 5xx status and prints the third field, the path. The first `sort` puts identical paths together because `uniq -c` only counts adjacent matches. The final `sort -nr` puts the largest count first.

<details>
<summary>Check the answer</summary>

```text
      2 /reports
      1 /export
```

The reports page returned 503 twice and then 200 at 09:11:45. The 404 for the icon is a client error, so it drops out of the 5xx count. A successful response tells us the page worked on that request. The sample does not tell us why the earlier requests failed.

</details>

### Save the matching lines and compare sizes

```bash
grep ' /reports ' logs/requests.log > logs/reports.txt
wc -l logs/requests.log logs/reports.txt
du -sh logs
ls -l logs
```

The original file has eight lines. The filtered file has three. The `>` operator replaces the destination file each time. Use `>>` when you want to append instead.

## 5. Check packages and services

```bash
apt list --upgradable
apt show nginx
```

This was the message at the end of `sudo apt update` in my Ubuntu session.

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

Only use this next block when Nginx is already installed and you expect a page on local port 80.

```bash
systemctl is-active nginx
curl -sS -o /dev/null -w 'HTTP %{http_code}\n' --max-time 5 http://127.0.0.1/
journalctl -u nginx -n 20 --no-pager
```

1. `systemctl` reports the service state. An `active` service can still serve the wrong page.
2. `curl` makes a local request to port 80, discards the body and prints the HTTP status. A 404 means a web server answered but could not find the requested page.
3. `journalctl` shows the last 20 entries you can read for the unit. For a specific request, check the Nginx access and error logs too.

If `curl` prints `HTTP 000`, read the accompanying error. No HTTP response code arrived.

## 6. Return to the previous directory

If you ran the log exercise and stayed in its directory, use the following command to return.

```bash
cd -
```

The sample files stay in the temporary folder. To repeat the exercise, start at **Make a small log** again.

For the next step, try [the backup exercise](../lab/README.md), [jobs and processes](jobs.md) or [checking a web server](server.md).

For more detail, open `man top`, `man free` or `man apt`. The [top manual](https://man7.org/linux/man-pages/man1/top.1.html) and [Ubuntu package guide](https://ubuntu.com/server/docs/how-to/software/package-management/) are also available online.
