# VPN-Optimize — Apple TV+ / VPN utilities (migrated)
````markdown
# VPN-Optimize — Apple TV+ / VPN utilities (migrated)

This repository collects scripts and documentation moved from the Codex-Playground workspace. They help diagnose and configure a Clash/VPN + system proxy setup so macOS apps and browsers can reach Apple TV+ and related CDNs.

Purpose
- Provide repeatable diagnostics for proxy/clash failures that block Apple TV+ access.
- Provide small utilities to generate PAC files or enable macOS system proxy for testing.

Included files
- `verify_apple_tv_config.sh`  — checks Clash config and proxy/service status
- `test_vpn.sh`               — quick VPN/proxy IP and Apple TV+ HTTP tests
- `diagnose_vpn.sh`           — extended diagnostics for VPN and Clash
- `create_apple_tv_pac.sh`    — generate a PAC file for Apple TV+ domains
- `enable_system_proxy.sh`     — enable SOCKS5/HTTP system proxy (uses `networksetup`)
- `disable_proxy.sh`          — disable system proxy
- `setup_chrome_proxy.sh`     — helper to launch Chrome with a proxy or instructions for SwitchyOmega
- `start_apple_tv_chrome.sh`  — launch Chrome pointed at Apple TV+ via SOCKS5
- `test_apple_tv_urls.sh`     — batch-test Apple TV related URLs
- `VPN_APPLE_TV_FIX.md`       — changelog and fix summary
- `FIX_APPLE_TV_CONNECTION.md` — troubleshooting guide
- `MACOS_TV_APP_SETUP.md`     — how to configure macOS TV app to use proxy/PAC
- `README_APPLE_TV.md`        — quick-start guide
- `FINAL_SOLUTION.md`         — final solution summary (detailed steps taken)
- `READY_TO_USE.txt`          — quick checklist

Quick start (run locally)

```bash
cd /Users/hongjinzhu/Codex-Playground/VPN-Optimize
./verify_apple_tv_config.sh    # check clash config & local proxy ports
./test_vpn.sh                  # verify exit IP and try tv.apple.com URL
```

If you prefer to operate from the cloned repo root in another location, replace the path above with your working clone path.

Security & cleanup notes
- This repository was created by migrating scripts from a local workspace. Review each script before reuse and remove any hard-coded secrets or absolute paths.
- Before sharing, confirm you have removed any private tokens or endpoint credentials.

Remote status
- The repository has been pushed to `git@github.com:kimidea/VPN-Optimize.git` and `main` tracks `origin/main`.

If you want, I can also:
- Add usage examples for each script (I can auto-generate a `USAGE.md`).
- Create a small `CONTRIBUTING.md` describing how to run diagnostics and how to submit fixes.

````

