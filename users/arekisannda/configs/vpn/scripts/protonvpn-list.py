"""List Proton VPN servers from the local cache of the official CLI/app."""

import argparse
import json
import subprocess
import sys
import time
from pathlib import Path

DEFAULT_CACHE = Path.home() / ".cache/Proton/VPN/serverlist.json"
REFRESH_COMMAND = ["protonvpn", "countries", "list"]

SECURE_CORE, TOR, P2P = 1, 2, 4

SORT_KEYS = {
    "load": lambda s: (s["load"], s["score"]),
    "score": lambda s: s["score"],
    "name": lambda s: s["name"],
    "city": lambda s: (s["country"], s["city"], s["load"]),
}


def parse_location(text):
    """Turn US, CH-US or CH- into (entry, exit), using "" for any country."""
    entry, _, exit_ = text.upper().rpartition("-")
    codes = [code for code in (entry, exit_) if code]
    if not codes or not all(len(c) == 2 and c.isalpha() for c in codes):
        raise argparse.ArgumentTypeError(f"'{text}' should look like US, CH-US or CH-")
    return entry, exit_


def parse_args():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument(
        "locations",
        nargs="*",
        metavar="LOCATION",
        type=parse_location,
        help="exit country (US), Secure Core route (CH-US), or "
        "Secure Core entry to anywhere (CH-); default: all",
    )
    p.add_argument("-c", "--city", help="city name contains this text")
    p.add_argument(
        "-t",
        "--type",
        choices=["all", "standard", "secure-core"],
        default="all",
        help="which servers to show (default: all)",
    )
    p.add_argument("--p2p", action="store_true", help="only servers with P2P")
    p.add_argument("--tor", action="store_true", help="only servers with Tor")
    p.add_argument("--free", action="store_true", help="include free servers")
    p.add_argument("--max-load", type=int, metavar="PCT", help="maximum load")
    p.add_argument("-s", "--sort", choices=SORT_KEYS, default="load")
    p.add_argument(
        "-n",
        "--limit",
        type=int,
        default=20,
        help="rows per section, 0 for no limit (default: 20)",
    )
    p.add_argument("--json", action="store_true", help="print JSON")
    p.add_argument(
        "--file", type=Path, help="read this server list instead, without refreshing"
    )

    refresh = p.add_mutually_exclusive_group()
    refresh.add_argument(
        "-r",
        "--refresh",
        action="store_true",
        help="run protonvpn first, whatever the list's age",
    )
    refresh.add_argument(
        "--no-refresh", action="store_true", help="never run protonvpn"
    )
    p.add_argument(
        "--max-age",
        type=int,
        default=60,
        metavar="MIN",
        help="refresh a list older than this (default: 60)",
    )

    args = p.parse_args()
    if args.file and args.refresh:
        p.error("--refresh cannot be used with --file")

    has_entry = [bool(entry) for entry, _ in args.locations]
    if any(has_entry) and args.type == "standard":
        p.error("routes like CH-US only apply to Secure Core servers")
    if has_entry and all(has_entry):
        args.type = "secure-core"  # skip a standard section that is always empty
    return args


def modified(path):
    """Return when path was last changed, or None if it doesn't exist."""
    try:
        return path.stat().st_mtime
    except FileNotFoundError:
        return None


def refresh_cache(path):
    """Ask the Proton VPN CLI to update its server list."""
    before = modified(path)
    print("Refreshing server list...", file=sys.stderr)
    try:
        result = subprocess.run(
            REFRESH_COMMAND,
            stdin=subprocess.DEVNULL,
            capture_output=True,
            text=True,
            timeout=60,
        )
    except FileNotFoundError:
        print("Warning: protonvpn not found, using the existing list", file=sys.stderr)
        return
    except subprocess.TimeoutExpired:
        print("Warning: protonvpn timed out, using the existing list", file=sys.stderr)
        return

    # The CLI can crash on exit after finishing its work, so an error code
    # only matters if the list wasn't updated
    if result.returncode != 0 and modified(path) == before:
        reason = (result.stderr or result.stdout).strip().splitlines()
        print(
            f"Warning: refresh failed: {reason[-1] if reason else 'unknown error'}",
            file=sys.stderr,
        )


def find_server_list(args):
    if args.file:
        return args.file

    changed = modified(DEFAULT_CACHE)
    stale = changed is None or time.time() - changed > args.max_age * 60
    if args.refresh or (stale and not args.no_refresh):
        refresh_cache(DEFAULT_CACHE)

    changed = modified(DEFAULT_CACHE)
    if changed is not None:
        age = int((time.time() - changed) / 60)
        print(f"Server list is {age} min old", file=sys.stderr)
    return DEFAULT_CACHE


def load_servers(path):
    try:
        data = json.loads(path.read_text())
        raw = data["LogicalServers"] if isinstance(data, dict) else data
    except FileNotFoundError:
        sys.exit(f"No server list at {path}. Sign in with: protonvpn signin <username>")
    except (json.JSONDecodeError, KeyError) as err:
        sys.exit(f"Unexpected format in {path}: {err!r}")

    for s in raw:
        features = s.get("Features") or 0
        yield {
            "name": s["Name"],
            "country": (s.get("ExitCountry") or "?").upper(),
            "entry": (s.get("EntryCountry") or "?").upper(),
            "city": s.get("City") or "-",
            "load": s.get("Load") or 0,
            "score": s.get("Score") or 0,
            "online": s.get("Status", 1) == 1,
            "free": s.get("Tier") == 0,
            "secure_core": bool(features & SECURE_CORE),
            "p2p": bool(features & P2P),
            "tor": bool(features & TOR),
        }


def matches_location(s, location):
    entry, exit_ = location
    return (not exit_ or s["country"] == exit_) and (
        not entry or (s["secure_core"] and s["entry"] == entry)
    )


def matches(s, args):
    return (
        s["online"]
        and (args.free or not s["free"])
        and (
            not args.locations
            or any(matches_location(s, loc) for loc in args.locations)
        )
        and (not args.city or args.city.lower() in s["city"].lower())
        and (not args.p2p or s["p2p"])
        and (not args.tor or s["tor"])
        and (args.max_load is None or s["load"] <= args.max_load)
    )


def print_section(title, servers, limit, secure_core):
    shown = servers[:limit] if limit > 0 else servers
    print(f"{title} ({len(shown)} of {len(servers)})")
    if not shown:
        print("  none\n")
        return

    header = ["LOAD", "NAME", "EXIT", "CITY", "P2P", "TOR"]
    if secure_core:
        header.insert(2, "ENTRY")

    rows = [header]
    for s in shown:
        row = [
            f"{s['load']}%",
            s["name"],
            s["country"],
            s["city"],
            "yes" if s["p2p"] else "-",
            "yes" if s["tor"] else "-",
        ]
        if secure_core:
            row.insert(2, s["entry"])
        rows.append(row)

    widths = [max(len(cell) for cell in col) for col in zip(*rows)]
    for row in rows:
        line = "  ".join(cell.ljust(w) for cell, w in zip(row, widths))
        print("  " + line.rstrip())
    print()


def main():
    args = parse_args()
    path = find_server_list(args)
    servers = sorted(
        (s for s in load_servers(path) if matches(s, args)), key=SORT_KEYS[args.sort]
    )

    sections = {
        "standard": [s for s in servers if not s["secure_core"]],
        "secure-core": [s for s in servers if s["secure_core"]],
    }
    if args.type != "all":
        sections = {args.type: sections[args.type]}

    if args.json:
        if args.limit > 0:
            sections = {k: v[: args.limit] for k, v in sections.items()}
        print(json.dumps(sections, indent=2))
        return

    titles = {"standard": "Standard", "secure-core": "Secure Core"}
    for kind, items in sections.items():
        print_section(titles[kind], items, args.limit, kind == "secure-core")


if __name__ == "__main__":
    try:
        main()
    except BrokenPipeError:
        sys.stderr.close()
