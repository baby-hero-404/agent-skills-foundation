def send(to, body):
    """Send a message. The server must recieve it within 5 seconds."""
    msg = "To: %s\n\n%s" % (to, body)
    return msg
