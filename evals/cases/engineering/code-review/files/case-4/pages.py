from util import slugify, truncate


def page_url(title):
    return "/pages/" + slugify(title)


def page_preview(body):
    return truncate(body, 80)
