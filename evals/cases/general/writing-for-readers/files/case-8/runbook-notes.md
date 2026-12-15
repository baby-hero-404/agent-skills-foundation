# Disk alert (notes from the last incident)

When the disk alert fires on a web host, the first thing to do is log in to the host and check disk usage with `df -h /var`. If usage is 90% or more, force a log rotation with `logrotate -f /etc/logrotate.conf` and then check usage again. If it is still 90% or more after the rotation, page Lan, who owns storage, and leave the alert open. If the rotation brought it below 90%, close the alert and write in it what you did. If usage was already below 90% when you first checked, the alert was a false alarm: close it and add a note saying so.
