#!/usr/bin/env python3
"""Generates logo.svg — Vietnamese Serenity bonsai + terraced paddies.

References:
- Fukien-tea bonsai: thick S-curved trunk, horizontal branch pads, dense
  small-leaf canopy with brighter new growth on top, shallow stone pot.
- Terraced rice fields: flooded steps with curved earth banks, water
  reflecting the sky, neat rows of young sprouts.
"""
import math
import random

random.seed(7)

LUSH = "#6B8E23"      # Lush Paddy
SPROUT = "#A9C961"    # Tender Sprout
SUNSET = "#F4A460"    # Warm Sunset
MISTY = "#E0CFA0"     # Misty Sky
EARTH = "#5C4033"     # Rich Earth
LEAF = "#8FBC8F"      # Bonsai Leaf
ROCK = "#708090"      # Rock & Shadow
BAMBOO = "#D2B48C"    # Bamboo Beige
RICE = "#FAF6E9"      # rice paper (water highlight)

W = H = 1024
out = []

def add(s):
    out.append(s)

# ---------------------------------------------------------------- sky
add(f'''<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">
<defs>
  <linearGradient id="sky" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="{RICE}"/>
    <stop offset="0.55" stop-color="{MISTY}" stop-opacity="0.55"/>
    <stop offset="1" stop-color="{MISTY}"/>
  </linearGradient>
  <radialGradient id="sunGlow" cx="0.5" cy="0.5" r="0.5">
    <stop offset="0" stop-color="{SUNSET}" stop-opacity="0.85"/>
    <stop offset="0.65" stop-color="{SUNSET}" stop-opacity="0.35"/>
    <stop offset="1" stop-color="{SUNSET}" stop-opacity="0"/>
  </radialGradient>
  <linearGradient id="water" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="{RICE}"/>
    <stop offset="1" stop-color="{MISTY}"/>
  </linearGradient>
  <linearGradient id="water2" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="{MISTY}"/>
    <stop offset="1" stop-color="#CDBC8D"/>
  </linearGradient>
  <linearGradient id="field" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="{SPROUT}"/>
    <stop offset="1" stop-color="{LUSH}"/>
  </linearGradient>
</defs>
<rect width="{W}" height="{H}" fill="url(#sky)"/>''')

# ------------------------------------------------------------- sun
add(f'<circle cx="760" cy="250" r="230" fill="url(#sunGlow)"/>')
add(f'<circle cx="760" cy="250" r="96" fill="{SUNSET}" opacity="0.9"/>')

# soft mist clouds (overcast reference)
for cx, cy, rx, ry, op in [(230, 180, 190, 34, 0.5), (480, 120, 240, 40, 0.4),
                            (820, 420, 180, 30, 0.35), (150, 420, 150, 26, 0.3)]:
    add(f'<ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" fill="{RICE}" opacity="{op}"/>')

# ------------------------------------------- terraced paddies (back)
# Water-filled steps with curved earth banks.
add(f'<path d="M0 560 Q 256 520 512 545 T 1024 535 L 1024 1024 L 0 1024 Z" fill="url(#water)"/>')
add(f'<path d="M0 560 Q 256 520 512 545 T 1024 535" fill="none" stroke="{BAMBOO}" stroke-width="16"/>')
add(f'<path d="M0 560 Q 256 520 512 545 T 1024 535" fill="none" stroke="{EARTH}" stroke-width="6" opacity="0.5"/>')

add(f'<path d="M0 680 Q 300 630 620 665 T 1024 655 L 1024 1024 L 0 1024 Z" fill="url(#water2)"/>')
add(f'<path d="M0 680 Q 300 630 620 665 T 1024 655" fill="none" stroke="{BAMBOO}" stroke-width="20"/>')
add(f'<path d="M0 680 Q 300 630 620 665 T 1024 655" fill="none" stroke="{EARTH}" stroke-width="8" opacity="0.6"/>')

# sun reflection on water
add(f'<ellipse cx="760" cy="640" rx="70" ry="14" fill="{SUNSET}" opacity="0.35"/>')
add(f'<ellipse cx="760" cy="700" rx="50" ry="10" fill="{SUNSET}" opacity="0.25"/>')

# Front field (planted terrace)
add(f'<path d="M0 800 Q 340 745 680 790 T 1024 780 L 1024 1024 L 0 1024 Z" fill="url(#field)"/>')
add(f'<path d="M0 800 Q 340 745 680 790 T 1024 780" fill="none" stroke="{EARTH}" stroke-width="12" opacity="0.45"/>')

# ---- sprout rows on the front field: neat planted lines
def bank_y(x, x0=0, x1=1024):
    # approximate the front field top curve
    return 800 + (790 - 800) * (x / 1024) + 26 * math.sin(x / 1024 * math.pi)

for row in range(5):
    y_base = 838 + row * 40
    n = 26
    for i in range(n):
        x = 20 + i * (990 / n) + (row % 2) * 18 + random.uniform(-14, 14)
        if x > 1010:
            continue
        y = y_base + 10 * math.sin(x / 1024 * math.pi) + random.uniform(-5, 5)
        h = random.uniform(12, 24)
        r = random.random()
        col = SPROUT if r < 0.55 else (LEAF if r < 0.85 else LUSH)
        # small V sprout: two strokes
        add(f'<path d="M{x:.0f} {y:.0f} q -5 -{h*0.6:.0f} -8 -{h:.0f} M{x:.0f} {y:.0f} '
            f'q 5 -{h*0.6:.0f} 8 -{h:.0f} " '
            f'stroke="{col}" stroke-width="3.2" fill="none" stroke-linecap="round" '
            f'opacity="{random.uniform(0.65,0.9):.2f}"/>')

# --------------------------------------------- bonsai: pot (shallow stone)
POT_CX = 500
add(f'<ellipse cx="{POT_CX}" cy="792" rx="215" ry="34" fill="#00000022"/>' )  # soft shadow
# bowl
add(f'<path d="M{POT_CX-195} 745 Q {POT_CX-190} 800 {POT_CX-120} 812 '
    f'L {POT_CX+120} 812 Q {POT_CX+190} 800 {POT_CX+195} 745 Z" fill="{ROCK}"/>')
add(f'<path d="M{POT_CX-195} 745 Q {POT_CX-190} 800 {POT_CX-120} 812 '
    f'L {POT_CX+120} 812 Q {POT_CX+190} 800 {POT_CX+195} 745 Z" fill="none" stroke="{EARTH}" stroke-width="5" opacity="0.4"/>')
# rim
add(f'<ellipse cx="{POT_CX}" cy="745" rx="195" ry="26" fill="{LEAF}" opacity="0.9"/>')  # moss top
add(f'<ellipse cx="{POT_CX}" cy="742" rx="195" ry="24" fill="none" stroke="{ROCK}" stroke-width="10"/>')
# feet
add(f'<rect x="{POT_CX-130}" y="808" width="42" height="18" rx="6" fill="{ROCK}"/>')
add(f'<rect x="{POT_CX+88}" y="808" width="42" height="18" rx="6" fill="{ROCK}"/>')
# moss texture
for _ in range(14):
    mx = POT_CX + random.uniform(-160, 160)
    my = 742 + random.uniform(-12, 8)
    add(f'<circle cx="{mx:.0f}" cy="{my:.0f}" r="{random.uniform(3,7):.0f}" '
        f'fill="{LUSH}" opacity="{random.uniform(0.3,0.55):.2f}"/>')

# --------------------------------------------- bonsai: trunk (tapered S-curve)
# Left edge goes up with a strong S; right edge comes back down, tapering
# from a wide base to a slim crown — like the reference bonsai.
add(f'''<path d="M{POT_CX-70} 742
  C {POT_CX-40} 716, {POT_CX-8} 700, {POT_CX-14} 664
  C {POT_CX-20} 630, {POT_CX-64} 606, {POT_CX-56} 566
  C {POT_CX-49} 530, {POT_CX+2} 520, {POT_CX+6} 484
  C {POT_CX+9} 452, {POT_CX-14} 436, {POT_CX-10} 404
  L {POT_CX+22} 400
  C {POT_CX+30} 428, {POT_CX+52} 448, {POT_CX+50} 480
  C {POT_CX+47} 522, {POT_CX-8} 540, {POT_CX-4} 572
  C {POT_CX+1} 606, {POT_CX+48} 630, {POT_CX+42} 668
  C {POT_CX+37} 704, {POT_CX+66} 720, {POT_CX+86} 742
  Z" fill="{EARTH}"/>''')
# bark highlight (subtle, along the left edge)
add(f'''<path d="M{POT_CX-48} 730
  C {POT_CX-24} 706, {POT_CX+2} 694, {POT_CX-2} 664
  C {POT_CX-7} 634, {POT_CX-46} 608, {POT_CX-40} 570
  C {POT_CX-34} 538, {POT_CX+14} 524, {POT_CX+17} 490"
  stroke="#6E5142" stroke-width="7" fill="none" stroke-linecap="round" opacity="0.7"/>''')
# root flare
add(f'<path d="M{POT_CX-84} 742 q 30 -22 62 -20 q 40 2 62 20 Z" fill="{EARTH}"/>')
# left branch (horizontal, from mid-trunk)
add(f'<path d="M{POT_CX-44} 566 C {POT_CX-120} 544, {POT_CX-190} 540, {POT_CX-258} 502 '
    f'C {POT_CX-190} 504, {POT_CX-110} 512, {POT_CX-40} 532 Z" fill="{EARTH}"/>')
# right branch (higher)
add(f'<path d="M{POT_CX+40} 470 C {POT_CX+130} 442, {POT_CX+220} 438, {POT_CX+296} 410 '
    f'C {POT_CX+236} 452, {POT_CX+150} 468, {POT_CX+52} 492 Z" fill="{EARTH}"/>')

# --------------------------------------------- canopy pads with leaf texture
PADS = [
    # cx, cy, rx, ry, density
    (POT_CX + 10, 320, 235, 95, 150),   # top pad
    (POT_CX - 260, 470, 170, 72, 95),   # left pad
    (POT_CX + 300, 380, 175, 74, 95),   # right pad
    (POT_CX - 60, 235, 130, 55, 55),    # crown bump
]

def leaf_color(px, py, pad):
    cx, cy, rx, ry, _ = pad
    t = (cy - py) / ry  # -1 bottom .. +1 top
    r = random.random()
    if t > 0.35 and r < 0.55:
        return SPROUT
    if t > -0.2 and r < 0.35:
        return LUSH
    return LEAF if r < 0.75 else LUSH

for pad in PADS:
    cx, cy, rx, ry, n = pad
    # base pad silhouette
    add(f'<ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" fill="{LUSH}" opacity="0.55"/>')
    for _ in range(n):
        a = random.uniform(0, 2 * math.pi)
        rr = math.sqrt(random.random())
        px = cx + rr * rx * math.cos(a)
        py = cy + rr * ry * math.sin(a)
        col = leaf_color(px, py, pad)
        lw = random.uniform(9, 16)
        rot = random.uniform(0, 180)
        add(f'<ellipse cx="{px:.0f}" cy="{py:.0f}" rx="{lw:.0f}" ry="{lw*0.62:.0f}" '
            f'fill="{col}" opacity="{random.uniform(0.75,1):.2f}" '
            f'transform="rotate({rot:.0f} {px:.0f} {py:.0f})"/>')

# a few bright new-growth sparkles on top
for _ in range(18):
    cx, cy, rx, ry, _ = PADS[0]
    px = cx + random.uniform(-rx*0.7, rx*0.7)
    py = cy - random.uniform(ry*0.2, ry*0.8)
    add(f'<circle cx="{px:.0f}" cy="{py:.0f}" r="{random.uniform(3,6):.0f}" fill="{SPROUT}"/>')

add('</svg>')
open('/Users/bonsaitri/BonsaiMusicplayer/assets/brand/logo.svg', 'w').write('\n'.join(out))
print('logo.svg written')