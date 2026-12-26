"""Derive an ephemeral XcodeGen spec for runners that predate project.xcproj."""

import json
from pathlib import Path
import re


def settings(obj):
    base = {}
    configs = {}
    for key, value in obj["build-settings"].items():
        match = re.search(r"\[config=(\w+)\]$", key)
        if match:
            configs.setdefault(match[1], {})[key[:match.start()]] = value
        else:
            base[key] = value
    return {"base": base, "configs": configs}


# The project uses JSON with trailing commas.
source = Path("StikDebug.xcodeproj/project.xcproj").read_text(encoding="utf-8")
project = json.loads(re.sub(r",(\s*[\]}])", r"\1", source))
targets = {}
for target in project["targets"]:
    name = target["name"]
    targets[name] = {
        "type": target["product-type"],
        "platform": "iOS",
        "settings": settings(target),
        "sources": [{"path": name, "excludes": ["Info.plist", "idevice"]}],
        "dependencies": [{"target": dep, "embed": True} for dep in target.get("dependencies", [])],
    }
    for product in target.get("package-product-members", []):
        targets[name]["dependencies"].append({
            "package": product["package"],
            "product": product["product-name"],
        })

# Shared files outside the extension's own directory need explicit membership.
for item in project["files"]:
    for membership in item.get("target-membership", []):
        if membership.startswith("KeepAliveWidget/"):
            targets["KeepAliveWidget"]["sources"].append(item["path"])

app = targets["StikDebug"]
app["dependencies"].append({"framework": "StikDebug/idevice/libidevice_ffi.a", "embed": False})
app["scheme"] = {}
packages = {
    pkg["repository"].split("/")[-1].removesuffix(".git"): {
        "url": pkg["repository"],
        "from": pkg["version"]["up-to-next-major-version"],
    }
    for pkg in project["packages"]
}
print(json.dumps({
    "name": "StikDebugCI",
    "settings": settings(project),
    "packages": packages,
    "targets": targets,
}))
