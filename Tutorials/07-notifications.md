# Local Notifications (NOTIFY)
> Send immediate or scheduled iOS/Mac notifications

The `NOTIFY` vocabulary wraps `UserNotifications` so shmorth scripts can trigger local notifications immediately or after a delay.

## Immediate Notification

```forth
ALSO STRING ALSO NOTIFY
S" iSHMORTH" S" Hello from shmorth!" SEND
PREVIOUS PREVIOUS
```

## Delayed Notification

Schedule a notification `3.0` seconds from now using `AFTER` (requires `FLOAT` for `3.0` or `S>F`):

```forth
ALSO STRING ALSO FLOAT ALSO NOTIFY
S" Reminder" S" Timer finished!" 3 S>F AFTER
PREVIOUS PREVIOUS PREVIOUS
```
