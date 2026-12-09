#!/usr/bin/env python3
"""다국어 표 만들기.

1) godot/scripts/*.gd 에서 한글이 들어간 문자열 리터럴을 모두 모은다(주석 줄 제외).
2) godot/i18n/src/keys.json 에 키 목록을 쓴다(번역 작업용).
3) godot/i18n/src/<lang>.json({키: 번역})을 읽어 godot/i18n/strings.csv 를 만든다.
   번역이 없는 키는 빈 칸(게임에서는 한국어 원문이 나온다).
키 = 한국어 원문(실행 중 문자열과 같도록 \\n, \\", \\\\ 를 풀어 둔다).
사용: python3 tools/i18n_build.py  → 그 뒤 cd godot && godot --headless --import
"""
import csv, glob, json, os, re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
G = os.path.join(ROOT, "godot")
SRC = os.path.join(G, "i18n", "src")
LANGS = ["en", "ja", "zh_CN"]
PAT = re.compile(r'"((?:[^"\\\n]|\\.)*)"')
HANGUL = re.compile(r"[가-힣]")


def unescape(s):
    out, i = [], 0
    while i < len(s):
        c = s[i]
        if c == "\\" and i + 1 < len(s):
            n = s[i + 1]
            out.append({"n": "\n", "t": "\t", '"': '"', "\\": "\\"}.get(n, "\\" + n))
            i += 2
        else:
            out.append(c)
            i += 1
    return "".join(out)


def extract():
    keys = []
    seen = set()
    for f in sorted(glob.glob(os.path.join(G, "scripts", "*.gd"))):
        for line in open(f, encoding="utf-8"):
            st = line.strip()
            if st.startswith("#") or st.startswith("print(") or "push_warning" in st or "push_error" in st:
                continue
            for m in PAT.finditer(line):
                k = unescape(m.group(1))
                if HANGUL.search(k) and k not in seen:
                    seen.add(k)
                    keys.append(k)
    return keys


def main():
    os.makedirs(SRC, exist_ok=True)
    keys = extract()
    with open(os.path.join(SRC, "keys.json"), "w", encoding="utf-8") as fp:
        json.dump(keys, fp, ensure_ascii=False, indent=0)
    tr = {}
    for lg in LANGS:
        p = os.path.join(SRC, lg + ".json")
        tr[lg] = json.load(open(p, encoding="utf-8")) if os.path.exists(p) else {}
    miss = {lg: 0 for lg in LANGS}
    with open(os.path.join(G, "i18n", "strings.csv"), "w", encoding="utf-8", newline="") as fp:
        w = csv.writer(fp, quoting=csv.QUOTE_ALL, lineterminator="\n")
        w.writerow(["keys", "ko"] + LANGS)
        for k in keys:
            row = [k, k]
            for lg in LANGS:
                v = tr[lg].get(k, "")
                if v == "":
                    miss[lg] += 1
                row.append(v)
            w.writerow(row)
    print("keys=%d missing=%s" % (len(keys), miss))


if __name__ == "__main__":
    main()
