"""balance_stages.sh 결과 요약: 스테이지마다 클리어 수, 시간, 레벨, 직업별 결과"""
import sys, re, glob, statistics as st
d = sys.argv[1]
by = {}
for f in glob.glob(f"{d}/s*_*.log"):
    m = re.match(r".*/s(\d+)_(\w+?)_(\d+)\.log", f)
    s, ch = int(m.group(1)), m.group(2)
    x = open(f).read()
    e = re.search(r"END victory=(\w+) t=(\d+)s lv=(\d+) kills=(\d+) gold=(\d+)", x)
    err = x.count("SCRIPT ERROR")
    if e:
        r = (e.group(1) == "true", int(e.group(2)), int(e.group(3)), int(e.group(5)))
    else:
        ls = re.findall(r"^t=\s*(\d+)s lv=\s*(\d+)", x, re.M)
        r = (False, int(ls[-1][0]) if ls else 0, int(ls[-1][1]) if ls else 0, 0)
    by.setdefault(s, []).append((ch, r, err))
for s in sorted(by):
    rs = by[s]
    c = sum(1 for _, r, _ in rs if r[0])
    t = int(st.median([r[1] for _, r, _ in rs]))
    g = [r[3] for _, r, _ in rs if r[0]]
    det = " ".join(f"{ch[:4]}:{'O' if r[0] else 'X'}{r[1]//60}:{r[1]%60:02d}" for ch, r, _ in sorted(rs))
    errs = sum(e for _, _, e in rs)
    print(f"스테이지 {s:2d}  클리어 {c}/{len(rs)}  시간 중앙 {t//60}:{t%60:02d}  승리 골드 {int(st.median(g)) if g else '-'}  {det}" + (f"  오류 {errs}" if errs else ""))
