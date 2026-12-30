# Watching a process from start to finish

[Linux commands](../README.md) · [Ubuntu server checks](README.md)

The number in square brackets after a background command is a shell job number. The other number is the process ID. I use the job number inside Bash and the PID with `ps` or `top`.

## Catch the same process twice

Run this as one block in an interactive Bash terminal.

```bash
sleep 5 &
pid=$!
jobs -l
ps -p "$pid" -o pid,ppid,stat,etime,comm
sleep 1
ps -p "$pid" -o pid,ppid,stat,etime,comm
wait "$pid"
echo "Exit status: $?"
```

The PID stays the same. **ETIME** increases while the process waits. **PPID** identifies the parent. The first letter of **STAT** is usually `S` here. A normal finish prints `Exit status: 0`.

`$!` means the last background PID. `$?` means the exit status of the command that just finished. Printing it after another command would report that other command's status.

### Pause and resume a job

In a fresh interactive terminal, run `sleep 60`, then press **Ctrl + Z**. Use `jobs -l` to see the stopped job. If it shows `[1]`, run `bg %1` to continue it in the background and `fg %1` to bring it back. Press **Ctrl + C** to interrupt it. Substitute the actual job number if it differs.

### Stop only the process you started

```bash
sleep 60 &
demo_pid=$!
ps -p "$demo_pid" -o pid,comm
kill -TERM "$demo_pid"
wait "$demo_pid" || echo "The demo was interrupted"
```

This example sends a termination request to its own `sleep` process. Run the lines together. Using the saved PID avoids touching other jobs named `sleep`. Bash may also display a termination message.

## Five seconds of CPU and memory activity

```bash
nproc
uptime
vmstat 1 6
```

The first row gives CPU and I/O averages since boot. Read the next five rows for one-second intervals. The process and memory columns are snapshots.

| Column | Meaning | What I check next |
| --- | --- | --- |
| `r` | Tasks running or ready to run | Compare several samples with `nproc`, then press **Shift + P** in `top`. |
| `si` / `so` | Data moving in from swap or out to swap | Use `free -h` to see available RAM and swap. |
| `us` / `sy` | CPU time spent in user code and kernel code | Check which processes are active while the numbers are high. |
| `id` / `wa` | Idle CPU time and time accounted as I/O wait | Check repeated samples before drawing a conclusion. |

## Commands I keep close

| Command | Why it helps |
| --- | --- |
| `ps -u "$(id -un)" -o pid,stat,comm` | Limits the list to my effective user. |
| `pgrep -x bash` | Lists PIDs whose process name matches `bash` exactly. |
| `pstree -p "$$"` | Shows the current shell and its children with PIDs if `pstree` is installed. |
| `watch -n 2 'df -h /'` | Refreshes the disk report every two seconds. Press **Ctrl + C** to finish. |
| `timeout 2s sleep 10` | Stops this long wait after two seconds. The usual timeout exit status is 124. |
| `date '+%Y-%m-%d %H:%M:%S %Z'` | Shows local time and timezone before comparing log entries. |
| `crontab -l` | Lists the current user's cron entries if cron is installed. A new account may have none. |
| `systemctl list-timers --all` | Shows systemd timers, including their next and last runs, on a systemd host. |

[vmstat manual](https://man7.org/linux/man-pages/man8/vmstat.8.html)
