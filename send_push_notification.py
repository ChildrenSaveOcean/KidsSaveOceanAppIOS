#!/usr/bin/env python3
# -*- coding: utf-8 -*-

# Sends a push notification to the KidsSaveOcean (FateChanger) apps through the
# Firebase Cloud Messaging HTTP v1 API.
#
# The Firebase console composer can't set what the iOS app relies on:
# - content-available, so the app records the notification in the background,
# - time to live, so the app drops the badge when the notification expires,
# - target, which tells the app which screen the notification is about.
#
# Credentials: a Firebase service account JSON (Firebase -> Project settings ->
# Service accounts -> Generate new private key). The project to send to is the
# one in that file, so pass the test or the production file with --credentials.
# Never commit these files (.gitignore has kids-save-ocean-*.json).
# Without --credentials the script uses $GOOGLE_APPLICATION_CREDENTIALS, or the
# only kids-save-ocean-*.json next to this script.
#
# Every iOS device subscribes to the topic "all" (messaging.subscribe(toTopic:)),
# so --broadcast reaches every installed app. --device sends to one FCM token.
#
# Requirements: Python 3.9+, `pip3 install requests google-auth`.
#
# Examples:
#   ./send_push_notification.py --target ActionAlert --title 'Action Alert' --text 'Write today' --broadcast
#   ./send_push_notification.py --target 3 --title 'Hello, ocean!' --text 'New high score' --time_to_live 1d --device <token>
#   ./send_push_notification.py ... --dry-run          # print the message, send nothing
#   ./send_push_notification.py ... --validate-only    # FCM checks the message, delivers nothing

import argparse
import glob
import json
import os
import re
import sys
import time

# The app's NotificationTarget raw values; the index is the old numeric code.
TARGETS = ["PolicyChange", "ActionAlert", "NewsAndMedia", "NewHighScore", "SignatureCampaign"]
TIME_UNITS = {"w": 604800, "d": 86400, "h": 3600, "m": 60, "s": 1}
MAX_TIME_TO_LIVE = 28 * 86400  # FCM keeps a message at most 4 weeks.
SCOPES = ["https://www.googleapis.com/auth/firebase.messaging"]
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))


def parse_target(value):
    """A target name (ActionAlert) or its old number (1)."""
    if value.isdigit() and int(value) < len(TARGETS):
        return TARGETS[int(value)]
    for name in TARGETS:
        if name.lower() == value.lower():
            return name
    choices = ", ".join(f"{name} ({index})" for index, name in enumerate(TARGETS))
    raise argparse.ArgumentTypeError(f"unknown target '{value}', use one of: {choices}")


def parse_time_to_live(value):
    """'4d', '2w', '1h30m', '90s' or plain seconds, at most 4 weeks."""
    text = value.strip().lower()
    if text.isdigit():
        seconds = int(text)
    else:
        parts = re.findall(r"(\d+)\s*([wdhms])", text)
        if not parts or re.sub(r"\d+\s*[wdhms]", "", text).strip():
            raise argparse.ArgumentTypeError(f"can't read time to live '{value}', use e.g. 4d, 2w, 1h30m, 5m, 30s")
        seconds = sum(int(number) * TIME_UNITS[unit] for number, unit in parts)
    if not 0 < seconds <= MAX_TIME_TO_LIVE:
        raise argparse.ArgumentTypeError("time to live must be more than 0 and at most 4w (28d)")
    return seconds


def parse_arguments():
    parser = argparse.ArgumentParser(
        description="Sends a push notification to the Kids Save Ocean apps.",
        epilog="Example: ./send_push_notification.py --target ActionAlert --title 'Hello, ocean!' "
               "--text 'Exciting news!' --time_to_live 1d --broadcast",
    )
    parser.add_argument("--target", required=True, type=parse_target,
                        help="What the notification is about: " +
                             ", ".join(f"{name} ({index})" for index, name in enumerate(TARGETS)))
    parser.add_argument("--title", required=True, help="Notification title")
    parser.add_argument("--text", required=True, help="Notification body")
    parser.add_argument("--link", help="URL the app opens for this notification (PolicyChange, NewsAndMedia)")
    parser.add_argument("--time_to_live", type=parse_time_to_live,
                        help="How long the notification stays current: 4d, 2w, 1h30m, 5m, 30s (at most 4w)")

    recipient = parser.add_mutually_exclusive_group(required=True)
    recipient.add_argument("--broadcast", nargs="?", const=True, default=False,
                           help="Send to every installed app (topic 'all')")
    recipient.add_argument("--device", help="FCM registration token of one device")

    parser.add_argument("--credentials", help="Service account JSON; its project is the one the notification goes to")
    parser.add_argument("--dry-run", action="store_true", help="Print the message and send nothing")
    parser.add_argument("--validate-only", action="store_true", help="Ask FCM to check the message without delivering it")
    parser.add_argument("--yes", action="store_true", help="Don't ask before broadcasting")
    return parser.parse_args()


def build_message(args, now=None):
    """The FCM v1 message. The app reads data.target, data.link and
    data.time_to_live; FCM adds gcm.message_id, which the app uses to skip repeats."""
    now = int(time.time()) if now is None else now
    data = {"target": args.target}
    if args.link:
        data["link"] = args.link
    if args.time_to_live:
        data["time_to_live"] = str(args.time_to_live)

    apns_headers = {"apns-priority": "10"}  # 10 = show the alert now; 5 lets iOS delay it.
    android = {"priority": "normal"}
    if args.time_to_live:
        apns_headers["apns-expiration"] = str(now + args.time_to_live)  # APNs drops it after this UNIX time.
        android["ttl"] = f"{args.time_to_live}s"

    message = {
        "notification": {"title": args.title, "body": args.text},
        "data": data,
        "android": android,
        "apns": {
            "headers": apns_headers,
            "payload": {"aps": {
                "content-available": 1,  # Lets the app record it while in the background.
                "badge": 1,              # The app sets the real count once it runs.
                "sound": "default",
            }},
        },
    }
    if args.broadcast:
        message["topic"] = "all"
    else:
        message["token"] = args.device
    return message


def credentials_file(args):
    if args.credentials:
        return args.credentials
    if os.environ.get("GOOGLE_APPLICATION_CREDENTIALS"):
        return os.environ["GOOGLE_APPLICATION_CREDENTIALS"]
    files = sorted(glob.glob(os.path.join(SCRIPT_DIR, "kids-save-ocean-*.json")))
    if len(files) == 1:
        return files[0]
    found = ", ".join(os.path.basename(f) for f in files) or "none"
    sys.exit(f"Pass the service account JSON with --credentials (kids-save-ocean-*.json found: {found}).")


def send(args, path):
    import requests
    import google.auth.transport.requests
    from google.oauth2 import service_account

    with open(path) as file:
        project_id = json.load(file)["project_id"]
    credentials = service_account.Credentials.from_service_account_file(path, scopes=SCOPES)
    credentials.refresh(google.auth.transport.requests.Request())

    # Built only now, after the prompt and sign-in, so the time spent there
    # doesn't eat into the APNs expiration.
    body = {"message": build_message(args)}
    if args.validate_only:
        body["validate_only"] = True
    response = requests.post(
        f"https://fcm.googleapis.com/v1/projects/{project_id}/messages:send",
        headers={"Authorization": f"Bearer {credentials.token}", "Content-Type": "application/json; UTF-8"},
        json=body,
        timeout=30,
    )
    print(f"Project: {project_id}")
    print("Response Code:", response.status_code)
    print("Response Body:")
    print(response.text)
    return response.ok


def main():
    args = parse_arguments()

    if args.dry_run:
        print(json.dumps({"message": build_message(args)}, indent=2, ensure_ascii=False))
        return

    path = credentials_file(args)
    if args.broadcast and not args.validate_only and not args.yes:
        with open(path) as file:
            project_id = json.load(file)["project_id"]
        answer = input(f"Send '{args.title}' to every device in {project_id}? [y/N] ")
        if answer.strip().lower() not in ("y", "yes"):
            sys.exit("Not sent.")

    if not send(args, path):
        sys.exit(1)


if __name__ == "__main__":
    main()
