#!/usr/bin/env python3
"""FINAL submit for citizenshiptest ONLY (com.roidnet.citizenshiptest,
Apple 6839986972), authorized by Muhammad 2026-12-29.

Modes (MODE env):
  apple-assets  attach build 12, replace iPhone+iPad screenshots (10 each,
                6 live locales), upload+place header/search, read back.
  play          Data Safety POST (204), one edit: AAB code 12 upload,
                listings+images (7 live locales), production 1.1.0
                completed with release notes, validate, commit sending
                for review, independent read-back in a new edit.
  apple-submit  cancel old UNRESOLVED_ISSUES submission, wait COMPLETE,
                one reviewSubmission with version + 5 IAP versions +
                subscription version + group version, submit, read back.
  verify        read-only Apple + Play + RevenueCat summary.
No price/territory changes. Never prints secret values.
"""
import os, sys, time, json, base64, hashlib, struct, csv, io
import requests

MODE = os.environ.get("MODE", "verify")
BUNDLE = PACKAGE = "com.roidnet.citizenshiptest"
APPLE_ID = "6839986972"
VERSION_ID = "31c86419-3e5d-4213-9440-1558b90bd33b"
BUILD12_ID = "e750604b-2b3d-4c41-9898-2a14564d944d"
OLD_SUB = "d7632a49-2a65-4b72-9e40-f16666a31d21"
RC_PROJECT = "projb5347d37"
PHONE, EMAIL, SITE = "+905510185488", "info@roidnet.com", "https://roidnet.com"
# live ASC locale -> repo v4 dir
APPLE_LOC = {"ar-SA": "ar-SA", "en-GB": "en-US", "es-MX": "es-MX",
             "hi": "hi", "vi": "vi", "zh-Hans": "zh-Hans"}
# live Play locale -> (repo text suffix, repo v4 play dir)
PLAY_LOC = {"en-US": ("en", "en-US"), "ar": ("ar", "ar"),
            "es-US": ("es", "es-US"), "zh-CN": ("zh", "zh-CN"),
            "vi": ("vi", "vi"), "fil": ("tl", "fil"), "hi-IN": ("hi", "hi-IN")}
EXPECTED = {"pro_yearly": "19.99", "pass_1month": "9.99", "pass_1week": "4.99",
            "pro_lifetime": "29.99", "pro_lifetime_welcome": "17.99",
            "premium_onetime": "9.99"}


def png_size(path):
    with open(path, "rb") as f:
        head = f.read(24)
    assert head[:8] == b"\x89PNG\r\n\x1a\n", path
    return struct.unpack(">II", head[16:24])


def read_repo(path):
    with open(path, encoding="utf-8") as f:
        return f.read().strip()


# ---------------- Apple ----------------
class ASC:
    def __init__(self):
        import jwt
        key = os.environ.get("ASC_KEY_P8", "").strip()
        assert key, "ASC_KEY_P8 missing"
        if "BEGIN PRIVATE KEY" not in key:
            try:
                key = base64.b64decode(key).decode()
            except Exception:
                key = key.replace("\\n", "\n")
        self.key, self.jwt = key, jwt

    def tok(self):
        now = int(time.time())
        return self.jwt.encode(
            {"iss": os.environ["ASC_ISSUER_ID"], "iat": now, "exp": now + 900,
             "aud": "appstoreconnect-v1"}, self.key, algorithm="ES256",
            headers={"kid": os.environ["ASC_KEY_ID"], "typ": "JWT"})

    def call(self, m, path, body=None, quiet=False, **params):
        r = requests.request(
            m, "https://api.appstoreconnect.apple.com" + path,
            headers={"Authorization": "Bearer " + self.tok(),
                     "Content-Type": "application/json"},
            params=params or None,
            data=None if body is None else json.dumps(body), timeout=120)
        if not quiet:
            print("ASC", m, path, "->", r.status_code, flush=True)
        if r.status_code == 429:
            print("RATE_LIMIT_STOP"); sys.exit(3)
        if r.status_code >= 300:
            print(r.text[:1500], flush=True)
        try:
            return r.status_code, (r.json() if r.content else {})
        except Exception:
            return r.status_code, {}

    def getall(self, path, **params):
        out, url, first = [], path, True
        while url:
            if first:
                _, d = self.call("GET", url, quiet=True, **params); first = False
            else:
                r = requests.get(url, headers={"Authorization": "Bearer " + self.tok()},
                                 timeout=120)
                d = r.json() if r.content else {}
            if isinstance(d.get("data"), list):
                out += d["data"]
            url = (d.get("links") or {}).get("next")
        return out


def apple_guard(asc):
    st, d = asc.call("GET", "/v1/apps", **{"filter[bundleId]": BUNDLE})
    assert d.get("data") and d["data"][0]["id"] == APPLE_ID, "app guard failed"
    st, d = asc.call("GET", f"/v1/appStoreVersions/{VERSION_ID}")
    a = d["data"]["attributes"]
    print("VERSION", a.get("versionString"), a.get("appStoreState"),
          "releaseType=", a.get("releaseType"), "copyright=", repr(a.get("copyright")))
    assert a.get("versionString") == "1.1.0"
    return a


def apple_summary(asc, label):
    va = apple_guard(asc)
    st, bd = asc.call("GET", f"/v1/appStoreVersions/{VERSION_ID}/build")
    b = bd.get("data") or {}
    print(label, "BUILD", b.get("id"), (b.get("attributes") or {}).get("version"),
          (b.get("attributes") or {}).get("processingState"))
    st, rd = asc.call("GET", f"/v1/appStoreVersions/{VERSION_ID}/appStoreReviewDetail")
    da = (rd.get("data") or {}).get("attributes") or {}
    print(label, "REVIEW phone=", da.get("contactPhone"), "email=", da.get("contactEmail"),
          "notes_len=", len(da.get("notes") or ""))
    for i in asc.getall(f"/v1/apps/{APPLE_ID}/appInfos", **{"limit": 10}):
        print(label, "APPINFO", i["attributes"].get("state"),
              i["attributes"].get("appStoreAgeRating"))
    locs = asc.getall(f"/v1/appStoreVersions/{VERSION_ID}/appStoreVersionLocalizations",
                      **{"limit": 50})
    for loc in locs:
        locale = loc["attributes"].get("locale")
        counts = {}
        for s in asc.getall(f"/v1/appStoreVersionLocalizations/{loc['id']}/appScreenshotSets",
                            **{"limit": 20}):
            shots = asc.getall(f"/v1/appScreenshotSets/{s['id']}/appScreenshots",
                               **{"limit": 20})
            comp = [x for x in shots if ((x["attributes"].get("assetDeliveryState") or {})
                                         .get("state") == "COMPLETE")]
            dims = sorted({(x["attributes"].get("imageAsset") or {}).get("width") and
                           f"{x['attributes']['imageAsset']['width']}x"
                           f"{x['attributes']['imageAsset']['height']}" for x in comp} - {None})
            counts[s["attributes"].get("screenshotDisplayType")] = \
                f"{len(comp)}/{len(shots)} {dims}"
        placements = asc.getall(f"/v1/appStoreVersionLocalizations/{loc['id']}/placements",
                                **{"limit": 100})
        ptypes = {}
        for p in placements:
            t = p["attributes"].get("placementType")
            ptypes[t] = ptypes.get(t, 0) + 1
        print(label, "LOC", locale, "shots=", json.dumps(counts),
              "placements=", json.dumps(ptypes))
    terr = asc.getall(f"/v2/appAvailabilities/{APPLE_ID}/territoryAvailabilities",
                      **{"limit": 200})
    print(label, "TERRITORIES total=", len(terr),
          "available=", sum(1 for t in terr if t["attributes"].get("available")))
    for p in asc.getall(f"/v1/apps/{APPLE_ID}/inAppPurchasesV2", **{"limit": 50}):
        print(label, "IAP", p["attributes"].get("productId"), p["attributes"].get("state"))
    for g in asc.getall(f"/v1/apps/{APPLE_ID}/subscriptionGroups", **{"limit": 20}):
        for sub in asc.getall(f"/v1/subscriptionGroups/{g['id']}/subscriptions",
                              **{"limit": 50}):
            print(label, "SUB", sub["attributes"].get("productId"),
                  sub["attributes"].get("state"), "group=", g["id"])
    for rs in asc.getall(f"/v1/apps/{APPLE_ID}/reviewSubmissions",
                         **{"filter[platform]": "IOS", "limit": 20}):
        items = asc.getall(f"/v1/reviewSubmissions/{rs['id']}/items", **{"limit": 50})
        print(label, "SUBMISSION", rs["id"], rs["attributes"].get("state"),
              "items=", len(items),
              [it["attributes"].get("state") for it in items])
    return va, locs


def upload_ops(ops, data):
    for op in ops or []:
        hdrs = {h["name"]: h["value"] for h in op.get("requestHeaders") or []}
        chunk = data[op["offset"]:op["offset"] + op["length"]]
        r = requests.request(op["method"], op["url"], headers=hdrs,
                             data=chunk, timeout=300)
        assert r.status_code < 300, f"upload part {r.status_code} {r.text[:300]}"


def apple_assets(asc):
    apple_guard(asc)
    # attach build 12
    st, d = asc.call("PATCH", f"/v1/appStoreVersions/{VERSION_ID}/relationships/build",
                     {"data": {"type": "builds", "id": BUILD12_ID}})
    print("ATTACH_BUILD12", st)
    st, bd = asc.call("GET", f"/v1/appStoreVersions/{VERSION_ID}/build")
    b = bd.get("data") or {}
    print("ATTACHED", b.get("id"), (b.get("attributes") or {}).get("version"),
          (b.get("attributes") or {}).get("processingState"))
    assert b.get("id") == BUILD12_ID

    locs = {l["attributes"]["locale"]: l for l in asc.getall(
        f"/v1/appStoreVersions/{VERSION_ID}/appStoreVersionLocalizations", **{"limit": 50})}
    assert set(locs) == set(APPLE_LOC), f"live locales {sorted(locs)}"

    pending = []  # screenshot ids to poll
    for locale, repo_dir in APPLE_LOC.items():
        loc = locs[locale]
        sets = {s["attributes"]["screenshotDisplayType"]: s for s in asc.getall(
            f"/v1/appStoreVersionLocalizations/{loc['id']}/appScreenshotSets",
            **{"limit": 20})}
        for display, kind, size in (("APP_IPHONE_67", "iphone", (1290, 2796)),
                                    ("APP_IPAD_PRO_129", "ipad", (2048, 2732))):
            files = [f"store/frames/v4/apple/{repo_dir}/{kind}/{n:02d}.png"
                     for n in range(1, 11)]
            for f in files:
                assert png_size(f) == size, (f, png_size(f))
            sset = sets.get(display)
            if not sset:
                st, d = asc.call("POST", "/v1/appScreenshotSets", {"data": {
                    "type": "appScreenshotSets",
                    "attributes": {"screenshotDisplayType": display},
                    "relationships": {"appStoreVersionLocalization": {"data": {
                        "type": "appStoreVersionLocalizations", "id": loc["id"]}}}}})
                assert st < 300, f"create set {locale} {display}"
                sset = d["data"]
            existing = asc.getall(f"/v1/appScreenshotSets/{sset['id']}/appScreenshots",
                                  **{"limit": 20})
            want_names = [f"v4-{locale}-{kind}-{n:02d}.png" for n in range(1, 11)]
            if [x["attributes"].get("fileName") for x in existing] == want_names and all(
                    ((x["attributes"].get("assetDeliveryState") or {}).get("state")
                     == "COMPLETE") for x in existing):
                print("SHOTS_SKIP_COMPLETE", locale, display, 10)
                continue
            for x in existing:
                st, _ = asc.call("DELETE", f"/v1/appScreenshots/{x['id']}", quiet=True)
                print("SHOT_DELETE_OLD", locale, display,
                      x["attributes"].get("fileName"), st)
            new_ids = []
            for f, name in zip(files, want_names):
                data = open(f, "rb").read()
                st, d = asc.call("POST", "/v1/appScreenshots", {"data": {
                    "type": "appScreenshots",
                    "attributes": {"fileName": name, "fileSize": len(data)},
                    "relationships": {"appScreenshotSet": {"data": {
                        "type": "appScreenshotSets", "id": sset["id"]}}}}}, quiet=True)
                assert st < 300, f"reserve shot {name} {st}"
                sid = d["data"]["id"]
                upload_ops(d["data"]["attributes"].get("uploadOperations"), data)
                st, d = asc.call("PATCH", f"/v1/appScreenshots/{sid}", {"data": {
                    "type": "appScreenshots", "id": sid,
                    "attributes": {"uploaded": True,
                                   "sourceFileChecksum": hashlib.md5(data).hexdigest()}}},
                    quiet=True)
                assert st < 300, f"commit shot {name} {st}"
                new_ids.append(sid)
                print("SHOT_UPLOADED", name, len(data), flush=True)
            st, _ = asc.call("PATCH",
                             f"/v1/appScreenshotSets/{sset['id']}/relationships/appScreenshots",
                             {"data": [{"type": "appScreenshots", "id": i}
                                       for i in new_ids]})
            print("SHOTS_ORDER", locale, display, st)
            pending += new_ids

    # header + search via Asset Library
    st, d = asc.call("GET", f"/v1/apps/{APPLE_ID}/assetLibrary")
    lib_id = (d.get("data") or {}).get("id") or APPLE_ID
    print("ASSET_LIBRARY", lib_id)
    for locale, repo_dir in APPLE_LOC.items():
        loc = locs[locale]
        for ptype, fname, size in (
                ("PRODUCT_PAGE_HEADER_ASSET", "header.png", (3840, 1646)),
                ("APP_STORE_SEARCH_RESULTS_ASSET", "search.png", (3840, 2560))):
            path = f"store/frames/v4/apple/{repo_dir}/{fname}"
            assert png_size(path) == size, (path, png_size(path))
            data = open(path, "rb").read()
            ref = f"citizen-v4-{locale}-{fname}-{hashlib.md5(data).hexdigest()[:12]}"
            placements = asc.getall(
                f"/v1/appStoreVersionLocalizations/{loc['id']}/placements",
                **{"limit": 100, "include": "image"})
            # included images are not returned by getall; check via image placements below
            mine = [p for p in placements
                    if p["attributes"].get("placementType") == ptype]
            # find existing library image with our referenceName
            imgs = asc.getall(f"/v1/appAssetLibraries/{lib_id}/images",
                              **{"limit": 200, "filter[referenceName]": ref})
            img = imgs[0] if imgs else None
            if img and img["attributes"].get("state") == "AWAITING_UPLOAD":
                # bytes were PUT but commit failed (401 seen 2026-12-29); retry commit
                st, d = asc.call("PATCH", f"/v1/appAssetLibraryImages/{img['id']}",
                                 {"data": {"type": "appAssetLibraryImages",
                                           "id": img["id"],
                                           "attributes": {"uploaded": True}}})
                print("CREATIVE_RECOMMIT", ref, st)
                for i in range(30):
                    st, d = asc.call("GET", f"/v1/appAssetLibraryImages/{img['id']}",
                                     quiet=True)
                    state = (d.get("data") or {}).get("attributes", {}).get("state")
                    if state in ("PREPARE_FOR_SUBMISSION", "APPROVED",
                                 "READY_FOR_REVIEW", "FAILED"):
                        break
                    time.sleep(10)
                print("CREATIVE_RECOMMIT_STATE", ref, state)
                if state in ("PREPARE_FOR_SUBMISSION", "APPROVED", "READY_FOR_REVIEW"):
                    img["attributes"]["state"] = state
                else:
                    for p in mine:
                        asc.call("DELETE", f"/v1/appAssetLibraryPlacements/{p['id']}")
                    asc.call("DELETE", f"/v1/appAssetLibraryImages/{img['id']}")
                    img, mine = None, []
            if img and mine and img["attributes"].get("state") in (
                    "PREPARE_FOR_SUBMISSION", "APPROVED", "READY_FOR_REVIEW"):
                placed = asc.getall(f"/v1/appAssetLibraryImages/{img['id']}/placements",
                                    **{"limit": 50})
                if any(p["id"] in {m["id"] for m in mine} for p in placed):
                    print("CREATIVE_SKIP_PLACED", locale, ptype, img["id"],
                          img["attributes"].get("state"))
                    continue
            if not img:
                st, d = asc.call("POST", "/v1/appAssetLibraryImages", {"data": {
                    "type": "appAssetLibraryImages",
                    "attributes": {"fileName": f"{locale}-{fname}",
                                   "fileSize": len(data),
                                   "category": "CREATIVE_ASSETS",
                                   "referenceName": ref},
                    "relationships": {"assetLibrary": {"data": {
                        "type": "appAssetLibraries", "id": lib_id}}}}})
                assert st < 300, f"reserve creative {ref}"
                img = d["data"]
                upload_ops(img["attributes"].get("uploadOperations"), data)
                st, d = asc.call("PATCH", f"/v1/appAssetLibraryImages/{img['id']}",
                                 {"data": {"type": "appAssetLibraryImages",
                                           "id": img["id"],
                                           "attributes": {"uploaded": True}}})
                print("CREATIVE_COMMIT", ref, st)
            # poll until processed
            for i in range(40):
                st, d = asc.call("GET", f"/v1/appAssetLibraryImages/{img['id']}",
                                 quiet=True)
                state = (d.get("data") or {}).get("attributes", {}).get("state")
                if state in ("PREPARE_FOR_SUBMISSION", "APPROVED", "READY_FOR_REVIEW"):
                    break
                if state == "FAILED":
                    print("CREATIVE_FAILED", ref, json.dumps(d)[:1000]); break
                time.sleep(10)
            print("CREATIVE_STATE", ref, img["id"], state)
            for p in mine:
                st, _ = asc.call("DELETE", f"/v1/appAssetLibraryPlacements/{p['id']}")
                print("PLACEMENT_DELETE_OLD", locale, ptype, p["id"], st)
            body = {"data": {"type": "appAssetLibraryPlacements",
                             "attributes": {"placementType": ptype,
                                            "placementGroup": "DEFAULT_PROFILE"},
                             "relationships": {
                                 "image": {"data": {"type": "appAssetLibraryImages",
                                                    "id": img["id"]}},
                                 "appStoreVersionLocalization": {"data": {
                                     "type": "appStoreVersionLocalizations",
                                     "id": loc["id"]}}}}}
            st, d = asc.call("POST", "/v1/appAssetLibraryPlacements", body)
            if st >= 300:
                body["data"]["attributes"].pop("placementGroup")
                st, d = asc.call("POST", "/v1/appAssetLibraryPlacements", body)
            print("PLACEMENT_CREATE", locale, ptype, st,
                  (d.get("data") or {}).get("id"))

    # poll screenshots COMPLETE
    deadline = time.time() + 900
    remaining = set(pending)
    while remaining and time.time() < deadline:
        time.sleep(15)
        for sid in list(remaining):
            st, d = asc.call("GET", f"/v1/appScreenshots/{sid}", quiet=True)
            state = ((d.get("data") or {}).get("attributes", {})
                     .get("assetDeliveryState") or {}).get("state")
            if state == "COMPLETE":
                remaining.discard(sid)
            elif state == "FAILED":
                print("SHOT_FAILED", sid, json.dumps(d)[:800])
                remaining.discard(sid)
        print("SHOTS_POLL remaining=", len(remaining), flush=True)
    apple_summary(asc, "APPLE_ASSETS_RB")


def apple_submit(asc):
    va, _ = apple_summary(asc, "PRE_SUBMIT")
    assert va.get("releaseType") == "AFTER_APPROVAL"
    subs = asc.getall(f"/v1/apps/{APPLE_ID}/reviewSubmissions",
                      **{"filter[platform]": "IOS", "limit": 20})
    for rs in subs:
        if rs["attributes"].get("state") in ("WAITING_FOR_REVIEW", "IN_REVIEW"):
            print("ALREADY_SUBMITTED", rs["id"], rs["attributes"].get("state"))
            apple_summary(asc, "ALREADY_RB")
            return
    old = next((r for r in subs if r["id"] == OLD_SUB), None)
    if old and old["attributes"].get("state") not in ("COMPLETE",):
        st, d = asc.call("PATCH", f"/v1/reviewSubmissions/{OLD_SUB}",
                         {"data": {"type": "reviewSubmissions", "id": OLD_SUB,
                                   "attributes": {"canceled": True}}})
        print("CANCEL_OLD", st)
        for i in range(60):
            st, d = asc.call("GET", f"/v1/reviewSubmissions/{OLD_SUB}", quiet=True)
            state = (d.get("data") or {}).get("attributes", {}).get("state")
            print("CANCEL_POLL", i, state, flush=True)
            if state == "COMPLETE":
                break
            time.sleep(10)
        assert state == "COMPLETE", f"old submission state {state}"
    # collect items: version + product versions
    items = [("appStoreVersion", VERSION_ID, "1.1.0")]
    for p in asc.getall(f"/v1/apps/{APPLE_ID}/inAppPurchasesV2", **{"limit": 50}):
        pid = p["attributes"]["productId"]
        vers = asc.getall(f"/v2/inAppPurchases/{p['id']}/versions", **{"limit": 50})
        for v in vers:
            print("IAP_VERSION", pid, v["id"], v["attributes"].get("state"),
                  v["attributes"].get("version"))
        cand = [v for v in vers if v["attributes"].get("state") != "APPROVED"]
        assert cand, f"no submittable IAP version {pid}"
        items.append(("inAppPurchaseVersion", cand[0]["id"], pid))
    for g in asc.getall(f"/v1/apps/{APPLE_ID}/subscriptionGroups", **{"limit": 20}):
        gvers = asc.getall(f"/v1/subscriptionGroups/{g['id']}/versions", **{"limit": 50})
        for v in gvers:
            print("GROUP_VERSION", g["id"], v["id"], v["attributes"].get("state"))
        cand = [v for v in gvers if v["attributes"].get("state") != "APPROVED"]
        if cand:
            items.append(("subscriptionGroupVersion", cand[0]["id"], "group" + g["id"]))
        for sub in asc.getall(f"/v1/subscriptionGroups/{g['id']}/subscriptions",
                              **{"limit": 50}):
            pid = sub["attributes"]["productId"]
            vers = asc.getall(f"/v1/subscriptions/{sub['id']}/versions", **{"limit": 50})
            for v in vers:
                print("SUB_VERSION", pid, v["id"], v["attributes"].get("state"))
            cand = [v for v in vers if v["attributes"].get("state") != "APPROVED"]
            assert cand, f"no submittable sub version {pid}"
            items.append(("subscriptionVersion", cand[0]["id"], pid))
    print("ITEMS", items)
    # reuse an empty READY_FOR_REVIEW draft if present, else create
    drafts = [r for r in asc.getall(f"/v1/apps/{APPLE_ID}/reviewSubmissions",
                                    **{"filter[platform]": "IOS", "limit": 20})
              if r["attributes"].get("state") == "READY_FOR_REVIEW"]
    if drafts:
        sub_id = drafts[0]["id"]
        print("REUSE_DRAFT", sub_id)
    else:
        st, d = asc.call("POST", "/v1/reviewSubmissions", {"data": {
            "type": "reviewSubmissions", "attributes": {"platform": "IOS"},
            "relationships": {"app": {"data": {"type": "apps", "id": APPLE_ID}}}}})
        assert st < 300, "create submission failed"
        sub_id = d["data"]["id"]
        print("CREATED_SUBMISSION", sub_id)
    for kind, rid, label in items:
        body = {"data": {"type": "reviewSubmissionItems",
                         "relationships": {
                             "reviewSubmission": {"data": {
                                 "type": "reviewSubmissions", "id": sub_id}},
                             kind: {"data": {"type": kind + "s", "id": rid}}}}}
        st, d = asc.call("POST", "/v1/reviewSubmissionItems", body)
        print("ADD_ITEM", kind, label, rid, "->", st,
              "(409 already-added = success)" if st == 409 else "")
        assert st < 300 or st == 409, f"add item {label} failed {st}"
    st, d = asc.call("PATCH", f"/v1/reviewSubmissions/{sub_id}",
                     {"data": {"type": "reviewSubmissions", "id": sub_id,
                               "attributes": {"submitted": True}}})
    print("SUBMIT_PATCH", st, json.dumps(d)[:2000])
    time.sleep(10)
    st, d = asc.call("GET", f"/v1/reviewSubmissions/{sub_id}")
    print("RB_SUBMISSION", sub_id, json.dumps((d.get("data") or {}).get("attributes")))
    st, d = asc.call("GET", f"/v1/reviewSubmissions/{sub_id}/items",
                     **{"limit": 50,
                        "include": "appStoreVersion,inAppPurchaseVersion,"
                                   "subscriptionVersion,subscriptionGroupVersion"})
    print("RB_ITEMS count=", len(d.get("data") or []),
          [(i["type"], i["id"], i["attributes"].get("state"))
           for i in d.get("data") or []])
    print("RB_INCLUDED", [(i["type"], i["id"],
                           i["attributes"].get("state") or
                           i["attributes"].get("appStoreState") or
                           i["attributes"].get("versionString"))
                          for i in d.get("included") or []])
    apple_summary(asc, "APPLE_SUBMIT_RB")


# ---------------- Play ----------------
def play_client():
    sa = os.environ.get("PLAY_SA_JSON", "")
    assert sa, "PLAY_SA_JSON missing"
    from google.oauth2 import service_account
    from google.auth.transport.requests import Request as GReq
    creds = service_account.Credentials.from_service_account_info(
        json.loads(sa), scopes=["https://www.googleapis.com/auth/androidpublisher"])
    creds.refresh(GReq())
    return {"Authorization": "Bearer " + creds.token}


PB = f"https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PACKAGE}"
PU = f"https://androidpublisher.googleapis.com/upload/androidpublisher/v3/applications/{PACKAGE}"


def play_readback(H, label):
    r = requests.post(PB + "/edits", headers=H, timeout=60)
    assert r.status_code < 300, r.text[:500]
    E = r.json()["id"]
    try:
        r = requests.get(f"{PB}/edits/{E}/details", headers=H, timeout=60)
        print(label, "DETAILS", r.status_code, r.text[:400].replace("\n", " "))
        r = requests.get(f"{PB}/edits/{E}/tracks/production", headers=H, timeout=60)
        for rel in r.json().get("releases", []):
            print(label, "PRODUCTION", r.status_code, rel.get("name"),
                  rel.get("status"), rel.get("versionCodes"),
                  "notes_locales=", [n.get("language") for n in rel.get("releaseNotes", [])],
                  "userFraction=", rel.get("userFraction"))
        r = requests.get(f"{PB}/edits/{E}/listings", headers=H, timeout=60)
        for l in r.json().get("listings", []):
            counts = {}
            for t in ("icon", "featureGraphic", "phoneScreenshots"):
                ri = requests.get(f"{PB}/edits/{E}/listings/{l['language']}/{t}",
                                  headers=H, timeout=60)
                counts[t] = len(ri.json().get("images", [])) if ri.status_code < 300 else ri.status_code
            print(label, "LISTING", l["language"], repr(l.get("title")),
                  "short_len=", len(l.get("shortDescription") or ""),
                  "full_len=", len(l.get("fullDescription") or ""),
                  "images=", json.dumps(counts))
        r = requests.get(f"{PB}/edits/{E}/bundles", headers=H, timeout=60)
        print(label, "BUNDLES", [b.get("versionCode") for b in r.json().get("bundles", [])])
    finally:
        r = requests.delete(f"{PB}/edits/{E}", headers=H, timeout=60)
        print(label, "edit discard ->", r.status_code)


def play_submit():
    H = play_client()
    # Data Safety first (write-only; 204 is the evidence)
    csv_path = os.environ.get("DS_CSV", "dashboard/apps/data-safety/citizen.csv")
    raw = open(csv_path, "rb").read()
    rows = list(csv.reader(io.StringIO(raw.decode("utf-8"))))
    eph = [r for r in rows[1:] if len(r) > 2 and "EPHEMERAL" in r[0]]
    blank_eph = [r for r in eph if not r[2].strip()]
    print("DS_CSV", csv_path, "bytes=", len(raw), "rows=", len(rows),
          "ephemeral_rows=", len(eph), "blank_ephemeral=", len(blank_eph))
    r = requests.post(PB + "/dataSafety", headers=H,
                      json={"safetyLabels": raw.decode("utf-8")}, timeout=120)
    print("DATA_SAFETY_POST ->", r.status_code, r.text[:800])
    ds_status = r.status_code

    r = requests.post(PB + "/edits", headers=H, timeout=60)
    assert r.status_code < 300, r.text[:800]
    E = r.json()["id"]
    print("PLAY_EDIT", E)
    # contact details exact
    r = requests.get(f"{PB}/edits/{E}/details", headers=H, timeout=60)
    det = r.json()
    print("DETAILS_BEFORE", json.dumps(det))
    want = {"defaultLanguage": det.get("defaultLanguage") or "en-US",
            "contactEmail": EMAIL, "contactPhone": PHONE, "contactWebsite": SITE}
    if any(det.get(k) != v for k, v in want.items()):
        r = requests.put(f"{PB}/edits/{E}/details", headers=H, json=want, timeout=60)
        print("DETAILS_PUT ->", r.status_code, r.text[:500])
    # bundle code 12
    r = requests.get(f"{PB}/edits/{E}/bundles", headers=H, timeout=60)
    codes = [b.get("versionCode") for b in r.json().get("bundles", [])]
    print("BUNDLES_BEFORE", codes)
    if 12 not in codes:
        aab = os.environ.get("AAB_PATH", "app-release.aab")
        size = os.path.getsize(aab)
        print("AAB_UPLOAD", aab, size)
        with open(aab, "rb") as f:
            r = requests.post(f"{PU}/edits/{E}/bundles?uploadType=media",
                              headers={**H, "Content-Type": "application/octet-stream"},
                              data=f, timeout=900)
        print("AAB_UPLOAD ->", r.status_code, r.text[:800])
        assert r.status_code < 300
        assert r.json().get("versionCode") == 12, r.json()
    # listings + images
    for lang, (suffix, imgdir) in PLAY_LOC.items():
        title = read_repo(f"store/title_{suffix}.txt")
        short = read_repo(f"store/short_{suffix}.txt")
        full = read_repo(f"store/full_{suffix}.txt")
        assert len(title) <= 30 and len(short) <= 80 and len(full) <= 4000, \
            (lang, len(title), len(short), len(full))
        r = requests.put(f"{PB}/edits/{E}/listings/{lang}", headers=H,
                         json={"language": lang, "title": title,
                               "shortDescription": short, "fullDescription": full},
                         timeout=60)
        print("LISTING_PUT", lang, r.status_code, r.text[:300] if r.status_code >= 300 else "")
        assert r.status_code < 300
        img_sets = [("icon", ["store/frames/v4/play/icon-512.png"], (512, 512)),
                    ("featureGraphic",
                     [f"store/frames/v4/play/{imgdir}/featureGraphic.png"], (1024, 500)),
                    ("phoneScreenshots",
                     [f"store/frames/v4/play/{imgdir}/phone/{n:02d}.png"
                      for n in range(1, 9)], (1080, 1920))]
        for itype, files, size in img_sets:
            for f in files:
                assert png_size(f) == size, (f, png_size(f))
            r = requests.delete(f"{PB}/edits/{E}/listings/{lang}/{itype}",
                                headers=H, timeout=60)
            print("IMAGES_DELETEALL", lang, itype, r.status_code)
            for f in files:
                with open(f, "rb") as fh:
                    r = requests.post(
                        f"{PU}/edits/{E}/listings/{lang}/{itype}?uploadType=media",
                        headers={**H, "Content-Type": "image/png"},
                        data=fh, timeout=300)
                print("IMAGE_UPLOAD", lang, itype, f, r.status_code,
                      r.text[:300] if r.status_code >= 300 else "", flush=True)
                assert r.status_code < 300
    # production track
    notes = []
    for lang, (suffix, _) in PLAY_LOC.items():
        text = read_repo(f"store/whats_new_{suffix}.txt")
        assert len(text) <= 500, (lang, len(text))
        notes.append({"language": lang, "text": text})
    track = {"track": "production", "releases": [{
        "name": "1.1.0", "versionCodes": ["12"], "status": "completed",
        "releaseNotes": notes}]}
    r = requests.put(f"{PB}/edits/{E}/tracks/production", headers=H,
                     json=track, timeout=60)
    print("TRACK_PUT ->", r.status_code, r.text[:800])
    assert r.status_code < 300
    r = requests.post(f"{PB}/edits/{E}:validate", headers=H, timeout=120)
    print("EDIT_VALIDATE ->", r.status_code, r.text[:1000])
    r = requests.post(f"{PB}/edits/{E}:commit?changesNotSentForReview=false",
                      headers=H, timeout=180)
    print("EDIT_COMMIT_SEND ->", r.status_code, r.text[:1000])
    if r.status_code >= 300:
        print("COMMIT_RETRY without changesNotSentForReview param")
        r = requests.post(f"{PB}/edits/{E}:commit", headers=H, timeout=180)
        print("EDIT_COMMIT_RETRY ->", r.status_code, r.text[:1000])
    assert r.status_code < 300, "Play commit failed"
    print("PLAY_COMMITTED ds_status=", ds_status)
    play_readback(H, "PLAY_RB")


def rc_summary():
    key = os.environ.get("RC_DEV_KEY", "")
    if not key:
        print("RC_SECRET_MISSING"); return
    H = {"Authorization": "Bearer " + key}
    B = f"https://api.revenuecat.com/v2/projects/{RC_PROJECT}"
    r = requests.get(f"{B}/products?limit=100", headers=H, timeout=60)
    print("RC products ->", r.status_code)
    for it in r.json().get("items", []):
        print("RC_PRODUCT", it.get("store_identifier"), it.get("type"),
              "app=", it.get("app_id"))


if __name__ == "__main__":
    print("MODE", MODE, BUNDLE, flush=True)
    if MODE == "apple-assets":
        apple_assets(ASC())
    elif MODE == "apple-submit":
        apple_submit(ASC())
    elif MODE == "play":
        play_submit()
    else:
        apple_summary(ASC(), "VERIFY")
        play_readback(play_client(), "VERIFY_PLAY")
        rc_summary()
    print("DONE", MODE)
