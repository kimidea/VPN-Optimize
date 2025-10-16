# VPN-Optimize — Apple TV+ / VPN utilities (migrated)

This folder contains scripts and documentation migrated from the Codex-Playground workspace that help diagnose and configure VPN / Clash / system proxy for Apple TV+ access.

Included files:

- verify_apple_tv_config.sh  — checks Clash config and proxy/service status
- test_vpn.sh               — quick VPN/proxy IP and Apple TV+ HTTP test
- diagnose_vpn.sh           — extended diagnostics for VPN and Clash
- create_apple_tv_pac.sh    — generate PAC file for Apple TV+ domains
- enable_system_proxy.sh    — enable SOCKS5 system proxy (networksetup)
- disable_proxy.sh          — disable SOCKS5 system proxy
- setup_chrome_proxy.sh     — helper to launch Chrome with proxy or guide to use SwitchyOmega
- start_apple_tv_chrome.sh  — launch Chrome pointed at Apple TV+ via SOCKS5
- test_apple_tv_urls.sh     — batch-test Apple TV related URLs
- VPN_APPLE_TV_FIX.md       — change log and fix summary
- FIX_APPLE_TV_CONNECTION.md — troubleshooting guide
- MACOS_TV_APP_SETUP.md     — how to configure macOS TV app to use proxy/PAC
- README_APPLE_TV.md        — quick-start guide
- FINAL_SOLUTION.md         — final solution summary
- READY_TO_USE.txt          — quick checklist

How to use (local repo only):

```bash
cd VPN-Optimize
./verify_apple_tv_config.sh
./test_vpn.sh
```

Notes:
- This is a local import. No remote push has been performed.
- Review any files for sensitive data (server addresses / tokens) before pushing to a remote repository.

