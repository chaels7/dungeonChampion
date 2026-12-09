#!/usr/bin/env python3
"""docs/BGM_STAGE_PROMPTS.md 표에서 곡마다 작업 파일 하나를 만든다 → art/generate_bgm/NN_<파일>.md
완료 표시는 godot/assets/audio/ 에 그 파일(mp3/ogg/wav)이 있는지로 판단한다. 다시 실행하면 상태가 갱신된다."""
import os, re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "docs", "BGM_STAGE_PROMPTS.md")
OUT = os.path.join(ROOT, "art", "generate_bgm")
AUDIO = os.path.join(ROOT, "godot", "assets", "audio")

PLACE_COLOR = {
    "지하묘지": "파이프 오르간, 뼈 타악기(목금·마림바), 낮은 남성 합창 허밍",
    "도살장": "쇠 부딪는 산업 타악기, 쇠사슬, 타이코, 거친 금관",
    "늪": "덜시머·칼림바 뜯는 소리, 베이스 클라리넷, 곤충 같은 현, 디저리두 지속음",
    "성채": "첼레스타, 글래스 하모니카, 얼음 같은 고음 현, 여성 합창",
    "협곡": "거대한 타이코, 두둑(duduk), 낮은 금관, 땅울림",
    "옥좌": "풀 오케스트라 + 합창 + 파이프 오르간",
}
CHAPTER = {1: ("1장 던전", "다크 판타지 오케스트라, 모험하는 느낌"),
           2: ("2장 악몽", "같은 모티프를 비틀어 불안하게: 음이 어긋난 오르골, 거꾸로 재생한 질감"),
           3: ("3장 지옥", "헤비메탈 기타 + 투베이스 + 오케스트라, 불타는 느낌"),
           4: ("4장 심연", "다크 신스 + 깊은 서브베이스 + 오케스트라, 가장 웅장")}
BOSS_PLACE = {"해골왕": "지하묘지", "도살자": "도살장", "거미 여왕": "늪", "서리 리치": "성채", "화염 골렘": "협곡", "마왕": "옥좌"}


PLACE_EN = {
    "지하묘지": "pipe organ, bone xylophone and marimba percussion, low male choir humming",
    "도살장": "metallic industrial clanks, rattling chains, taiko drums, harsh brass",
    "늪": "plucked hammered dulcimer and kalimba, bass clarinet, insect-like col legno strings, didgeridoo drone",
    "성채": "celesta, glass harmonica, icy high strings, ethereal female choir aah",
    "협곡": "huge taiko drums, duduk, low brass, rumbling timpani",
    "옥좌": "full orchestra, grand pipe organ, powerful choir",
}
PLACE_SCENE = {"지하묘지": "an abandoned catacomb full of skeletons", "도살장": "a bloody slaughterhouse with ghouls and wolves",
    "늪": "a poisonous spider swamp", "성채": "a frozen citadel of the undead", "협곡": "a volcanic lava canyon",
    "옥좌": "the demon king's throne room"}
CHAPTER_EN = {1: "Chapter 1 Dungeon: dark fantasy orchestral, adventurous",
    2: "Chapter 2 Nightmare: the same place twisted and unsettling, detuned music box, reversed textures, wordless whispers",
    3: "Chapter 3 Hell: symphonic metal, heavy guitars and double kick drums with orchestra, burning",
    4: "Chapter 4 Abyss: dark synth with deep sub bass and orchestra, vast and empty, the grandest"}
BOSS_EN = {"해골왕": "Skeleton King", "도살자": "Butcher", "거미 여왕": "Spider Queen", "서리 리치": "Frost Lich", "화염 골렘": "Flame Golem", "마왕": "Demon King"}
STAGE_EN = {1: "Abandoned Catacomb", 2: "Blood Slaughterhouse", 3: "Venom Spider Swamp", 4: "Frozen Citadel", 5: "Lava Canyon", 6: "Demon King's Throne"}
for _c, _p in ((2, "Nightmare: "), (3, "Hell: "), (4, "Abyss: ")):
    for _k in range(1, 7):
        STAGE_EN[(_c - 1) * 6 + _k] = _p + STAGE_EN[_k]
STAGE_EN[13] = "Hell: Burning Catacomb"


def title_en(base, who):
    if base.startswith("bgm_boss_"):
        return "Dungeon Champion - Boss: " + BOSS_EN.get(who, who)
    return "Dungeon Champion - Stage %s: %s" % (base.split("_")[-1], STAGE_EN.get(int(base.split("_")[-1]), who))


def place_of(name):
    for k in PLACE_COLOR:
        if k in name:
            return k
    return ""


def done(fname):
    base = os.path.splitext(fname)[0]
    return any(os.path.exists(os.path.join(AUDIO, base + "." + e)) for e in ("mp3", "ogg", "wav"))


def main():
    os.makedirs(OUT, exist_ok=True)
    rows = []
    for line in open(SRC, encoding="utf-8"):
        m = re.match(r"\| `(bgm_[a-z_0-9]+)\.mp3` \| (.+?) \| `(.+)` \|$", line.strip())
        if m:
            rows.append(m.groups())
    index = []
    for i, (base, who, prompt) in enumerate(rows, 1):
        fname = base + ".mp3"
        boss = base.startswith("bgm_boss_")
        st = "완료 (파일 있음)" if done(fname) else "대기"
        if boss:
            place = BOSS_PLACE.get(who, "")
            title = "보스 %s" % who
            where = "보스 %s 전투 (모든 장 공통). 넣으면 이 보스만 `bgm_boss.mp3` 대신 이 곡." % who
            mood = "보스전: 스테이지 곡보다 빠르고 웅장하게. 장소 악기 색(%s)을 유지." % PLACE_COLOR.get(place, "")
            length = "2~3분"
        else:
            n = int(base.split("_")[-1])
            ch = (n - 1) // 6 + 1
            place = place_of(who)
            title = "%d스테이지 %s" % (n, who)
            where = "%d스테이지 \"%s\" 전투 (보스가 나오기 전까지, 보스를 잡은 뒤에도)" % (n, who)
            mood = "%s: %s. 장소 악기 색: %s." % (CHAPTER[ch][0], CHAPTER[ch][1], PLACE_COLOR.get(place, ""))
            length = "2~3분 (판이 7~12분이라 반복된다)"
        bpm = re.search(r"(\d+) BPM", prompt)
        key = re.search(r"([A-G] minor)", prompt)
        path = "%02d_%s.md" % (i, base)
        inst = PLACE_EN.get(place, "")
        if boss:
            scene = "Boss battle against the %s. Faster and grander than the stage music." % BOSS_EN.get(who, who)
            ch_line = "Boss theme, used in every chapter."
        else:
            scene = "Battle music for the stage \"%s\" (%s)." % (STAGE_EN.get(n, who), PLACE_SCENE.get(place, ""))
            ch_line = CHAPTER_EN[ch]
        body = f"""Track: {title_en(base, who)}
Use: {scene}
Mood: {ch_line}
Signature instruments: {inst}
Key / tempo: {key.group(1) if key else "-"}, {bpm.group(1) if bpm else "-"} BPM
Length: 2-3 minutes, steady battle energy from start to end, no long quiet breaks, loopable ending
Instrumental only: no vocals, no lyrics, no singing, no rap, no EDM drop

{prompt}
"""
        open(os.path.join(OUT, path), "w", encoding="utf-8").write(body)
        index.append("| [%s](%s) | %s | %s |" % (path, path, title, st))
    # 짧은 곡(클리어, 게임 오버): 한 번만 재생, 반복 없음
    jingles = []
    for line in open(SRC, encoding="utf-8"):
        m = re.match(r"\| `(jingle_[a-z_0-9]+)\.mp3` \| (.+?) \| `(.+)` \|$", line.strip())
        if m:
            jingles.append(m.groups())
    JINGLE_EN = {
        "jingle_clear": ("Dungeon Champion - Stage Clear", "Plays once when a stage is cleared, while the battle music is ducked. Triumphant and rewarding.", "6-9 seconds", "brass fanfare, timpani roll, pipe organ, full choir (same color as the stage 1 catacomb music)"),
        "jingle_gameover": ("Dungeon Champion - Game Over", "Plays once when the hero dies, while the battle music is ducked. Somber and quiet.", "5-8 seconds", "low strings and cello, one deep tolling bell, soft pipe organ, low male choir hum (same color as the stage 1 catacomb music)"),
    }
    for j, (base, who, prompt) in enumerate(jingles, len(rows) + 1):
        fname = base + ".mp3"
        rows.append((base, who, prompt))
        st = "완료 (파일 있음)" if done(fname) else "대기"
        t, use, length, inst = JINGLE_EN.get(base, (base, who, "5-9 seconds", ""))
        bpm = re.search(r"(\d+) BPM", prompt)
        key = re.search(r"([A-G] (?:minor|major))", prompt)
        path = "%02d_%s.md" % (j, base)
        body = f"""Track: {t}
Use: {use}
Signature instruments: {inst}
Key / tempo: {key.group(1) if key else "-"}, {bpm.group(1) if bpm else "-"} BPM
Length: {length}, a short one-shot jingle, NOT a loop. If the tool makes a longer track, only the first seconds are used.
Ending: one long sustained chord that rings out, no fade in at the start
Instrumental only: no vocals, no lyrics, no singing, no rap, no EDM drop

{prompt}
"""
        open(os.path.join(OUT, path), "w", encoding="utf-8").write(body)
        index.append("| [%s](%s) | 짧은 곡: %s | %s |" % (path, path, who, st))
    readme ="""# 배경음악 작업 (곡 하나 = 파일 하나)

`python3 tools/make_bgm_tasks.py`가 `docs/BGM_STAGE_PROMPTS.md`에서 만든다. 상태는 `godot/assets/audio/`에 파일이 있는지로 정한다.
게임은 `bgm_stage_N` → `bgm_place_<장소>` → `bgm_dungeon` 순서로 찾으니 한 곡씩 넣어도 된다.
각 파일은 **통째로 복사해 붙이면 되는 내용**만 있다(위: 곡 정의, 마지막 줄: Style 프롬프트). Instrumental을 켠다.
받은 곡은 작업 파일 이름의 `bgm_...` 부분 + `.mp3`로 `godot/assets/audio/`에 넣고 `cd godot && godot --headless --import`. 소리 크기는 `bgm_dungeon.mp3`와 비슷하게(최대 -1 dBFS).
급하면 1~6번(1장)을 먼저 만들고, 같은 곡을 `bgm_place_1~6`으로도 복사하면 2~4장도 장소마다 다른 곡이 된다.

| 작업 | 곡 | 상태 |
|---|---|---|
""" + "\n".join(index) + "\n"
    open(os.path.join(OUT, "README.md"), "w", encoding="utf-8").write(readme)
    print("tasks=%d done=%d" % (len(rows), sum(1 for r in rows if done(r[0] + ".mp3"))))


if __name__ == "__main__":
    main()
