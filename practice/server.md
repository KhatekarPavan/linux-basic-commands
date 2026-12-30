# Three checks on an Ubuntu server

[Linux commands](../README.md) · [Sample log exercise](README.md#4-which-page-failed-most-often)

## 1. The disk has free space but a file won't save

```bash
df -h /
df -i /
findmnt -n -o TARGET,FSTYPE /
du -h --max-depth=1 "$HOME" | sort -hr | head -n 6
```

- In `df -h`, read **Avail**. This is the space left for ordinary writes on the root filesystem.
- In `df -i`, read **IFree**. Many tiny files can use up the available inodes on filesystems such as ext4 while plenty of bytes remain.
- `findmnt` prints the mount point and filesystem type. If the file lives on another mount, run both `df` commands with the directory's actual path.
- `du` measures the home directory and its immediate children. `sort -hr` puts larger human-readable sizes first. The total for the home directory can appear in the list too.

If both space and inodes are available, check the path and permissions. `namei -l "$HOME/linux-practice/notes/pavan.txt"` shows each directory along the way. A missing search permission on a parent directory can prevent access to a readable file.

## 2. Nginx is active but I can't open the page

These commands are for a machine with systemd, Nginx and curl installed. This example expects plain HTTP on local port 80.

```bash
systemctl is-active nginx
systemctl status nginx --no-pager
ss -ltn 'sport = :80'
curl --noproxy '*' -sS --max-time 5 -o /dev/null -w 'HTTP %{http_code}\n' http://127.0.0.1/
```

| Observation | Next check |
| --- | --- |
| The unit is missing | Check `dpkg -s nginx`. An available package in `apt show` may still need installation. |
| The unit failed | Read `journalctl -u nginx -b -n 30 --no-pager` for this boot. |
| There is no listener on port 80 | Review `ss -ltn` for the actual listening ports. |
| The connection succeeds but I get 404 | Check the requested path and the site selected for this host. A server answered. |
| I get 200 locally | Inspect the page body and the address in `ss`. A successful request to loopback only proves the local request worked. |

`ss -ltn` means listening TCP sockets using numeric addresses and ports. A listener bound only to `127.0.0.1` accepts local IPv4 connections. A listener on `0.0.0.0` binds all local IPv4 interfaces.

### Check the last ten minutes

```bash
date
journalctl -u nginx --since '10 minutes ago' --no-pager
tail -n 20 /var/log/nginx/access.log
tail -n 20 /var/log/nginx/error.log
```

The journal shows service messages. The access log records requests. The error log can explain why a request failed. Paths and read permissions vary by installation. To watch new requests, use `tail -f /var/log/nginx/access.log` and stop with **Ctrl + C**.

## 3. Which address is the server using?

```bash
hostname
ip -br address
ip route show default
getent ahostsv4 localhost
```

| Command | What the answer tells me |
| --- | --- |
| `hostname` | The machine's current hostname. On EC2 it can differ from the Name tag. |
| `ip -br address` | Interface names, states and addresses in a compact view. |
| `ip route show default` | The gateway and interface used when no more specific route matches. |
| `getent ahostsv4 localhost` | IPv4 results from the machine's name service, which can include local hosts-file entries. |

For a smaller output, run `ip -br address show dev lo` to see just the loopback interface.

[ss manual](https://man7.org/linux/man-pages/man8/ss.8.html) · [namei manual](https://man7.org/linux/man-pages/man1/namei.1.html)
