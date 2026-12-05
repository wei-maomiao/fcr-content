#!/usr/bin/env python3
"""把 profiles/<id>/pack.json 打包成可下发的内容：
   1) 计算 sha256/size，写进 profiles/<id>/manifest.json
   2) 用 Ed25519 私钥签名，产出 manifest.json.sig
   3) 回填 index.json 里的绝对 raw 链接

用法：
  RAW_BASE=https://raw.githubusercontent.com/<你>/fcr-content/main \
  PROFILE_KEY=/path/to/profile.key python3 tools/build.py
"""
import hashlib, json, os, subprocess, sys, time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RAW_BASE = os.environ.get("RAW_BASE", "https://raw.githubusercontent.com/OWNER/REPO/main").rstrip("/") + "/"
SIGN = os.environ.get("PROFILESIGN", "/root/workspace/fcr-bin/profilesign")
KEY = os.environ.get("PROFILE_KEY", os.path.join(ROOT, "tools", "profile.key"))
TODAY = time.strftime("%Y-%m-%d")


def sha256(p):
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for b in iter(lambda: f.read(65536), b""):
            h.update(b)
    return h.hexdigest()


def main():
    idx_path = os.path.join(ROOT, "index.json")
    idx = json.load(open(idx_path, encoding="utf-8"))
    for item in idx["items"]:
        pid = item["id"]
        pack_rel = f"profiles/{pid}/pack.json"
        pack = os.path.join(ROOT, pack_rel)
        man_rel = f"profiles/{pid}/manifest.json"
        man_path = os.path.join(ROOT, man_rel)
        doc = json.load(open(pack, encoding="utf-8"))
        entry = {
            "id": pid, "vendor": "", "model": "", "platform": "",
            "url": RAW_BASE + pack_rel, "sha256": sha256(pack),
            "size": os.path.getsize(pack), "updated": TODAY,
        }
        man = {"version": 1, "updated": TODAY, "entries": [entry]}
        body = json.dumps(man, ensure_ascii=False, indent=2) + "\n"
        open(man_path, "w", encoding="utf-8").write(body)
        sig = subprocess.check_output([SIGN, "-key", KEY, man_path]).decode().strip()
        open(man_path + ".sig", "w", encoding="utf-8").write(sig + "\n")
        item.update({"manifest": RAW_BASE + man_rel, "sha256": entry["sha256"],
                     "size": entry["size"], "pro": bool(doc.get("pro", item.get("pro", False)))})
        print(f"ok {pid}  {entry['size']}B  {entry['sha256'][:12]}…")
    idx["updated"] = TODAY
    open(idx_path, "w", encoding="utf-8").write(json.dumps(idx, ensure_ascii=False, indent=2) + "\n")


if __name__ == "__main__":
    main()
