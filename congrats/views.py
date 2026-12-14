import os

from django.core.cache import cache
from django.shortcuts import render


def index(request):
    try:
        visits = cache.incr("techcake:visits")
    except ValueError:
        cache.set("techcake:visits", 1)
        visits = 1
    except Exception:
        visits = None

    app_version = os.environ.get("APP_VERSION", "dev")

    return render(
        request,
        "congrats/index.html",
        {
            "visits": visits,
            "app_version": app_version,
        },
    )
