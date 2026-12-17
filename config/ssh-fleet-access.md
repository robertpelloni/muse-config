# Fleet SSH access — pink & laptop (standard route for all lanes)

_Written Dec 10, 2026 after a live diagnosis from the main environment.
Canonical copies: `~/workspace/system/ssh-fleet-access.md` and
`~/workspace/system/ssh_config_fleet` (also mirrored to
`C:\Users\hyper\bobbi-system\` on pink and the laptop)._

## TL;DR — use the jump route

```bash
ssh -F /home/hatch/workspace/system/ssh_config_fleet pink   "hostname"
ssh -F /home/hatch/workspace/system/ssh_config_fleet laptop "hostname"
scp -F /home/hatch/workspace/system/ssh_config_fleet -O localfile pink:C:/Users/bobbi/work/
```

`pink` and `laptop` in that config connect **through the Hetzner box**
(ProxyJump). Your only proxy leg is to the box — the route that works from
every environment — and the box → pink/laptop leg rides the tailnet directly
between the machines. Auth to pink/laptop is end-to-end from your own
environment using the `~/.ssh/id_ed25519` already there; the box forwards
bytes and never sees key material. **Do not copy the private key anywhere.**
If your environment lacks `~/.ssh/id_ed25519`,
`~/workspace/scripts/ts-proxy.py`, or the `HTTPS_PROXY` env var, that is a
different defect — report it to main instead of fetching copies.

## Why the direct route fails for lanes (root cause)

The old recipe dials pink directly through the runtime egress proxy:

```
ssh -o ProxyCommand="python3 ~/workspace/scripts/ts-proxy.py %h %p" bobbi@100.65.238.47
```

`ts-proxy.py` opens a TCP connection to the egress proxy named in
`HTTPS_PROXY` on **port 3130** (a tailnet-facing listener; the URL's own port
is 3128 and is ignored by the script) and asks it to `CONNECT` to the target.
When a lane sees **"proxy closed during CONNECT"**, that string is
`ts-proxy.py`'s own exit message: the proxy socket closed *before any CONNECT
response came back*. At that point no bytes have reached pink — pink never
refused anything, and SSH auth (keys) has not started yet. The failure lives
entirely in **that lane environment's egress-proxy → pink leg**.

Evidence gathered Dec 10, 2026 from the main environment (where direct
works):

- Raw CONNECT probes through the proxy returned `200 Connection Established`
  for the box, pink, and the laptop, 2 rounds in a row; direct SSH went
  3/3 (box), 4/4 (pink), 2/2 (laptop). So the script, the key, and pink's SSH
  service are all fine.
- From the box, `tailscale ping 100.65.238.47` answered 3/3 (via DERP relay,
  46–118 ms) and TCP/22 was open on both pink and the laptop. The
  box → pink tailnet leg is healthy and independent of any lane's proxy.
- The jump route went 5/5 (pink 3/3, laptop 2/2) in testing, and the shipped
  `ssh_config_fleet` re-verified 6/6 the same day.

Why one target and not another: each agent environment gets its **own
egress-proxy instance**, and the port-3130 forwarder manifests a failed
upstream dial by simply closing the client connection (no HTTP error). The
box is an always-on server that every environment's proxy dials reliably;
pink is a home Windows PC reached over a DERP relay, and per-environment
proxy/tailnet state (node identity, ACLs, relay path) makes that dial fail
from some environments while succeeding from main. Pink sleep/offline
windows can produce the same symptom occasionally — but note that **when
pink is asleep, no route works**, and the jump route lets you prove which
case you're in (below). The laptop's different symptom — "banner timeout" —
means the tunnel *did* open but SSH never answered; that's the laptop being
asleep or its SSH service lagging, not the proxy.

## If the jump route fails for you — diagnose in this order

1. **Is it just pink being down?** Check from the box, which is always
   reachable:
   ```bash
   ssh -F /home/hatch/workspace/system/ssh_config_fleet hetzner \
     "tailscale ping -c 1 --timeout 5s 100.65.238.47; timeout 8 bash -c 'cat < /dev/null > /dev/tcp/100.65.238.47/22' && echo TCP22_OPEN || echo TCP22_FAIL"
   ```
   No pong / TCP fail → pink is asleep or off the tailnet. Stop; it's a
   pink-side state, not your access. Pong + open → your path is the problem;
   continue.
2. **Probe your own proxy** (prints one CONNECT status per target):
   ```bash
   python3 - <<'EOF'
   import os, socket, urllib.parse, base64
   u = urllib.parse.urlparse(os.environ["HTTPS_PROXY"])
   auth = ""
   if u.username:
       cred = f"{urllib.parse.unquote(u.username)}:{urllib.parse.unquote(u.password or '')}"
       auth = "Proxy-Authorization: Basic " + base64.b64encode(cred.encode()).decode() + "\r\n"
   for host in ["100.111.192.42", "100.65.238.47", "100.93.218.34"]:
       try:
           s = socket.create_connection((u.hostname, 3130), timeout=15)
           s.sendall(f"CONNECT {host}:22 HTTP/1.1\r\nHost: {host}:22\r\n{auth}\r\n".encode())
           s.settimeout(20); buf = b""
           try:
               while b"\r\n" not in buf:
                   chunk = s.recv(1024)
                   if not chunk: buf = b"<CLOSED BY PROXY, NO RESPONSE>"; break
                   buf += chunk
           except socket.timeout: buf = b"<TIMEOUT>"
           print(host, "->", buf.split(b"\r")[0].decode(errors="replace"))
           s.close()
       except Exception as e:
           print(host, "-> ERROR", type(e).__name__, e)
   EOF
   ```
   Box = 200 but pink = CLOSED reproduces the known lane defect — use the
   jump route and report the probe output to main. If even the box is not
   200, your environment's proxy/env is broken in a new way — report the
   output verbatim.
3. **Sanity-check your inputs:** `ls -l ~/.ssh/id_ed25519
   ~/workspace/scripts/ts-proxy.py; echo $HTTPS_PROXY` (expect the proxy URL
   to exist; never print its password in a report — host and port only).

## Working notes for the Windows machines

- Pink's SSH shell lands in **cmd**. For PowerShell, send
  `powershell -NoProfile -EncodedCommand <base64 UTF-16LE>` — raw `$`
  variables get eaten if you inline them through bash. Helper patterns live
  in `~/workspace/scripts/` (`sshpink.sh`, `pinkps.sh`, `runinsession.sh`) —
  note those scripts still use the *direct* route; prefer the `-F` config
  above from lane environments.
- The laptop has **no `python` on PATH** — use PowerShell there.
- GUI/interactive work on pink must run as user `hyper` in his interactive
  session (one-shot scheduled task pattern, see `runinsession.sh`); the
  `bobbi` SSH login is a non-interactive admin shell.
- Host keys: always use `UserKnownHostsFile=/home/hatch/.ssh/known_hosts`
  (already in the config). The sandbox resolver gives bad DNS answers — the
  tailnet IPs in the config are literal on purpose; do not substitute
  hostnames.
