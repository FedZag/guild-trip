#!/usr/bin/env python3
# Guild Trip: Erkennungsmelodien je Klasse (Nutzer 02.12.2026: "mit Streichern und Fanfaren und allem, was es so gibt").
# Eigene Kompositionen (Noten hier im Skript) -> MIDI -> fluidsynth mit der freien Klangsammlung GeneralUser GS -> OGG.
#   python3 -I scripts/make_jingles.py [KLASSE ...]     (ohne Angabe: alle fertigen)
import os, struct, subprocess, sys, tempfile

SF2 = "/usr/share/minuet/soundfonts/GeneralUser-v1.47.sf2"
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "src", "ONE_Core", "Sounds")
TPB = 480  # Ticks je Viertel

def vlq(n):
    out = [n & 0x7F]
    n >>= 7
    while n:
        out.insert(0, (n & 0x7F) | 0x80)
        n >>= 7
    return bytes(out)

class Song:
    def __init__(self, bpm):
        self.bpm, self.ev, self.prog, self.length = bpm, [], {}, 8
    def program(self, ch, prog):
        self.prog[ch] = prog
    def note(self, ch, beat, pitch, dur, vel=96):
        t0, t1 = int(beat * TPB), int((beat + dur) * TPB)
        self.ev.append((t0, 1, bytes([0x90 | ch, pitch, vel])))
        self.ev.append((t1, 0, bytes([0x80 | ch, pitch, 0])))
    def chord(self, ch, beat, pitches, dur, vel=90):
        for p in pitches: self.note(ch, beat, p, dur, vel)
    def cc(self, ch, beat, num, val):
        self.ev.append((int(beat * TPB), 0, bytes([0xB0 | ch, num, max(0, min(127, int(val)))])))
    def swell(self, ch, b0, b1, v0, v1, steps=24):
        for i in range(steps + 1):
            self.cc(ch, b0 + (b1 - b0) * i / steps, 11, v0 + (v1 - v0) * i / steps)
    def midi(self):
        tr = bytearray()
        tr += vlq(0) + b"\xFF\x51\x03" + struct.pack(">I", int(60000000 / self.bpm))[1:]
        for ch, p in sorted(self.prog.items()):
            tr += vlq(0) + bytes([0xC0 | ch, p])
            tr += vlq(0) + bytes([0xB0 | ch, 91, 70])   # Hall
            tr += vlq(0) + bytes([0xB0 | ch, 7, 110])   # Lautstaerke
        last = 0
        for t, _, data in sorted(self.ev, key=lambda e: (e[0], e[1])):
            tr += vlq(t - last) + data
            last = t
        tr += vlq(TPB * 2) + b"\xFF\x2F\x00"
        return b"MThd" + struct.pack(">IHHH", 6, 0, 1, TPB) + b"MTrk" + struct.pack(">I", len(tr)) + bytes(tr)

# Kanaele: 0 Streicher, 1 Blech, 2 Horn, 3 Chor, 4 Harfe, 5 Glockenspiel/Celesta, 6 Pauke, 7 Holz, 8 Extra, 9 Schlagzeug
def mage():
    # langsam und mystisch (Nutzer 02.12.2026): Moll mit tiefem Grundton, Chor und Harfe, Horn-Motiv,
    # am Ende oeffnet sich alles zu Dur (vom Geheimnis zur Magie)
    s = Song(66)
    s.program(0, 48); s.program(1, 61); s.program(2, 60); s.program(3, 53); s.program(4, 46)
    s.program(5, 8); s.program(6, 47); s.program(7, 73); s.program(8, 49)
    # 1) tiefer Grundton (Streicher + Chor "ooh"), schwillt aus dem Nichts an; Harfe zieht langsam Dm(add9) hinauf
    s.swell(0, 0, 2.0, 15, 95); s.swell(3, 0, 2.0, 10, 85)
    s.chord(0, 0, [38, 45, 50], 3.2, 80)
    s.chord(3, 0.3, [62, 65, 69], 2.9, 70)
    for i, p in enumerate([50, 57, 62, 64, 65, 69, 74, 76, 77]): s.note(4, i * 0.22, p, 2.4, 60 + i * 3)
    for i, p in enumerate([89, 88, 86, 81]): s.note(5, 1.0 + i * 0.35, p, 0.9, 50)
    for i in range(10): s.note(6, 1.6 + i * 0.14, 38, 0.12, 25 + i * 5)
    s.note(9, 1.8, 52, 1.6, 40)
    # 2) Horn allein: A - D - E - F ... (Moll), Streicher wechseln nach B-Dur (Trugschluss, geheimnisvoll)
    hm = [(2.2, 57, .5), (2.7, 62, .5), (3.2, 64, .5), (3.7, 65, 1.0)]
    for b, p, d in hm: s.note(2, b, p, d, 92)
    s.note(7, 3.7, 81, 1.0, 60)
    s.chord(0, 3.2, [46, 53, 58, 62], 1.6, 88)
    s.chord(3, 3.2, [62, 65, 70], 1.6, 78)
    # 3) ruhiger Ausklang (Nutzer 02.12.2026: "ab Sekunde 4 etwas uebertrieben, es kann ruhig zu Ende gehen"):
    #    sanfter D-Dur-Akkord in Streichern und Chor, Harfe und ein paar Celesta-Toene, kein Becken, keine Pauke
    top = 4.8
    s.chord(0, top, [38, 50, 57, 62, 66], 2.6, 70)
    s.chord(3, top, [62, 66, 69], 2.6, 68)
    for i, p in enumerate([62, 66, 69, 74]): s.note(4, top + i * 0.18, p, 2.4, 62)
    for i, p in enumerate([86, 90, 93]): s.note(5, top + 0.5 + i * 0.4, p, 1.2, 45)
    s.swell(0, top, top + 2.6, 80, 15); s.swell(3, top, top + 2.6, 75, 10)
    s.length = top + 2.4
    return s


# ===== Gemeinsamer Aufbau wie beim Magier (Nutzer 02.12.2026): geheimnisvoller Anfang, Motiv, ruhiger Ausklang =====
# progs: Kanal -> Instrument; intro/mid/end: Akkorde (MIDI-Noten); arp: Harfen-/Zupf-Toene; motif: (Schlag, Ton, Dauer)
def build(bpm, progs, intro, mid, end, arp, motif, sparkle=(), perc=None, lead=2, arpch=4, motif_vel=90, extra=None):
    s = Song(bpm)
    for ch, pr in progs.items(): s.program(ch, pr)
    s.swell(0, 0, 2.0, 15, 92); s.swell(3, 0, 2.0, 10, 80)
    s.chord(0, 0, intro, 3.2, 80)
    s.chord(3, 0.3, [n for n in intro if n >= 55][:3] or intro[-3:], 2.9, 68)
    for i, p in enumerate(arp): s.note(arpch, i * 0.22, p, 2.2, 58 + i * 3)
    for b, p, d in motif: s.note(lead, b, p, d, motif_vel)
    s.chord(0, 3.2, mid, 1.6, 86)
    s.chord(3, 3.2, [n for n in mid if n >= 55][:3] or mid[-3:], 1.6, 74)
    top = 4.8
    s.chord(0, top, end, 2.6, 72)
    s.chord(3, top, [n for n in end if n >= 55][:3] or end[-3:], 2.6, 66)
    for i, p in enumerate([n for n in end if n >= 50][:4]): s.note(arpch, top + i * 0.18, p + 12, 2.4, 60)
    for i, p in enumerate(sparkle): s.note(5, top + 0.5 + i * 0.4, p, 1.2, 45)
    s.swell(0, top, top + 2.6, 80, 15); s.swell(3, top, top + 2.6, 75, 10)
    if perc: perc(s)
    if extra: extra(s)
    s.length = top + 2.4
    return s

def warrior():
    # Kampfgeist, aber ruhig: E-Moll, tiefe Streicher, Kriegstrommeln, Horn-Ruf (kein Trompeten-Geschmetter)
    def perc(s):
        for i, b in enumerate([0, 0.75, 1.5, 1.75, 2.25, 3.0, 3.75, 4.0]): s.note(9, b, 41 if i % 2 else 45, 0.3, 70 + i * 5)
        s.note(6, 4.8, 40, 1.4, 90)
    return build(76, {0: 48, 2: 60, 3: 52, 4: 46, 5: 14, 6: 47},
        [28, 40, 47, 52], [36, 48, 55, 60], [28, 40, 47, 52, 56, 59],
        [52, 55, 59, 64, 67, 71, 76], [(2.2, 52, .5), (2.7, 59, .5), (3.2, 64, .75), (3.95, 62, .25), (4.2, 64, 1.0)],
        sparkle=(76, 83), perc=perc, motif_vel=100)

def paladin():
    # erhaben, Licht: Es-Dur, Chor und Orgel, Glocken, edles Horn
    def extra(s):
        s.chord(8, 0.4, [51, 58, 63], 2.6, 55); s.chord(8, 4.8, [51, 58, 63, 67], 2.6, 55)
        s.note(5, 4.8, 75, 2.0, 60)
    return build(68, {0: 48, 2: 60, 3: 52, 4: 46, 5: 14, 8: 19},
        [39, 51, 58, 63], [44, 56, 60, 63], [39, 51, 58, 63, 67, 70],
        [51, 55, 58, 63, 67, 70, 75], [(2.2, 58, .5), (2.7, 63, .5), (3.2, 65, .5), (3.7, 67, 1.0)],
        sparkle=(82, 87), extra=extra)

def hunter():
    # Wildnis, Jagd: A-Dorisch, Jagdhorn-Ruf, Floete, gezupfte Streicher, Handtrommeln
    def perc(s):
        for i, b in enumerate([0.5, 1.0, 1.25, 1.75, 2.5, 3.0, 3.25, 3.75]): s.note(9, b, 60 if i % 2 else 61, 0.2, 55 + i * 4)
    def extra(s):
        for i, p in enumerate([81, 79, 76, 74, 76]): s.note(7, 3.4 + i * 0.25, p, 0.4, 70)
    return build(80, {0: 48, 2: 60, 3: 53, 4: 45, 5: 73, 7: 73},
        [33, 45, 52, 57], [31, 43, 50, 55], [33, 45, 52, 57, 61, 64],
        [57, 60, 64, 66, 69, 72], [(2.2, 57, .4), (2.6, 64, .4), (3.0, 69, .9), (3.9, 67, .3), (4.2, 69, .9)],
        sparkle=(81,), perc=perc, extra=extra, motif_vel=98)

def rogue():
    # verschlagen, Schatten: C-Moll, Pizzicato, Klarinette, leises Tremolo, ein Fingerschnipp
    def perc(s):
        for b in (1.0, 2.0, 3.0, 4.0): s.note(9, b, 75, 0.1, 60)
    return build(84, {0: 44, 2: 71, 3: 53, 4: 45, 5: 11},
        [36, 48, 51, 55], [32, 44, 48, 51], [36, 48, 55, 60, 63],
        [48, 51, 55, 58, 60, 63, 67], [(2.2, 60, .35), (2.55, 63, .35), (2.9, 62, .35), (3.25, 59, .35), (3.6, 60, 1.2)],
        sparkle=(84, 87), perc=perc, motif_vel=85)

def priest():
    # Stille, Licht, Gebet: G-Dur, grosser Chor, Harfe, Celesta, eine Glocke
    def extra(s):
        s.note(8, 0.0, 67, 2.5, 60); s.note(8, 4.8, 79, 2.5, 55)
    return build(60, {0: 48, 2: 52, 3: 53, 4: 46, 5: 8, 8: 14},
        [43, 55, 62, 67], [48, 60, 64, 67], [43, 55, 62, 67, 71, 74],
        [55, 59, 62, 67, 71, 74, 79], [(2.2, 71, .6), (2.8, 74, .6), (3.4, 76, .6), (4.0, 74, 1.0)],
        sparkle=(86, 91, 95), extra=extra, motif_vel=80)

def shaman():
    # Erde und Geister: D-Moll pentatonisch, Trommeln, Panfloete, Cello-Bordun
    def perc(s):
        for i, b in enumerate([0, 0.5, 1.0, 1.5, 1.75, 2.0, 2.5, 3.0, 3.5, 3.75, 4.0]): s.note(9, b, (41, 43, 45)[i % 3], 0.3, 60 + i * 3)
        s.note(9, 4.8, 41, 0.6, 85)
    return build(80, {0: 42, 2: 75, 3: 52, 4: 46, 5: 108},
        [26, 38, 45, 50], [24, 36, 43, 48], [26, 38, 45, 50, 53, 57],
        [50, 53, 55, 57, 60, 62, 65], [(2.2, 62, .5), (2.7, 65, .5), (3.2, 67, .4), (3.6, 69, .4), (4.0, 67, .9)],
        sparkle=(74, 77), perc=perc, motif_vel=88)

def warlock():
    # duester, verboten: B-Moll/Phrygisch, tiefe Streicher, dunkler Chor, Orgel, eine unheimliche Celesta
    def extra(s):
        s.chord(8, 0.0, [34, 41, 46], 3.0, 60); s.chord(8, 4.8, [34, 41, 46, 49], 2.6, 55)
        s.note(6, 4.8, 34, 1.6, 70)
    return build(60, {0: 48, 2: 42, 3: 52, 4: 46, 5: 8, 6: 47, 8: 19},
        [34, 46, 49, 53], [35, 47, 50, 54], [34, 46, 53, 58, 61],
        [46, 49, 53, 54, 58, 61], [(2.2, 46, .6), (2.8, 47, .6), (3.4, 49, .6), (4.0, 46, 1.0)],
        sparkle=(82, 85), extra=extra, motif_vel=95)

def druid():
    # Wald, Atem der Natur: F-Lydisch, Harfe, Floete und Oboe, weiche Streicher
    def extra(s):
        for i, p in enumerate([77, 79, 81, 84]): s.note(7, 2.4 + i * 0.3, p, 0.5, 62)
    return build(70, {0: 48, 2: 68, 3: 53, 4: 46, 5: 8, 7: 73},
        [29, 41, 48, 53], [31, 43, 50, 55], [29, 41, 48, 53, 57, 60],
        [53, 57, 59, 60, 64, 65, 69], [(2.2, 65, .5), (2.7, 67, .5), (3.2, 69, .5), (3.7, 71, .3), (4.0, 72, 1.0)],
        sparkle=(84, 89), extra=extra, motif_vel=85)

SONGS = {"MAGE": mage, "WARRIOR": warrior, "PALADIN": paladin, "HUNTER": hunter, "ROGUE": rogue, "PRIEST": priest,
         "SHAMAN": shaman, "WARLOCK": warlock, "DRUID": druid}

def render(name, song):
    os.makedirs(OUT, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        mid, wav = os.path.join(tmp, "j.mid"), os.path.join(tmp, "j.wav")
        open(mid, "wb").write(song.midi())
        subprocess.run(["fluidsynth", "-ni", "-q", "-g", "0.8", "-r", "44100", "-F", wav, SF2, mid],
                       check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        ogg = os.path.join(OUT, "Jingle_%s.ogg" % name)
        # Stille am Ende kappen, sanft ausblenden, Lautheit angleichen
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", wav, "-af",
                        "silenceremove=stop_periods=-1:stop_duration=0.4:stop_threshold=-55dB,afade=t=out:st=%.2f:d=1.2,loudnorm=I=-18:TP=-2" % (song.length * 60 / song.bpm + 0.4),
                        "-ar", "44100", "-ac", "2", "-c:a", "libvorbis", "-q:a", "5", ogg], check=True)
        return ogg

if __name__ == "__main__":
    names = [a.upper() for a in sys.argv[1:]] or list(SONGS)
    for n in names:
        print(render(n, SONGS[n]()))
