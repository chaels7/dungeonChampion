#!/usr/bin/env python3
"""기술 타격 층(2026-12-10): 공격 기술마다 기존 기술 소리(sfx_sk_*)와 같이 트는 "쾅" 층 sfx_skx_<id>.wav 를 새로 만든다.
"대지 가르기를 써도 쓴 느낌이 안 난다"는 말에 따라, 맨 앞에 센 저음 타격이 오고 기술 성격(땅, 불, 얼음, 신성, 어둠, 화살)에 맞는 소리를 겹친다.

사용: python3 tools/make_sfx_skx.py [--ovani=<Ovani 팩 폴더>] <Sonniss 묶음 폴더> [...]
  예: unzip ~/Downloads/Sound_FX_Starter_Pack_Vol._1.zip -d /tmp/ovani
      python3 tools/make_sfx_skx.py --ovani="/tmp/ovani/Sound FX Starter Pack Vol. 1" \
        ~/IdeaProjects/Sonniss.com-GDC2026-GameAudioBundle1of5 ~/IdeaProjects/Sonniss.com-GDC2026-GameAudioBundle2of5 \
        ~/Downloads/Sonniss.com-GDC2026-GameAudioBundle1of5 /tmp/son2   # son2 = 2of5.zip를 푼 폴더
- 원본: Sonniss GDC 묶음(이름 앞부분으로 찾음), "ov:" 로 시작하면 Ovani 팩 안 상대 경로.
- 기존 오디오 파일은 건드리지 않는다. sfx_skx_*.wav 만 새로 쓴다(늘 다시 만든다).
- 결과: 모노 44.1kHz 16비트, 최대 -1dB, 0.6~1.6초, 맨 앞에 저음 쿵 + 짧은 딱 소리.
- 층 형식과 포화는 make_sfx_punch.py 와 같다.
"""
import os, sys
import numpy as np
from scipy.signal import butter, sosfilt

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_sfx_real import find, decode, make, OUT, R  # noqa: E402
from make_sfx_punch import finish, write  # noqa: E402

# Sonniss
GORE = "GORESplt_Gore Designed Transient Heavy Impact"
DEATH = "EXPLDsgn_Explosion Small Blast Enemy Death"
PUNCH4 = "FGHTImpt_4 x Punch"
PUNCH = "FGHTImpt_Combat Punch Impact"
THUD = "SWSH_SWING IMPACTS"
METAL = "METLImpt_METAL SWING HIT"
BANGS = "METLImpt_Metal Bangs"
BOOM1 = "EffectiveTrailer_Booms_Vol2_011"
BOOM2 = "EffectiveTrailer_Booms_Vol2_075"
BOOM3 = "EffectiveTrailer_Booms_Vol2_214"
DROP = "DSGNBass_Bass Drop & Downer Fast 16"
DROP2 = "DSGNBass_Bass Drop & Downer Fast 12"
DROPM = "DSGNBass_Bass Drop & Downer Medium 04"
RATTLE = "DSGNBass_Rattling Downer 3"
DEBRIS = "Woosh Debris"
CUT = "Impact Cut Sweep"
THUNDER = "STORM_Texas Rain Thunder Initial Crash"
CHORD = "Impact Hit Rapid Chord Reverb"
BRAAM = "Transition Braam Slow Dark"
ORC = "CREAHmn_Designed Orc Male Attack Long Heavy Hit Charged Up"
POWER = "DSGNStngr_Power Up Bright Positive"
FIREG = "FIREWhsh_Whoosh Fire Deep Growl"
ICE = "ICEBrk_Skill Freeze Whoosh Break Impact"
ICEBLK = "ice, block of ice crushed"
ICECRK = "ice, surface cracking, fissure"
WOODH = "WOODImpt_Wooden Hit, Dark, Heavy Hit"
BLOOD = "WOODImpt_Hit Blood Spill"
ELEC = "ELECMisc_Impact Electric Tonal"
WHIP = "WEAPWhip_WHIP Snap Crack"
ARROWR = "Arrow Hit Rattle"
SWORD = "WEAPSwrd_Sword Slide Cuts"
SLICE = "DSGNStngr_Action Deploy Units Sword Slice"
EVIL = "magic, action gesture, evil presence"
WATER = "WATRImpt_Impact Water Deep Submerge"
SHIELD = "WEAPArmr_Metal Shield Spin On Floor"
ROBOT = "ROBTMvmt_Tower Deploy Hitech Robot Motor Dark Thump"
GLASS = "GLASMvmt_Whoosh Glass Crystal Fragments"
TENT = "DSGNMisc_Misc Monster Tentacle"
# Ovani
O_EARTH = "ov:Magic/Earth Attack.wav"
O_HAMMER = "ov:Community Requests/Hammer Fall.wav"
O_VOXHAM = "ov:Motions and Impacts/Impact Vox Hammer.wav"
O_AXE = "ov:Motions and Impacts/Impact Axe Fall.wav"
O_REDWOOD = "ov:Motions and Impacts/Impact Redwood.wav"
O_METALH = "ov:Motions and Impacts/Impact Metal Hatch.wav"
O_BOMB = "ov:Hollywood/Mega Bomb.wav"
O_DPUNCH = "ov:Hollywood/Deathpunch.wav"
O_KARATE = "ov:Hollywood/Karate Punch.wav"
O_CRATE = "ov:Hollywood/Wooden Crate Destruction.wav"
O_GLASSD = "ov:Hollywood/Metal Glass Destruction.wav"
O_DOOR = "ov:Hollywood/Bust Door Open.wav"
O_KNIFE = "ov:Hollywood/Knife Kills.wav"
O_ROCKET = "ov:Hollywood/Mini Rocket Shot.wav"
O_TITAN = "ov:Hollywood/Titan Handgun.wav"
O_FIRE = "ov:Magic/Fire Attack.wav"
O_MOLOTOV = "ov:Community Requests/Molotov.wav"
O_ICE = "ov:Magic/Ice Attack.wav"
O_HOLYM = "ov:Magic/Holy Missile.wav"
O_SEAL = "ov:Magic/Magic Seal.wav"
O_NECRO = "ov:Magic/Necromantic Attack.wav"
O_ACID = "ov:Magic/Acid Attack.wav"
O_AIR = "ov:Magic/Air Attack.wav"
O_ARROW = "ov:Medieval/Arrow Hit.wav"
O_BOW = "ov:Medieval/Bow Shoot.wav"
O_SHIELD = "ov:Medieval/Shield Block.wav"
O_PARRY = "ov:Medieval/Parry.wav"
O_WWHOOSH = "ov:Medieval/Weapon Whoosh.wav"
O_SNIPER = "ov:Sci-Fi/Pulse Sniper.wav"
O_GRAVI = "ov:Sci-Fi/Gravipanzer.wav"
O_WORM = "ov:Sci-Fi/Wormhole Drive.wav"
O_PHASE = "ov:Sci-Fi/Phase Missile.wav"
O_THUNDERW = "ov:Motions and Impacts/Swoosh Thunder.wav"
O_RTHUNDER = "ov:Community Requests/Rolling Thunder.wav"
O_GONG = "ov:Motions and Impacts/Whoosh Gong.wav"
O_MEDW = "ov:Motions and Impacts/Whoosh Medieval.wav"
O_GAS = "ov:Steampunk/Steampunk Gas Ignite.wav"
O_FIREWORK = "ov:Community Requests/Firework.wav"
O_CRACK = "ov:Steampunk/Crack Turn.wav"
O_AUTOMATON = "ov:Steampunk/Automaton Activate.wav"
O_ROT = "ov:Horror/Wind Of Rotting.wav"
O_POWERUP = "ov:Medieval/Power Up.wav"

# 층: (원본, 조각 번호, 최대 길이 초, 높낮이 배율, 모드, 음량 dB, 시작 지연 초)
# 옵션: drive(포화), sub(앞쪽 저음 쿵 Hz), sub_db, click(앞쪽 딱 dB, 없으면 -8), len(최대 길이)
P = "peak"
SKX = {
    # 전사
    "rift": ([(O_EARTH, None, 1.4, 0.9, P, 0, 0), (GORE, None, 0.8, 0.8, P, -2, 0), (O_CRATE, None, 1.0, 0.85, P, -5, 0.04),
              (BOOM2, None, 1.4, 0.85, "", -4, 0), (DEBRIS, None, 0.8, 0.9, "", -9, 0.08)],
             {"drive": 2.2, "sub": 38, "sub_db": 0, "len": 1.5}),
    "slam": ([(GORE, None, 0.9, 0.7, P, 0, 0), (O_HAMMER, None, 1.2, 0.85, P, -2, 0), (BOOM1, None, 1.4, 0.9, "", -3, 0),
              (DROP2, None, 1.2, 1.0, "", -7, 0)],
             {"drive": 2.4, "sub": 36, "sub_db": 0, "len": 1.4}),
    "combo": ([(PUNCH4, 0, 0.2, 0.9, P, 0, 0), (O_KARATE, None, 0.3, 1.0, P, -4, 0.0), (SWORD, 2, 0.3, 1.0, "", -5, 0.09),
               (PUNCH4, 1, 0.2, 0.85, P, -1, 0.18), (O_DPUNCH, None, 0.6, 0.9, P, 0, 0.3), (BOOM3, None, 0.6, 1.1, "", -6, 0.3)],
              {"drive": 2.3, "sub": 60, "sub_db": -2, "len": 0.95}),
    "warcry": ([(BOOM1, None, 1.4, 0.95, "", 0, 0), (ORC, None, 1.2, 0.8, P, -3, 0.02), (O_GONG, None, 1.2, 0.75, P, -6, 0),
                (DROPM, None, 1.3, 1.0, "", -6, 0)],
               {"drive": 2.0, "sub": 45, "sub_db": -1, "len": 1.4}),
    "execute": ([(METAL, None, 0.6, 0.85, P, 0, 0), (GORE, None, 0.8, 0.9, P, -1, 0), (O_KNIFE, None, 0.6, 0.9, P, -5, 0.02),
                 (BOOM3, None, 1.0, 1.0, "", -5, 0)],
                {"drive": 2.3, "sub": 48, "sub_db": -1, "len": 1.1}),
    "bash": ([(O_SHIELD, None, 0.6, 0.8, P, 0, 0), (THUD, 0, 0.4, 0.9, P, -2, 0), (SHIELD, None, 0.5, 0.9, P, -8, 0.03),
              (BOOM2, None, 0.7, 1.2, "", -6, 0)],
             {"drive": 2.2, "sub": 55, "sub_db": -1, "len": 0.8}),
    "hook": ([(WHIP, None, 0.4, 0.9, P, 0, 0), (O_METALH, None, 0.6, 1.0, P, -2, 0.02), (PUNCH, None, 0.3, 0.85, P, -4, 0.04),
              (BOOM3, None, 0.6, 1.2, "", -7, 0)],
             {"drive": 2.1, "sub": 62, "sub_db": -2, "len": 0.75}),
    "berserk": ([(ORC, None, 1.1, 0.75, P, 0, 0), (O_DPUNCH, None, 0.6, 0.8, P, -2, 0), (RATTLE, None, 1.2, 1.0, "", -4, 0),
                 (BOOM2, None, 1.2, 0.9, "", -5, 0)],
                {"drive": 2.5, "sub": 42, "sub_db": -1, "len": 1.3}),
    "banner": ([(O_AXE, None, 0.7, 0.8, P, 0, 0), (O_REDWOOD, None, 0.8, 0.9, P, -3, 0.02), (BOOM1, None, 1.2, 1.0, "", -3, 0),
                (O_GONG, None, 1.0, 0.9, P, -9, 0.05)],
               {"drive": 2.1, "sub": 46, "sub_db": -1, "len": 1.2}),
    # 마법사
    "pillar": ([(DEATH, None, 0.8, 0.75, P, 0, 0), (O_FIRE, None, 1.2, 0.85, P, -2, 0), (FIREG, None, 1.0, 0.85, P, -4, 0.03),
                (BOOM1, None, 1.3, 1.0, "", -4, 0)],
               {"drive": 2.2, "sub": 44, "sub_db": -1, "len": 1.4}),
    "firewall": ([(O_MOLOTOV, None, 1.0, 0.85, P, 0, 0), (FIREG, None, 1.0, 1.0, P, -2, 0), (DEATH, None, 0.6, 0.9, P, -4, 0),
                  (BOOM3, None, 0.9, 1.1, "", -6, 0)],
                 {"drive": 2.1, "sub": 50, "sub_db": -2, "len": 1.1}),
    "gravity": ([(O_GRAVI, None, 1.3, 0.85, P, 0, 0), (DROP, None, 1.4, 0.9, "", -2, 0), (BOOM2, None, 1.4, 0.75, "", -3, 0),
                 (O_WORM, None, 1.2, 0.8, P, -8, 0.05)],
                {"drive": 2.3, "sub": 34, "sub_db": 0, "len": 1.5}),
    "prison": ([(ICEBLK, None, 0.9, 0.9, P, 0, 0), (ICE, None, 0.9, 0.85, P, -2, 0.01), (WOODH, None, 0.7, 0.9, P, -3, 0),
                (BOOM3, None, 0.9, 1.0, "", -6, 0)],
               {"drive": 2.0, "sub": 52, "sub_db": -2, "len": 1.1}),
    "blizzard": ([(ICE, None, 1.0, 0.8, P, 0, 0), (ICECRK, None, 1.0, 0.9, P, -2, 0.02), (O_ICE, None, 1.0, 0.85, P, -4, 0.04),
                  (GLASS, None, 0.8, 0.9, "", -6, 0.06), (BOOM2, None, 1.2, 1.0, "", -5, 0)],
                 {"drive": 2.0, "sub": 46, "sub_db": -2, "len": 1.3}),
    "chain": ([(THUNDER, None, 1.0, 1.0, P, 0, 0), (ELEC, None, 0.8, 1.0, P, -3, 0), (O_THUNDERW, None, 0.9, 1.0, P, -5, 0.03),
               (BOOM3, None, 0.8, 1.2, "", -6, 0)],
              {"drive": 2.1, "sub": 55, "sub_db": -2, "len": 1.0}),
    "missile": ([(O_PHASE, None, 0.8, 1.0, P, 0, 0), (DEATH, None, 0.5, 1.2, P, -3, 0), (WATER, None, 0.6, 1.1, P, -6, 0.02),
                 (BOOM2, None, 0.7, 1.25, "", -6, 0)],
                {"drive": 2.1, "sub": 60, "sub_db": -2, "len": 0.8}),
    # 엘프
    "bigarrow": ([(O_ARROW, None, 0.6, 0.75, P, 0, 0), (CUT, None, 0.8, 0.9, P, -3, 0), (O_ROCKET, None, 0.7, 0.85, P, -5, 0.02),
                  (BOOM2, None, 1.0, 1.05, "", -5, 0)],
                 {"drive": 2.2, "sub": 52, "sub_db": -1, "len": 1.1}),
    "snipe": ([(O_SNIPER, None, 0.7, 0.9, P, 0, 0), (WHIP, None, 0.4, 0.8, P, -3, 0), (O_ARROW, None, 0.5, 0.85, P, -4, 0.02),
               (BOOM3, None, 0.8, 1.15, "", -6, 0)],
              {"drive": 2.2, "sub": 58, "sub_db": -2, "len": 0.9}),
    "arrowrain": ([(ARROWR, None, 0.9, 0.95, P, 0, 0), (O_ARROW, None, 0.4, 1.0, P, -3, 0.0), (O_ARROW, None, 0.4, 1.12, P, -5, 0.11),
                   (O_ARROW, None, 0.4, 0.92, P, -6, 0.22), (CUT, None, 0.8, 1.1, "", -6, 0), (BOOM3, None, 0.8, 1.2, "", -7, 0)],
                  {"drive": 2.0, "sub": 62, "sub_db": -3, "len": 1.0}),
    "vault": ([(O_BOW, None, 0.5, 0.9, P, 0, 0), (O_ARROW, None, 0.4, 0.95, P, -2, 0.06), (O_MEDW, None, 0.5, 1.0, "", -6, 0),
               (THUD, 1, 0.3, 1.0, P, -5, 0)],
              {"drive": 2.0, "sub": 65, "sub_db": -3, "len": 0.7}),
    "bombtrap": ([(O_BOMB, None, 1.0, 1.0, P, 0, 0), (DEATH, None, 0.7, 0.85, P, -2, 0), (O_CRATE, None, 0.8, 1.0, P, -6, 0.03),
                  (BOOM1, None, 1.1, 1.05, "", -4, 0)],
                 {"drive": 2.2, "sub": 45, "sub_db": -1, "len": 1.2}),
    "vines": ([(O_REDWOOD, None, 0.8, 0.8, P, 0, 0), (WOODH, None, 0.7, 0.85, P, -2, 0), (O_EARTH, None, 0.8, 1.1, P, -5, 0.04),
               (BOOM2, None, 0.9, 1.1, "", -6, 0)],
              {"drive": 2.0, "sub": 50, "sub_db": -2, "len": 1.0}),
    # 성전사
    "judgment": ([(CHORD, None, 1.3, 0.9, P, 0, 0), (THUNDER, None, 1.2, 0.9, P, -2, 0), (O_HOLYM, None, 1.0, 0.85, P, -4, 0.02),
                  (BOOM1, None, 1.4, 0.95, "", -3, 0)],
                 {"drive": 2.1, "sub": 42, "sub_db": -1, "len": 1.5}),
    "purge": ([(O_SEAL, None, 1.0, 0.95, P, 0, 0), (CHORD, None, 1.1, 1.1, P, -3, 0), (BOOM3, None, 1.0, 1.0, "", -4, 0),
               (O_GONG, None, 1.0, 1.0, P, -8, 0.03)],
              {"drive": 2.0, "sub": 50, "sub_db": -2, "len": 1.2}),
    "nova": ([(O_HOLYM, None, 1.0, 0.9, P, 0, 0), (CHORD, None, 1.0, 1.2, P, -3, 0), (BOOM2, None, 1.1, 1.0, "", -4, 0),
              (GLASS, None, 0.7, 1.2, "", -9, 0.03)],
             {"drive": 2.0, "sub": 52, "sub_db": -2, "len": 1.1}),
    "release": ([(CHORD, None, 1.4, 0.8, P, 0, 0), (BOOM1, None, 1.5, 0.9, "", -2, 0), (O_POWERUP, None, 1.2, 0.9, P, -6, 0.02),
                 (DROPM, None, 1.4, 1.0, "", -6, 0)],
                {"drive": 2.1, "sub": 40, "sub_db": -1, "len": 1.5}),
    "hammerthrow": ([(O_VOXHAM, None, 0.8, 0.8, P, 0, 0), (METAL, None, 0.6, 0.8, P, -2, 0), (O_WWHOOSH, None, 0.4, 0.9, "", -8, 0),
                     (BOOM2, None, 1.0, 1.05, "", -4, 0)],
                    {"drive": 2.2, "sub": 48, "sub_db": -1, "len": 1.1}),
    "holydash": ([(O_SHIELD, None, 0.6, 0.85, P, 0, 0), (O_HOLYM, None, 0.8, 1.0, P, -3, 0.01), (THUD, 2, 0.4, 0.9, P, -4, 0),
                  (BOOM3, None, 0.8, 1.1, "", -5, 0)],
                 {"drive": 2.1, "sub": 55, "sub_db": -2, "len": 0.9}),
    "taunt": ([(BANGS, None, 0.7, 0.9, P, 0, 0), (O_SHIELD, None, 0.6, 0.75, P, -2, 0), (O_GONG, None, 1.0, 0.8, P, -5, 0.02),
               (BOOM2, None, 0.9, 1.0, "", -5, 0)],
              {"drive": 2.1, "sub": 50, "sub_db": -2, "len": 1.0}),
    "martyr": ([(GORE, None, 0.8, 0.8, P, 0, 0), (CHORD, None, 1.2, 0.8, P, -3, 0), (BOOM1, None, 1.3, 0.9, "", -3, 0),
                (DROP2, None, 1.2, 1.0, "", -7, 0)],
               {"drive": 2.2, "sub": 42, "sub_db": -1, "len": 1.3}),
    # 네크로맨서
    "corpseboom": ([(GORE, None, 0.8, 0.85, P, 0, 0), (DEATH, None, 0.8, 0.8, P, -1, 0), (BLOOD, None, 0.4, 0.8, "", -3, 0.02),
                    (O_ACID, None, 0.8, 0.9, P, -7, 0.04), (BOOM3, None, 1.0, 0.95, "", -4, 0)],
                   {"drive": 2.4, "sub": 44, "sub_db": -1, "len": 1.2}),
    "golem": ([(O_VOXHAM, None, 0.8, 0.7, P, 0, 0), (WOODH, None, 0.8, 0.75, P, -2, 0), (O_AUTOMATON, None, 1.0, 0.7, P, -7, 0.05),
               (BOOM2, None, 1.4, 0.8, "", -3, 0), (DROP2, None, 1.2, 0.9, "", -7, 0)],
              {"drive": 2.3, "sub": 36, "sub_db": 0, "len": 1.5}),
    "scythe": ([(SLICE, None, 0.7, 0.85, P, 0, 0), (GORE, None, 0.7, 1.0, P, -2, 0.01), (O_NECRO, None, 0.9, 0.85, P, -5, 0.02),
                (BOOM3, None, 0.9, 1.0, "", -5, 0)],
               {"drive": 2.2, "sub": 50, "sub_db": -1, "len": 1.0}),
    "deadgate": ([(BRAAM, None, 1.5, 0.9, P, 0, 0), (GORE, None, 0.8, 0.75, P, -2, 0), (O_DOOR, None, 0.9, 0.75, P, -4, 0.02),
                  (DROP, None, 1.4, 0.9, "", -4, 0), (EVIL, None, 1.2, 0.9, P, -9, 0.05)],
                 {"drive": 2.2, "sub": 36, "sub_db": 0, "len": 1.6}),
    "lich": ([(O_NECRO, None, 1.2, 0.8, P, 0, 0), (EVIL, None, 1.2, 0.85, P, -3, 0), (BOOM1, None, 1.4, 0.85, "", -3, 0),
              (TENT, None, 1.0, 0.9, P, -8, 0.05)],
             {"drive": 2.2, "sub": 40, "sub_db": -1, "len": 1.5}),
    "plague": ([(O_ACID, None, 1.0, 0.85, P, 0, 0), (BLOOD, None, 0.4, 0.75, "", -2, 0), (O_ROT, None, 1.0, 0.9, "", -6, 0.03),
                (BOOM2, None, 1.0, 1.1, "", -5, 0)],
               {"drive": 2.1, "sub": 50, "sub_db": -2, "len": 1.1}),
    "bonevolley": ([(O_KNIFE, None, 0.6, 0.85, P, 0, 0), (WOODH, None, 0.5, 1.1, P, -3, 0), (PUNCH4, 2, 0.2, 0.8, P, -3, 0.07),
                    (PUNCH4, 3, 0.2, 0.9, P, -5, 0.14), (BOOM3, None, 0.8, 1.1, "", -5, 0)],
                   {"drive": 2.3, "sub": 56, "sub_db": -2, "len": 0.85}),
}


def _click(n, db):
    """맨 앞 딱: 고역 노이즈 12ms (작은 폰 스피커에서도 '맞았다'가 들리게)"""
    m = min(n, int(R * 0.012))
    rng = np.random.default_rng(7)
    x = rng.standard_normal(m).astype(np.float32)
    x = sosfilt(butter(2, 1800, "high", fs=R, output="sos"), x).astype(np.float32)
    x *= np.exp(-np.arange(m) / (R * 0.003)) * 10 ** (db / 20)
    out = np.zeros(n, np.float32)
    out[:m] = x / (np.abs(x).max() + 1e-9) * 10 ** (db / 20)
    return out


def load(src, cache, dirs, ovani):
    if src.startswith("ov:"):
        if not ovani:
            raise FileNotFoundError(src + " (--ovani 없음)")
        path = os.path.join(ovani, src[3:])
        if not os.path.exists(path):
            raise FileNotFoundError(src)
    else:
        path = find(dirs, src)
        if path is None:
            raise FileNotFoundError(src)
    if path not in cache:
        cache[path] = decode(path)
    return cache[path]


def build(layers, opt, dirs, ovani, cache):
    parts = []
    for src, seg, ml, pitch, mode, gain, delay in layers:
        x = load(src, cache, dirs, ovani)
        try:
            y = make(x, seg, ml, pitch, mode)
        except IndexError:
            y = make(x, None, ml, pitch, mode)
        pad = np.zeros(int(delay * R), np.float32)
        parts.append(np.concatenate([pad, y * 10 ** (gain / 20)]))
    n = min(max(len(p) for p in parts), int(opt.get("len", 1.6) * R))
    n = max(n, int(R * 0.6))
    out = np.zeros(n, np.float32)
    for p in parts:
        m = min(n, len(p))
        out[:m] += p[:m]
    out += _click(n, opt.get("click", -8))
    y = finish(out, opt)
    # 앞 무음 없애기(첫 소리가 -30dB 넘는 곳부터)
    th = np.abs(y).max() * 10 ** (-30 / 20)
    k = int(np.argmax(np.abs(y) > th))
    if k > 0:
        y = y[k:]
    if len(y) < int(R * 0.6):
        y = np.concatenate([y, np.zeros(int(R * 0.6) - len(y), np.float32)])
    return y


def stats(y):
    pk = 20 * np.log10(np.abs(y).max() + 1e-12)
    a = y[: int(R * 0.3)]
    rms = 20 * np.log10(np.sqrt(np.mean(a ** 2)) + 1e-12)
    return pk, rms


def main():
    ovani = None
    dirs = []
    for a in sys.argv[1:]:
        if a.startswith("--ovani="):
            ovani = os.path.expanduser(a.split("=", 1)[1])
        else:
            dirs.append(os.path.expanduser(a))
    if not dirs:
        print(__doc__)
        sys.exit(1)
    cache, miss = {}, []
    print(f"{'id':12s} {'sec':>5s} {'peak':>6s} {'rms0.3':>7s}")
    for sid, (layers, opt) in SKX.items():
        try:
            y = build(layers, opt, dirs, ovani, cache)
        except FileNotFoundError as e:
            miss.append(f"{sid} ({e})")
            continue
        name = "sfx_skx_" + sid
        assert name.startswith("sfx_skx_")
        write(name, y)
        pk, rms = stats(y)
        print(f"{sid:12s} {len(y) / R:5.2f} {pk:6.1f} {rms:7.1f}")
    print(f"만듦 {len(SKX) - len(miss)}개, 없음 {len(miss)}개")
    for m in miss:
        print("  없음:", m)


if __name__ == "__main__":
    main()
