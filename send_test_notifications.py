#!/usr/bin/env python3
# -*- coding: utf-8 -*-

# Sends one test notification of every type (PolicyChange, ActionAlert,
# NewsAndMedia, NewHighScore, SignatureCampaign) to a test device or to a
# booted simulator, to check the push script and how the app handles each one.
#
# Device: goes through send_push_notification.py (FCM HTTP v1), so it tests
# that script too. Pass the device's FCM token with --device; the app prints it
# at launch as "Firebase registration token: ...". The project is the one in the
# service account file (see send_push_notification.py --credentials), and it
# must be the project of the app's GoogleService-Info.plist.
#
# Simulator: a simulator can't get FCM pushes, so this builds the userInfo FCM
# would deliver (aps + gcm.message_id + target/link/time_to_live) and sends it
# with `xcrun simctl push`. No Firebase, no credentials.
#
# Never broadcasts: every message goes to the one device or simulator.
#
# Examples:
#   ./send_test_notifications.py --simulator                    # the only booted simulator
#   ./send_test_notifications.py --simulator 'iPhone 17 Pro' --only ActionAlert NewHighScore
#   ./send_test_notifications.py --device <token> --dry-run     # print the FCM messages
#   ./send_test_notifications.py --device <token> --time_to_live 2m --delay 5

import argparse
import json
import os
import plistlib
import subprocess
import sys
import time
from types import SimpleNamespace

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, SCRIPT_DIR)
sys.dont_write_bytecode = True  # no __pycache__ next to the scripts
import send_push_notification as push  # noqa: E402

BUNDLE_ID = "com.KidsSaveOcean"
SITE = "https://pederhill.wixsite.com/kids-save-ocean/"

# What each type looks like in the test. The link is what the app opens for
# PolicyChange; the others ignore it (NewsAndMedia gets one as the script's
# help suggests).
SAMPLES = {
    "PolicyChange": ("Policy change", "A policy you follow has changed. Tap to read it.", SITE + "hijackpolicy"),
    "ActionAlert": ("Action Alert", "Write a letter today!", None),
    "NewsAndMedia": ("News and media", "New stories from the ocean.", SITE + "updates"),
    "NewHighScore": ("New high score", "Someone is at the top of the Top 10.", None),
    "SignatureCampaign": ("Signature campaign", "A new signature campaign has started.", None),
}


def parse_arguments():
    parser = argparse.ArgumentParser(description="Sends one test notification of every type to a device or simulator.")
    recipient = parser.add_mutually_exclusive_group(required=True)
    recipient.add_argument("--device", metavar="TOKEN", help="FCM registration token of the test device")
    recipient.add_argument("--simulator", nargs="?", const="", metavar="NAME_OR_UDID",
                           help="Booted simulator (name or UDID); without a value, the only booted one")
    parser.add_argument("--only", nargs="+", type=push.parse_target, metavar="TARGET",
                        help="Send only these types (names or old numbers)")
    parser.add_argument("--time_to_live", type=push.parse_time_to_live, default=600,
                        help="How long each stays current: 4d, 1h30m, 2m, 30s (default 10m)")
    parser.add_argument("--no-expiry", action="store_true", help="Send without a time to live")
    parser.add_argument("--delay", type=float, default=3, help="Seconds between notifications (default 3)")
    parser.add_argument("--credentials", help="Service account JSON for --device (see send_push_notification.py)")
    parser.add_argument("--dry-run", action="store_true", help="Print what would be sent, send nothing")
    parser.add_argument("--validate-only", action="store_true", help="--device: FCM checks each message, delivers nothing")
    args = parser.parse_args()
    if args.validate_only and args.device is None:
        parser.error("--validate-only works with --device only")
    return args


def push_args(target, args):
    """The arguments send_push_notification.py would get on the command line."""
    title, text, link = SAMPLES[target]
    return SimpleNamespace(
        target=target, title=f"[Test] {title}", text=text, link=link,
        time_to_live=None if args.no_expiry else args.time_to_live,
        broadcast=False, device=args.device, credentials=args.credentials,
        validate_only=args.validate_only,
    )


# MARK: Device (FCM)

def app_project_id():
    path = os.path.join(SCRIPT_DIR, "GoogleService-Info.plist")
    if not os.path.exists(path):
        return None
    with open(path, "rb") as file:
        return plistlib.load(file).get("PROJECT_ID")


def check_project(path):
    with open(path) as file:
        project = json.load(file)["project_id"]
    app_project = app_project_id()
    if app_project and app_project != project:
        sys.exit(f"The credentials are for {project} but the app's GoogleService-Info.plist is {app_project}; "
                 "the device token won't be found. Pass the matching file with --credentials.")
    return project


def send_to_device(targets, args):
    path = None if args.dry_run else push.credentials_file(args)
    if path:
        print(f"Project: {check_project(path)}")
    failed = []
    for index, target in enumerate(targets):
        if index:
            time.sleep(args.delay)
        message_args = push_args(target, args)
        print(f"\n== {target} ==")
        if args.dry_run:
            print(json.dumps({"message": push.build_message(message_args)}, indent=2, ensure_ascii=False))
        elif not push.send(message_args, path):
            failed.append(target)
    return failed


# MARK: Simulator (simctl)

def booted_simulators():
    output = subprocess.run(["xcrun", "simctl", "list", "devices", "booted", "-j"],
                            check=True, capture_output=True, text=True).stdout
    return [device for devices in json.loads(output)["devices"].values() for device in devices
            if device.get("state") == "Booted"]


def pick_simulator(wanted):
    devices = booted_simulators()
    listing = "\n".join(f"  {d['name']} ({d['udid']})" for d in devices) or "  none"
    if wanted:
        matches = [d for d in devices if wanted in (d["udid"], d["name"])]
    else:
        matches = devices
    if len(matches) == 1:
        return matches[0]
    if not matches:
        sys.exit(f"No booted simulator matches '{wanted}'. Booted:\n{listing}" if wanted
                 else "No simulator is booted. Boot one and install the app first.")
    sys.exit(f"More than one booted simulator matches; pass a name or UDID with --simulator:\n{listing}")


def simulator_payload(target, args, run_id):
    """What FCM delivers to the app as userInfo: the aps the push script sets,
    a gcm.message_id (the app ignores messages without one, and repeats of
    one) and the data keys at the top level."""
    message = push.build_message(push_args(target, args))
    aps = dict(message["apns"]["payload"]["aps"])
    aps["alert"] = {"title": message["notification"]["title"], "body": message["notification"]["body"]}
    payload = {"aps": aps, "gcm.message_id": f"test-{run_id}-{target}", "Simulator Target Bundle": BUNDLE_ID}
    payload.update(message["data"])
    return payload


def send_to_simulator(targets, args):
    device = None if args.dry_run and not args.simulator else pick_simulator(args.simulator)
    if device:
        print(f"Simulator: {device['name']} ({device['udid']})")
    run_id = int(time.time() * 1000)  # ms, so two quick runs get different ids
    failed = []
    for index, target in enumerate(targets):
        if index:
            time.sleep(args.delay)
        payload = simulator_payload(target, args, run_id)
        print(f"\n== {target} ==")
        if args.dry_run:
            print(json.dumps(payload, indent=2, ensure_ascii=False))
            continue
        result = subprocess.run(["xcrun", "simctl", "push", device["udid"], BUNDLE_ID, "-"],
                                input=json.dumps(payload), capture_output=True, text=True)
        print((result.stdout + result.stderr).strip())
        if result.returncode:
            failed.append(target)
    return failed


def main():
    args = parse_arguments()
    targets = [t for t in push.TARGETS if not args.only or t in args.only]
    failed = send_to_device(targets, args) if args.device is not None else send_to_simulator(targets, args)
    if failed:
        sys.exit(f"\nNot sent: {', '.join(failed)}")
    if not args.dry_run:
        print(f"\nSent {len(targets)}: {', '.join(targets)}")


if __name__ == "__main__":
    main()
