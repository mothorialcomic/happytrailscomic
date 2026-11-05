"""Theme hooks for the latest-comic links on the home page."""

import json
import os

from core import utils


def extra_global_values(comic_folder, comic_info, pages):
    """Publish each comic's latest page metadata beside its generated pages."""
    if not pages:
        return {}

    latest = pages[-1]
    output_path = os.path.join(utils.get_output_dir(), comic_folder, "latest_comic.json")
    os.makedirs(os.path.dirname(output_path) or ".", exist_ok=True)
    with open(output_path, "w", encoding="utf-8") as output_file:
        json.dump(
            {
                "title": latest.title,
                "post_date": latest.post_date,
                "page_name": latest.page_name,
            },
            output_file,
        )

    return {}
