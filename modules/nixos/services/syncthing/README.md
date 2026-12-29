# Syncthing

## Troubleshooting

### A device doesn't sync with gvps (`tailnetOnly` hosts)

A `tailnetOnly` host has global discovery, local discovery, relaying and NAT
traversal disabled, so a `dynamic` address isn't enough to find it. Other
devices may still sync with each other, because they keep discovery enabled.

Set the tailnet address on **both** sides, under the remote device's
**Edit → Advanced → Addresses**:

| On                  | Edit device | Address                 |
| ------------------- | ----------- | ----------------------- |
| phone               | `gvps`      | `tcp://100.64.0.4:22000` |
| gvps                | `gpoco`     | `tcp://100.64.0.1:22000` |

Use `tailscale status` to find the addresses of other devices. Addresses set in
the web UI are kept, because the module doesn't override devices. The discovery
and relaying checkboxes are set by the module, so enabling them in the web UI
doesn't last.

### Still not connecting

1. Check that Tailscale works on both devices: `tailscale ping --tsmp <ip>`.
2. Check that Syncthing is running on the other device. On Android, the app's
   run conditions or battery restrictions can stop it.
3. Check that the port is open: `timeout 5 bash -c '</dev/tcp/<ip>/22000'`.
   "Connection refused" means nothing is listening.
4. Check that each side has added the other's device ID and shares the folder.

If Tailscale itself fails between two devices (discovery pings work but
`--tsmp` times out), see the headscale capability version bug, fixed in
headscale 0.29.8: <https://github.com/juanfont/headscale/issues/3745>.
