"""Writes src/dna_envimet/envimet-materials.json from the ENVI-met system database.

    python tools/update_materials.py <...>/sys.basedata/database.edb <ENVI-met version>
"""
import json
import os
import sys

# list of the extension: (collections of the database, item offered as DEFAULT)
LISTS = {
    "building": (["walls"], "000000"),
    "greening": (["greening"], " "),        # a blank: no greening
    "soil": (["soilProfiles"], "0200SL"),
    "simple_plant": (["simplePlants"], "0200XY"),
    "plant3d": (["plants3d"], "02OMDS"),
    "source": (["waterSources", "emitters"], "0200FT"),
}


def main(database, version):
    with open(database, encoding="utf-8-sig") as f:
        db = json.load(f)["envimetDatafile"]

    out = {"envimet-lib-version": version}
    for name, (collections, default) in LISTS.items():
        items = [i for c in collections for i in db[c]]
        if default.strip() and default not in {i["id"] for i in items}:
            sys.exit(f"{name}: the default {default} is not in the database")
        # "|" separates the entries of a SketchUp drop-down list
        texts = [" ".join(i["desc"].replace("|", "/").split()) for i in items]
        entries = {}
        for item, text in zip(items, texts):
            key = text if texts.count(text) == 1 else f"{text} ({item['id']})"
            entries[key] = item["id"]
        out[name] = {"DEFAULT": default, **dict(sorted(entries.items()))}
        print(name, len(entries))

    target = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..",
                          "src", "dna_envimet", "envimet-materials.json")
    with open(target, "w", encoding="utf-8", newline="\n") as f:
        json.dump(out, f, ensure_ascii=False, indent=4)
        f.write("\n")


if __name__ == "__main__":
    main(*sys.argv[1:])
