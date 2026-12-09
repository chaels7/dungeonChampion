import sys,re,glob,statistics as st
d=sys.argv[1]; allT=[]; allC=0; n=0
for ch in ['warrior','mage','elf','paladin','necromancer']:
    T=[];L=[];c=0;died=[];bosses=[]
    for f in sorted(glob.glob(f'{d}/{ch}_*.log')):
        x=open(f).read()
        m=re.search(r'END victory=(\w+) t=(\d+)s lv=(\d+)',x)
        ls=re.findall(r'^t=\s*(\d+)s lv=\s*(\d+)',x,re.M)
        b=len(re.findall(r'BOSS',x)); bosses.append(b)
        if m:
            v=m.group(1)=='true'; c+=v; T.append(int(m.group(2))); L.append(int(m.group(3)))
            died.append('클리어' if v else f"사망 {int(m.group(2))//60}:{int(m.group(2))%60:02d}")
        elif ls:
            T.append(int(ls[-1][0])); L.append(int(ls[-1][1])); died.append(f"진행중 {int(ls[-1][0])//60}분")
    if not T: continue
    allT+=T; allC+=c; n+=len(T)
    print(f"{ch:8s} 생존 중앙값 {st.median(T)//60:.0f}:{st.median(T)%60:02.0f}  클리어 {c}/{len(T)}  레벨 {L}  보스처치 {bosses}  결과 {died}")
print(f"전체: 생존 중앙값 {st.median(allT)//60:.0f}분 {st.median(allT)%60:.0f}초, 클리어 {allC}/{n}")
