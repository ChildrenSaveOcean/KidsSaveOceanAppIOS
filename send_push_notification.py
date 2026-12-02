#!/Library/Frameworks/Python.framework/Versions/3.10/bin/python3
# -*- coding: utf-8 -*-

#  This script sends the notification to Firebase for our applications.
# The Firebase console notification composer is not good for iOS notifications because there is no opportunity to send two very important parameters:
# - content_available (for manipulating with notification in the background mode of the app) and
# - time_to_live (for limiting some notification by time).
#
# Also important parameter in it is target for detecting the notification type in the app.
#
# - For security reasons, I deleted the api_access_key value.
#   It can be gotten from Firebase -> Project -> Project settings -> Cloud Messaging -> Legacy server key
#
# - Help call:
#  ./send_push_notification.py --help
#
#- Example usage:
#  ./send_push_notification.py --target 1 --title ‘Action Alert’ --text ‘Alert Alert Notification’ --broadcast 1
#
# - For sending notification for all devices I’m subscribing each iOS device, which is registered in the system, to topic “all” (messaging.subscribe(toTopic: "all"))
#   But also it possible to send notification for one devices where you test. (edited)

import argparse
import json
import requests
import re
import time
import os
import google.auth.transport.requests
from google.oauth2 import service_account

# Firebase config
PROJECT_ID = "kids-save-ocean-test" # TODO: Remove -test
SERVICE_ACCOUNT_FILE = "kids-save-ocean-test-9c958999e2db.json" # TODO: Add production json
SCOPES = ["https://www.googleapis.com/auth/firebase.messaging"]

# ------------------ OAuth Helper ------------------
def get_access_token():
    credentials = service_account.Credentials.from_service_account_file(
        SERVICE_ACCOUNT_FILE, scopes=SCOPES
    )
    request = google.auth.transport.requests.Request()
    credentials.refresh(request)
    return credentials.token

# ------------------ Argument Parser ------------------
parser = argparse.ArgumentParser(
    description='''<<< Script for sending push notification for project Kids Save Ocean >>>''',
    epilog="""Usage: ./send_push_notification.py --target 3 --title 'Hello, ocean!' --text 'Exciting news!' --time_to_live '1d' --broadcast 1"""
)

parser.add_argument('--target', type=int, help='Target is a final code word for processing notification in the mobile application.Target can be \
                    PolicyChange (0), ActionAlert (1), NewsAndMedia (2), NewHighScore (3), SignatureCompaign (4)')

parser.add_argument('--title', type=str, help='Title is a title of notification message, will be shown on the top of the notification badge')
parser.add_argument('--text', type=str, help='Notification message body')
parser.add_argument('--device', nargs='?', help='Optional parameter. Put here the device token for sending the notification directly to this device')
parser.add_argument('--time_to_live', nargs='?', help='Optional parameter, print 4d or 2w or 1h or 30s or 5m (min) of actual time the notification. The maximum is 4w or 28d')
parser.add_argument('--broadcast', nargs='?', help='Optional parameter, just call it with any argument for sending notification for all registered deiveces.')
parser.add_argument('--link', nargs='?', help='Optional parameter, type URL link which is supposed to be open by user.')

args = parser.parse_args()

# Target mapping
targets = [ "PolicyChange", "ActionAlert", "NewsAndMedia", "NewHighScore", "SignatureCampaign" ]
time_units = {"w": 604800, "d": 86400, "h": 3600, "m": 60, "s": 1}

# ------------------ TTL Calculation ------------------
time_to_live = 0
if args.time_to_live:
    time_to_live_parsed = re.findall(r"(\d+)([a-zA-Z])", args.time_to_live)
    if time_to_live_parsed:
        number, unit = time_to_live_parsed[0]
        if unit in time_units:
            time_to_live = int(number) * time_units[unit]

# ------------------ Determine Recipient ------------------
if args.broadcast:
    recipient = "/topics/all"
elif args.device:
    recipient = args.device
else:
    raise ValueError("No recipient specified. Use --device or --broadcast.")

# ------------------ Construct Message ------------------
message = {
    "message": {
        "notification": {
            "title": args.title or "",
            "body": args.text or ""
        },
        "data": {
            "target": targets[args.target] if args.target is not None and args.target < len(targets) else "Unknown"
        },
        "android": {
            "priority": "normal",
            "ttl": f"{time_to_live}s" if time_to_live > 0 else None
        },
        "apns": {
            "headers": {
                "apns-priority": "5",
                # APNs drops the notification after this UNIX time.
                "apns-expiration": str(int(time.time()) + time_to_live) if time_to_live > 0 else None
            },
            "payload": {
                "aps": {
                    "content-available": 1,
                    "badge": 1,
                    "sound": "default"
                }
            }
        }
    }
}

# Set token or topic based on recipient
if recipient.startswith("/topics/"):
    message["message"]["topic"] = recipient.split("/topics/")[-1]
else:
    message["message"]["token"] = recipient

# The app expires in-app notifications using this duration (seconds).
if time_to_live > 0:
    message["message"]["data"]["time_to_live"] = str(time_to_live)

# Add optional link
if args.link:
    message["message"]["data"]["link"] = args.link

# Clean None values (Firebase doesn’t like them)
def remove_none(d):
    if isinstance(d, dict):
        return {k: remove_none(v) for k, v in d.items() if v is not None}
    return d

message = remove_none(message)

# ------------------ Send Request ------------------
access_token = get_access_token()
url = f"https://fcm.googleapis.com/v1/projects/{PROJECT_ID}/messages:send"
headers = {
    "Authorization": f"Bearer {access_token}",
    "Content-Type": "application/json; UTF-8"
}

response = requests.post(url, headers=headers, json=message)

# ------------------ Print Response ------------------
print("Response Code:", response.status_code)
print("Response Body:")
print(response.text)
