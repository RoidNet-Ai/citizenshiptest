#!/usr/bin/env python3
"""Store state probe + Apple metadata prep for citizenshiptest ONLY.

Modes:
  probe       read-only: Apple + Play (uncommitted edit, discarded) + RevenueCat
  apply-apple create/ensure editable 1.1.0, apply repo metadata, read back.
              NO submission, NO cancel of old submission, NO build attach.
Guard: bundle/package com.roidnet.citizenshiptest, Apple id 6839986972.
Never prints secret values.
"""
import os, sys, time, json, base64, hashlib
import requests

MODE = os.environ.get("MODE", "probe")
BUNDLE = "com.roidnet.citizenshiptest"
PACKAGE = "com.roidnet.citizenshiptest"
APPLE_ID = "6839986972"
RC_PROJECT = "projb5347d37"
PRIVACY = "https://roidnet.com/links/app-privacy.html"
TERMS = "https://roidnet.com/links/app-terms.html"
SUPPORT = "https://roidnet.com"
PHONE = "+905510185488"
EXPECTED = {
    "pro_yearly": "19.99", "pass_1month": "9.99", "pass_1week": "4.99",
    "pro_lifetime": "29.99", "pro_lifetime_welcome": "24.99",
    "premium_onetime": "9.99",
}
# repo locale -> ASC locale
LOC = {"ar": "ar-SA", "en": "en-GB", "es": "es-MX", "hi": "hi",
       "vi": "vi", "zh": "zh-Hans"}

def sha(s):
    return hashlib.sha256((s or "").encode()).hexdigest()[:12]

def read_repo(path):
    with open(path, encoding="utf-8") as f:
        return f.read().strip()

# ---------------- Apple ----------------
class ASC:
    def __init__(self):
        import jwt
        key = os.environ.get("ASC_KEY_P8", "").strip()
        if not key:
            print("ASC_SECRET_MISSING ASC_KEY_P8 empty in this repo")
            self.ok = False
            return
        if "BEGIN PRIVATE KEY" not in key:
            try:
                key = base64.b64decode(key).decode()
            except Exception:
                key = key.replace("\\n", "\n")
        self.key = key
        self.jwt = jwt
        self.ok = True

    def tok(self):
        now = int(time.time())
        return self.jwt.encode(
            {"iss": os.environ["ASC_ISSUER_ID"], "iat": now, "exp": now + 900,
             "aud": "appstoreconnect-v1"},
            self.key, algorithm="ES256",
            headers={"kid": os.environ["ASC_KEY_ID"], "typ": "JWT"})

    def call(self, m, path, body=None, **params):
        r = requests.request(
            m, "https://api.appstoreconnect.apple.com" + path,
            headers={"Authorization": "Bearer " + self.tok(),
                     "Content-Type": "application/json"},
            params=params or None,
            data=None if body is None else json.dumps(body), timeout=60)
        print("ASC", m, path, "->", r.status_code, flush=True)
        if r.status_code == 429:
            print("RATE_LIMIT_STOP")
            sys.exit(3)
        if r.status_code >= 300:
            print(r.text[:1200], flush=True)
        try:
            return r.status_code, (r.json() if r.content else {})
        except Exception:
            return r.status_code, {}

    def getall(self, path, **params):
        out, url, first = [], path, True
        while url:
            if first:
                st, d = self.call("GET", url, **params)
                first = False
            else:
                r = requests.get(url, headers={"Authorization": "Bearer " + self.tok()}, timeout=60)
                print("ASC GET page ->", r.status_code, flush=True)
                d = r.json() if r.content else {}
            if isinstance(d.get("data"), list):
                out += d["data"]
            url = (d.get("links") or {}).get("next")
        return out

def apple_probe(asc):
    st, d = asc.call("GET", "/v1/apps", **{"filter[bundleId]": BUNDLE})
    assert d.get("data"), "app not found by bundle"
    app = d["data"][0]
    print("APPLE_APP", app["id"], app["attributes"].get("name"),
          app["attributes"].get("bundleId"), app["attributes"].get("primaryLocale"))
    assert app["id"] == APPLE_ID and app["attributes"].get("bundleId") == BUNDLE
    APP = app["id"]

    st, d = asc.call("GET", f"/v1/apps/{APP}/appInfos",
                     **{"include": "ageRatingDeclaration,primaryCategory,secondaryCategory", "limit": 10})
    infos = d.get("data", [])
    for inc in d.get("included", []):
        if inc["type"] == "ageRatingDeclarations":
            print("AGE_RATING", inc["id"], json.dumps(inc["attributes"], sort_keys=True))
        if inc["type"] == "appCategories":
            print("CATEGORY", inc["id"])
    for i in infos:
        rel = i.get("relationships", {})
        print("APPINFO", i["id"], i["attributes"].get("state"),
              "ageRating=", i["attributes"].get("appStoreAgeRating"),
              "primaryCat=", ((rel.get("primaryCategory") or {}).get("data") or {}).get("id"),
              "secondaryCat=", ((rel.get("secondaryCategory") or {}).get("data") or {}).get("id"))
        for loc in asc.getall(f"/v1/appInfos/{i['id']}/appInfoLocalizations", **{"limit": 50}):
            a = loc["attributes"]
            print("APPINFO_LOC", i["attributes"].get("state"), a.get("locale"),
                  "name=", repr(a.get("name")), "subtitle=", repr(a.get("subtitle")),
                  "privacy=", a.get("privacyPolicyUrl"))

    versions = asc.getall(f"/v1/apps/{APP}/appStoreVersions", **{"limit": 20})
    for v in versions:
        a = v["attributes"]
        st, bd = asc.call("GET", f"/v1/appStoreVersions/{v['id']}/build")
        b = bd.get("data") or {}
        print("VERSION", v["id"], a.get("versionString"), a.get("appStoreState"),
              a.get("appVersionState"), "releaseType=", a.get("releaseType"),
              "copyright=", repr(a.get("copyright")),
              "build=", b.get("id"), (b.get("attributes") or {}).get("version"),
              (b.get("attributes") or {}).get("uploadedDate"),
              (b.get("attributes") or {}).get("processingState"))
        st, rd = asc.call("GET", f"/v1/appStoreVersions/{v['id']}/appStoreReviewDetail")
        det = rd.get("data") or {}
        da = det.get("attributes") or {}
        print("REVIEW_DETAIL", v["id"], det.get("id"),
              "phone=", da.get("contactPhone"), "email=", da.get("contactEmail"),
              "notes_len=", len(da.get("notes") or ""), "notes_sha=", sha(da.get("notes")))
        for loc in asc.getall(f"/v1/appStoreVersions/{v['id']}/appStoreVersionLocalizations", **{"limit": 50}):
            la = loc["attributes"]
            sets = asc.getall(f"/v1/appStoreVersionLocalizations/{loc['id']}/appScreenshotSets", **{"limit": 20})
            counts = {}
            for s in sets:
                shots = asc.getall(f"/v1/appScreenshotSets/{s['id']}/appScreenshots", **{"limit": 20})
                counts[s["attributes"].get("screenshotDisplayType")] = len(shots)
            desc = la.get("description") or ""
            print("VER_LOC", a.get("versionString"), la.get("locale"),
                  "desc_len=", len(desc), "desc_sha=", sha(desc),
                  "terms=", TERMS in desc, "privacy=", PRIVACY in desc,
                  "kw_len=", len(la.get("keywords") or ""), "kw=", repr(la.get("keywords")),
                  "promo_len=", len(la.get("promotionalText") or ""),
                  "whatsnew_len=", len(la.get("whatsNew") or ""),
                  "support=", la.get("supportUrl"), "marketing=", la.get("marketingUrl"),
                  "shots=", json.dumps(counts))

    subs = asc.getall(f"/v1/apps/{APP}/reviewSubmissions",
                      **{"filter[platform]": "IOS", "limit": 20})
    for rs in subs:
        a = rs["attributes"]
        items = asc.getall(f"/v1/reviewSubmissions/{rs['id']}/items", **{"limit": 50})
        print("SUBMISSION", rs["id"], a.get("state"), a.get("submittedDate"),
              "items=", len(items),
              [(it["id"], it["attributes"].get("state")) for it in items])

    st, d = asc.call("GET", f"/v1/apps/{APP}/appAvailabilityV2")
    print("AVAILABILITY", st, json.dumps((d.get("data") or {}).get("attributes")))
    terr = asc.getall(f"/v2/appAvailabilities/{APP}/territoryAvailabilities", **{"limit": 200})
    avail = [t for t in terr if t["attributes"].get("available")]
    print("TERRITORIES total=", len(terr), "available=", len(avail),
          "USA=", any(t["id"].endswith("USA") or "USA" in t["id"] for t in avail),
          "ids_sample=", [t["id"] for t in terr[:3]])
    def tcode(tid):
        try:
            pad = "=" * (-len(tid) % 4)
            return json.loads(base64.urlsafe_b64decode(tid + pad)).get("t")
        except Exception:
            return tid
    unavail = [tcode(t["id"]) for t in terr if not t["attributes"].get("available")]
    print("TERRITORIES_UNAVAILABLE", unavail)
    for code in ("USA", "TUR", "CHN"):
        row = [(tcode(t["id"]), t["attributes"].get("available")) for t in terr
               if tcode(t["id"]) == code]
        print("TERRITORY", code, row)

    # products
    iaps = asc.getall(f"/v1/apps/{APP}/inAppPurchasesV2", **{"limit": 50})
    for p in iaps:
        a = p["attributes"]
        price = None
        st, d = asc.call("GET", f"/v1/inAppPurchasePriceSchedules/{p['id']}/manualPrices",
                         **{"include": "inAppPurchasePricePoint,territory", "limit": 200})
        terr_id = {}
        for inc in d.get("included", []):
            if inc["type"] == "territories":
                terr_id[inc["id"]] = True
        points = {inc["id"]: inc["attributes"].get("customerPrice")
                  for inc in d.get("included", []) if inc["type"] == "inAppPurchasePricePoints"}
        for pr in d.get("data", []):
            rel = pr.get("relationships", {})
            t = ((rel.get("territory") or {}).get("data") or {}).get("id")
            pp = ((rel.get("inAppPurchasePricePoint") or {}).get("data") or {}).get("id")
            if t == "USA":
                price = points.get(pp)
        print("APPLE_IAP", a.get("productId"), a.get("state"), a.get("inAppPurchaseType"),
              "USA=", price, "expected=", EXPECTED.get(a.get("productId", "").rsplit(".", 1)[-1]))
    for g in asc.getall(f"/v1/apps/{APP}/subscriptionGroups", **{"limit": 20}):
        print("APPLE_SUB_GROUP", g["id"], g["attributes"].get("referenceName"))
        for sub in asc.getall(f"/v1/subscriptionGroups/{g['id']}/subscriptions", **{"limit": 50}):
            a = sub["attributes"]
            st, d = asc.call("GET", f"/v1/subscriptions/{sub['id']}/prices",
                             **{"filter[territory]": "USA", "include": "subscriptionPricePoint", "limit": 10})
            prices = [inc["attributes"].get("customerPrice") for inc in d.get("included", [])]
            print("APPLE_SUB", a.get("productId"), a.get("state"), a.get("subscriptionPeriod"),
                  "USA=", prices, "expected=", EXPECTED.get(a.get("productId", "").rsplit(".", 1)[-1]))
    builds = asc.getall("/v1/builds", **{"filter[app]": APP, "limit": 10, "sort": "-uploadedDate"})
    for b in builds:
        a = b["attributes"]
        print("BUILD", b["id"], a.get("version"), a.get("processingState"),
              a.get("uploadedDate"), "expired=", a.get("expired"))
    return APP, versions, infos

def apple_apply(asc):
    APP, versions, infos = apple_probe(asc)
    # ensure editable 1.1.0
    target = next((v for v in versions if v["attributes"].get("versionString") == "1.1.0"), None)
    if target is None:
        st, d = asc.call("POST", "/v1/appStoreVersions", {"data": {
            "type": "appStoreVersions",
            "attributes": {"platform": "IOS", "versionString": "1.1.0",
                           "releaseType": "AFTER_APPROVAL"},
            "relationships": {"app": {"data": {"type": "apps", "id": APP}}}}})
        if st in (200, 201):
            target = d["data"]
            print("CREATED_VERSION", target["id"])
        else:
            # rename the rejected/editable version to 1.1.0
            editable = [v for v in versions if v["attributes"].get("appStoreState") in
                        ("REJECTED", "DEVELOPER_REJECTED", "PREPARE_FOR_SUBMISSION",
                         "METADATA_REJECTED", "INVALID_BINARY")]
            print("CREATE_FAILED editable_candidates=",
                  [(v["id"], v["attributes"].get("versionString"),
                    v["attributes"].get("appStoreState")) for v in editable])
            if not editable:
                print("BLOCKER no editable version and create failed")
                return
            target = editable[0]
    VER = target["id"]
    va = target["attributes"]
    attrs = {}
    if va.get("versionString") != "1.1.0":
        attrs["versionString"] = "1.1.0"
    if va.get("releaseType") != "AFTER_APPROVAL":
        attrs["releaseType"] = "AFTER_APPROVAL"
    if not va.get("copyright"):
        attrs["copyright"] = "2026 RoidNet"
    if attrs:
        st, d = asc.call("PATCH", f"/v1/appStoreVersions/{VER}",
                         {"data": {"type": "appStoreVersions", "id": VER, "attributes": attrs}})
        print("VERSION_PATCH", st, attrs)
    else:
        print("VERSION_OK", VER, va.get("versionString"), va.get("releaseType"),
              repr(va.get("copyright")))

    # categories + age rating on editable appInfo
    for i in infos:
        if i["attributes"].get("state") not in ("PREPARE_FOR_SUBMISSION", "REJECTED",
                                               "DEVELOPER_REJECTED", "METADATA_REJECTED"):
            # still try category read; patch only editable-looking infos
            print("APPINFO_SKIP_PATCH state=", i["attributes"].get("state"))
            continue
        rel = i.get("relationships", {})
        pc = ((rel.get("primaryCategory") or {}).get("data") or {}).get("id")
        sc = ((rel.get("secondaryCategory") or {}).get("data") or {}).get("id")
        if pc != "EDUCATION" or sc != "REFERENCE":
            st, d = asc.call("PATCH", f"/v1/appInfos/{i['id']}", {"data": {
                "type": "appInfos", "id": i["id"],
                "relationships": {
                    "primaryCategory": {"data": {"type": "appCategories", "id": "EDUCATION"}},
                    "secondaryCategory": {"data": {"type": "appCategories", "id": "REFERENCE"}}}}})
            print("CATEGORY_PATCH", st, pc, sc)
        else:
            print("CATEGORY_OK", pc, sc)

    # version localizations from repo
    repo_meta = {}
    for rloc, aloc in LOC.items():
        repo_meta[aloc] = {
            "description": read_repo(f"store/appstore/description_{rloc}.txt"),
            "keywords": read_repo(f"store/appstore/keywords_{rloc}.txt"),
            "promotionalText": read_repo(f"store/appstore/promo_{rloc}.txt"),
            "whatsNew": read_repo(f"store/appstore/whats_new_{rloc}.txt"),
            "supportUrl": SUPPORT, "marketingUrl": SUPPORT,
        }
    live_locs = asc.getall(f"/v1/appStoreVersions/{VER}/appStoreVersionLocalizations",
                           **{"limit": 50})
    live_by_locale = {l["attributes"].get("locale"): l for l in live_locs}
    for aloc, meta in repo_meta.items():
        if aloc in live_by_locale:
            lid = live_by_locale[aloc]["id"]
            core = {k: v for k, v in meta.items() if k != "whatsNew"}
            st, d = asc.call("PATCH", f"/v1/appStoreVersionLocalizations/{lid}",
                             {"data": {"type": "appStoreVersionLocalizations", "id": lid,
                                       "attributes": core}})
            print("VER_LOC_PATCH", aloc, st)
            st, d = asc.call("PATCH", f"/v1/appStoreVersionLocalizations/{lid}",
                             {"data": {"type": "appStoreVersionLocalizations", "id": lid,
                                       "attributes": {"whatsNew": meta["whatsNew"]}}})
            print("VER_LOC_WHATSNEW_PATCH", aloc, st,
                  "(409 expected on a never-released first version)")
        else:
            body = {"data": {"type": "appStoreVersionLocalizations",
                             "attributes": dict(meta, locale=aloc),
                             "relationships": {"appStoreVersion":
                                               {"data": {"type": "appStoreVersions", "id": VER}}}}}
            st, d = asc.call("POST", "/v1/appStoreVersionLocalizations", body)
            print("VER_LOC_CREATE", aloc, st)
    # locales not in repo: ensure footer + urls only
    for aloc, l in live_by_locale.items():
        if aloc in repo_meta:
            continue
        desc = l["attributes"].get("description") or ""
        patch = {"supportUrl": SUPPORT, "marketingUrl": SUPPORT}
        if TERMS not in desc or PRIVACY not in desc:
            patch["description"] = (desc.rstrip() +
                f"\n\nTerms of Use: {TERMS}\nPrivacy Policy: {PRIVACY}")
        st, d = asc.call("PATCH", f"/v1/appStoreVersionLocalizations/{l['id']}",
                         {"data": {"type": "appStoreVersionLocalizations", "id": l["id"],
                                   "attributes": patch}})
        print("VER_LOC_FOOTER_PATCH", aloc, st, list(patch.keys()))

    # appInfo localizations name/subtitle/privacy
    for i in infos:
        if i["attributes"].get("state") in ("READY_FOR_SALE", "READY_FOR_DISTRIBUTION"):
            print("APPINFO_LOC_SKIP live info", i["id"])
            continue
        for loc in asc.getall(f"/v1/appInfos/{i['id']}/appInfoLocalizations", **{"limit": 50}):
            aloc = loc["attributes"].get("locale")
            rloc = next((r for r, a in LOC.items() if a == aloc), None)
            patch = {"privacyPolicyUrl": PRIVACY}
            if rloc:
                patch["name"] = read_repo(f"store/appstore/title_{rloc}.txt")
                patch["subtitle"] = read_repo(f"store/appstore/subtitle_{rloc}.txt")
            st, d = asc.call("PATCH", f"/v1/appInfoLocalizations/{loc['id']}",
                             {"data": {"type": "appInfoLocalizations", "id": loc["id"],
                                       "attributes": patch}})
            print("APPINFO_LOC_PATCH", aloc, st, patch.get("name"), patch.get("subtitle"))

    # review notes
    notes = read_repo("docs/store/app-review-notes.txt")
    st, rd = asc.call("GET", f"/v1/appStoreVersions/{VER}/appStoreReviewDetail")
    det = rd.get("data") or {}
    if det.get("id"):
        st, d = asc.call("PATCH", f"/v1/appStoreReviewDetails/{det['id']}",
                         {"data": {"type": "appStoreReviewDetails", "id": det["id"],
                                   "attributes": {"notes": notes, "contactPhone": PHONE}}})
        print("REVIEW_NOTES_PATCH", st, "len=", len(notes))
    else:
        print("BLOCKER no review detail on target version; create needs contact name")

    # ---- independent read-back ----
    print("=== READBACK ===")
    st, d = asc.call("GET", f"/v1/appStoreVersions/{VER}")
    a = d["data"]["attributes"]
    print("RB_VERSION", a.get("versionString"), a.get("appStoreState"),
          a.get("releaseType"), repr(a.get("copyright")))
    for loc in asc.getall(f"/v1/appStoreVersions/{VER}/appStoreVersionLocalizations",
                          **{"limit": 50}):
        la, aloc = loc["attributes"], loc["attributes"].get("locale")
        if aloc in repo_meta:
            m = repo_meta[aloc]
            print("RB_VER_LOC", aloc,
                  "desc_match=", (la.get("description") or "").strip() == m["description"],
                  "kw_match=", (la.get("keywords") or "") == m["keywords"],
                  "kw_len=", len(la.get("keywords") or ""),
                  "promo_match=", (la.get("promotionalText") or "").strip() == m["promotionalText"],
                  "whatsnew_match=", (la.get("whatsNew") or "").strip() == m["whatsNew"],
                  "support=", la.get("supportUrl"), "marketing=", la.get("marketingUrl"))
        else:
            desc = la.get("description") or ""
            print("RB_VER_LOC_EXTRA", aloc, "terms=", TERMS in desc,
                  "privacy=", PRIVACY in desc, "support=", la.get("supportUrl"))
    st, rd = asc.call("GET", f"/v1/appStoreVersions/{VER}/appStoreReviewDetail")
    da = (rd.get("data") or {}).get("attributes") or {}
    print("RB_REVIEW", "phone=", da.get("contactPhone"),
          "notes_match=", (da.get("notes") or "").strip() == notes,
          "notes_len=", len(da.get("notes") or ""))

# ---------------- Play (read-only, edit discarded) ----------------
def play_probe():
    sa = os.environ.get("PLAY_SA_JSON", "")
    if not sa:
        print("PLAY_SECRET_MISSING")
        return
    from google.oauth2 import service_account
    from google.auth.transport.requests import Request as GReq
    creds = service_account.Credentials.from_service_account_info(
        json.loads(sa), scopes=["https://www.googleapis.com/auth/androidpublisher"])
    creds.refresh(GReq())
    H = {"Authorization": "Bearer " + creds.token}
    B = f"https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PACKAGE}"
    r = requests.post(B + "/edits", headers=H, timeout=60)
    print("PLAY edit insert ->", r.status_code)
    if r.status_code >= 300:
        print(r.text[:800]); return
    E = r.json()["id"]
    try:
        r = requests.get(f"{B}/edits/{E}/details", headers=H, timeout=60)
        print("PLAY_DETAILS", r.status_code, r.text[:600])
        r = requests.get(f"{B}/edits/{E}/listings", headers=H, timeout=60)
        listings = r.json().get("listings", [])
        for l in listings:
            print("PLAY_LISTING", l.get("language"), "title=", repr(l.get("title")),
                  "short_len=", len(l.get("shortDescription") or ""),
                  "full_len=", len(l.get("fullDescription") or ""),
                  "full_sha=", sha(l.get("fullDescription")),
                  "terms=", TERMS in (l.get("fullDescription") or ""))
            for img_type in ("icon", "featureGraphic", "phoneScreenshots",
                             "sevenInchScreenshots", "tenInchScreenshots"):
                ri = requests.get(
                    f"{B}/edits/{E}/listings/{l['language']}/{img_type}",
                    headers=H, timeout=60)
                imgs = ri.json().get("images", []) if ri.status_code < 300 else []
                print("PLAY_IMAGES", l["language"], img_type, ri.status_code, len(imgs))
        r = requests.get(f"{B}/edits/{E}/tracks", headers=H, timeout=60)
        for t in r.json().get("tracks", []):
            for rel in t.get("releases", []):
                print("PLAY_TRACK", t.get("track"), rel.get("name"), rel.get("status"),
                      rel.get("versionCodes"),
                      "notes_locales=", [n.get("language") for n in rel.get("releaseNotes", [])])
        r = requests.get(f"{B}/edits/{E}/bundles", headers=H, timeout=60)
        print("PLAY_BUNDLES", r.status_code,
              [(b.get("versionCode")) for b in r.json().get("bundles", [])])
    finally:
        r = requests.delete(f"{B}/edits/{E}", headers=H, timeout=60)
        print("PLAY edit discard ->", r.status_code)
    r = requests.get(B + "/oneTimeProducts?pageSize=100", headers=H, timeout=60)
    for p in r.json().get("oneTimeProducts", []):
        for po in p.get("purchaseOptions", []):
            us = [c for c in po.get("regionalPricingAndAvailabilityConfigs", [])
                  if c.get("regionCode") == "US"]
            price = us[0]["price"] if us else None
            print("PLAY_IAP", p.get("productId"), po.get("purchaseOptionId"),
                  po.get("state"), "US=", price,
                  "expected=", EXPECTED.get(p.get("productId", "").rsplit(".", 1)[-1]))
    r = requests.get(B + "/subscriptions?pageSize=100", headers=H, timeout=60)
    for s in r.json().get("subscriptions", []):
        for bp in s.get("basePlans", []):
            cfg = (bp.get("autoRenewingBasePlanType") or {})
            prices = []
            for rc in bp.get("regionalConfigs", []):
                if rc.get("regionCode") == "US":
                    prices.append(rc.get("price"))
            print("PLAY_SUB", s.get("productId"), bp.get("basePlanId"), bp.get("state"),
                  "US=", prices,
                  "expected=", EXPECTED.get(s.get("productId", "").rsplit(".", 1)[-1]))

# ---------------- RevenueCat ----------------
def rc_probe():
    key = os.environ.get("RC_DEV_KEY", "")
    if not key:
        print("RC_SECRET_MISSING")
        return
    H = {"Authorization": "Bearer " + key}
    B = f"https://api.revenuecat.com/v2/projects/{RC_PROJECT}"
    for path in ("apps", "products", "entitlements", "offerings"):
        r = requests.get(f"{B}/{path}?limit=100", headers=H, timeout=60)
        print("RC", path, "->", r.status_code)
        if r.status_code >= 300:
            print(r.text[:600]); continue
        for it in r.json().get("items", []):
            if path == "apps":
                print("RC_APP", it.get("id"), it.get("type"), it.get("name"),
                      (it.get("play_store") or {}).get("package_name"),
                      (it.get("app_store") or {}).get("bundle_id"))
            elif path == "products":
                print("RC_PRODUCT", it.get("id"), it.get("store_identifier"),
                      it.get("type"), "app=", it.get("app_id"))
            elif path == "entitlements":
                print("RC_ENTITLEMENT", it.get("id"), it.get("lookup_key"))
                rp = requests.get(f"{B}/entitlements/{it['id']}/products?limit=100",
                                  headers=H, timeout=60)
                print("RC_ENT_PRODUCTS", rp.status_code,
                      [(x.get("id"), x.get("store_identifier"))
                       for x in rp.json().get("items", [])] if rp.status_code < 300 else rp.text[:300])
            elif path == "offerings":
                print("RC_OFFERING", it.get("id"), it.get("lookup_key"), it.get("is_current"))
                rp = requests.get(f"{B}/offerings/{it['id']}/packages?limit=100",
                                  headers=H, timeout=60)
                if rp.status_code < 300:
                    for pk in rp.json().get("items", []):
                        print("RC_PACKAGE", it.get("lookup_key"), pk.get("lookup_key"), pk.get("id"))
                        rpp = requests.get(
                            f"{B}/packages/{pk['id']}/products?limit=100",
                            headers=H, timeout=60)
                        print("RC_PACKAGE_PRODUCTS", it.get("lookup_key"), pk.get("lookup_key"),
                              rpp.status_code,
                              [(x.get("id"), x.get("store_identifier"), x.get("app_id"))
                               for x in rpp.json().get("items", [])]
                              if rpp.status_code < 300 else rpp.text[:300])

# ---------------- Price fix (Muhammad 2026-12-30) ----------------
def _money(p):
    if not p: return None
    return f"{p.get('currencyCode')} {p.get('units','0')}.{int(p.get('nanos',0))//10000000:02d}"

def play_price_fix():
    sa = os.environ.get("PLAY_SA_JSON", "")
    assert sa, "PLAY_SECRET_MISSING"
    from google.oauth2 import service_account
    from google.auth.transport.requests import Request as GReq
    creds = service_account.Credentials.from_service_account_info(
        json.loads(sa), scopes=["https://www.googleapis.com/auth/androidpublisher"])
    creds.refresh(GReq())
    H = {"Authorization": "Bearer " + creds.token, "Content-Type": "application/json"}
    B = f"https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PACKAGE}"
    def convert(units):
        body = {"price": {"currencyCode": "USD", "units": str(units), "nanos": 990000000}}
        r = requests.post(B + "/pricing:convertRegionPrices", headers=H, json=body, timeout=60)
        print("PLAY convert", units, "->", r.status_code, flush=True)
        assert r.status_code < 300, r.text[:800]
        return r.json()
    conv_welcome = convert(24)
    conv_premium = convert(9)
    print("PLAY_CONVERTED welcome US/TR/SA",
          _money((conv_welcome.get("convertedRegionPrices") or {}).get("US", {}).get("price")),
          _money((conv_welcome.get("convertedRegionPrices") or {}).get("TR", {}).get("price")),
          _money((conv_welcome.get("convertedRegionPrices") or {}).get("SA", {}).get("price")),
          "regionVersion", conv_welcome.get("regionVersion"))
    print("PLAY_CONVERTED premium TR",
          _money((conv_premium.get("convertedRegionPrices") or {}).get("TR", {}).get("price")))
    for pid, conv, only_region in (
            ("com.roidnet.citizenshiptest.pro_lifetime_welcome", conv_welcome, None),
            ("com.roidnet.citizenshiptest.premium_onetime", conv_premium, "TR")):
        r = requests.get(f"{B}/oneTimeProducts/{pid}", headers=H, timeout=60)
        print("PLAY get", pid, "->", r.status_code, flush=True)
        assert r.status_code < 300, r.text[:800]
        prod = r.json()
        for po in prod.get("purchaseOptions", []):
            for c in po.get("regionalPricingAndAvailabilityConfigs", []):
                if c.get("regionCode") in ("US", "TR", "SA"):
                    print("PLAY_BEFORE", pid, c.get("regionCode"), _money(c.get("price")),
                          c.get("availability"))
            converted = conv.get("convertedRegionPrices") or {}
            for c in po.get("regionalPricingAndAvailabilityConfigs", []):
                rc = c.get("regionCode")
                if only_region and rc != only_region:
                    continue
                if rc in converted and converted[rc].get("price"):
                    c["price"] = converted[rc]["price"]
        rv = (prod.get("regionsVersion") or {}).get("version", "2026/01")
        for po in prod.get("purchaseOptions", []):
            po.pop("state", None)
        r = requests.post(f"{B}/oneTimeProducts:batchUpdate", headers=H,
                          json={"requests": [{"oneTimeProduct": prod,
                                              "updateMask": "purchaseOptions",
                                              "regionsVersion": {"version": rv},
                                              "latencyTolerance": "PRODUCT_UPDATE_LATENCY_TOLERANCE_LATENCY_TOLERANT"}]},
                          timeout=60)
        print("PLAY patch", pid, "->", r.status_code, flush=True)
        if r.status_code >= 300:
            print(r.text[:1200]); raise SystemExit(4)
        # independent read-back
        r = requests.get(f"{B}/oneTimeProducts/{pid}", headers=H, timeout=60)
        assert r.status_code < 300
        for po in r.json().get("purchaseOptions", []):
            for c in po.get("regionalPricingAndAvailabilityConfigs", []):
                if c.get("regionCode") in ("US", "TR", "SA"):
                    print("PLAY_AFTER", pid, c.get("regionCode"), _money(c.get("price")),
                          c.get("availability"), po.get("state"))

def apple_price_fix(asc):
    st, d = asc.call("GET", "/v1/apps", **{"filter[bundleId]": BUNDLE})
    app = d["data"][0]; assert app["id"] == APPLE_ID
    APP = app["id"]
    # submission state before (must not disturb)
    for rs in asc.getall(f"/v1/apps/{APP}/reviewSubmissions",
                         **{"filter[platform]": "IOS", "limit": 5}):
        print("APPLE_SUBMISSION_BEFORE", rs["id"], rs["attributes"].get("state"))
    iaps = asc.getall(f"/v1/apps/{APP}/inAppPurchasesV2", **{"limit": 50})
    target = None
    for p in iaps:
        if p["attributes"].get("productId") == "com.roidnet.citizenshiptest.pro_lifetime_welcome":
            target = p
    assert target, "welcome IAP not found"
    print("APPLE_WELCOME", target["id"], target["attributes"].get("state"))
    def show_prices(tag):
        st, d = asc.call("GET", f"/v1/inAppPurchasePriceSchedules/{target['id']}/manualPrices",
                         **{"include": "inAppPurchasePricePoint,territory", "limit": 200})
        points = {i["id"]: i["attributes"].get("customerPrice")
                  for i in d.get("included", []) if i["type"] == "inAppPurchasePricePoints"}
        for pr in d.get("data", []):
            rel = pr.get("relationships", {})
            t = ((rel.get("territory") or {}).get("data") or {}).get("id")
            pp = ((rel.get("inAppPurchasePricePoint") or {}).get("data") or {}).get("id")
            if t in ("USA", "TUR", "SAU"):
                print(tag, "manual", t, points.get(pp))
        st, d = asc.call("GET", f"/v1/inAppPurchasePriceSchedules/{target['id']}/automaticPrices",
                         **{"include": "inAppPurchasePricePoint,territory", "limit": 200})
        points = {i["id"]: i["attributes"].get("customerPrice")
                  for i in d.get("included", []) if i["type"] == "inAppPurchasePricePoints"}
        shown = 0
        for pr in d.get("data", []):
            rel = pr.get("relationships", {})
            t = ((rel.get("territory") or {}).get("data") or {}).get("id")
            pp = ((rel.get("inAppPurchasePricePoint") or {}).get("data") or {}).get("id")
            if t in ("USA", "TUR", "SAU"):
                print(tag, "automatic", t, points.get(pp)); shown += 1
        print(tag, "automatic_total", len(d.get("data", [])))
    show_prices("APPLE_BEFORE")
    # USA price point for 24.99
    point_id = None
    for pp in asc.getall(f"/v2/inAppPurchases/{target['id']}/pricePoints",
                         **{"filter[territory]": "USA", "limit": 200}):
        if str(pp["attributes"].get("customerPrice")) == "24.99":
            point_id = pp["id"]
    print("APPLE_PRICE_POINT_24.99", bool(point_id))
    assert point_id
    body = {"data": {"type": "inAppPurchasePriceSchedules",
            "relationships": {
                "inAppPurchase": {"data": {"type": "inAppPurchases", "id": target["id"]}},
                "baseTerritory": {"data": {"type": "territories", "id": "USA"}},
                "manualPrices": {"data": [{"type": "inAppPurchasePrices", "id": "${newPrice}"}]}}},
            "included": [{"type": "inAppPurchasePrices", "id": "${newPrice}",
                          "attributes": {"startDate": None},
                          "relationships": {
                              "inAppPurchasePricePoint": {"data": {
                                  "type": "inAppPurchasePricePoints", "id": point_id}},
                              "territory": {"data": {"type": "territories", "id": "USA"}}}}]}
    st, d = asc.call("POST", "/v1/inAppPurchasePriceSchedules", body)
    print("APPLE_PRICE_POST", st)
    if st >= 300:
        print("APPLE_PRICE_BLOCKED", json.dumps(d)[:1200])
        show_prices("APPLE_AFTER_BLOCKED")
        return False
    show_prices("APPLE_AFTER")
    for rs in asc.getall(f"/v1/apps/{APP}/reviewSubmissions",
                         **{"filter[platform]": "IOS", "limit": 5}):
        print("APPLE_SUBMISSION_AFTER", rs["id"], rs["attributes"].get("state"))
    return True


if __name__ == "__main__":
    print("MODE", MODE, "bundle/package", BUNDLE)
    asc = ASC()
    if MODE == "price-welcome":
        play_price_fix()
        ok = apple_price_fix(asc) if asc.ok else False
        print("APPLE_PRICE_OK", ok)
        rc_probe()
    else:
        if asc.ok:
            if MODE == "apply-apple":
                apple_apply(asc)
            else:
                apple_probe(asc)
        play_probe()
        rc_probe()
    print("DONE", MODE)

