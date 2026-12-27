"""Every sound effect in DREAD, layered from CC0/CC-BY recordings and synthesis.  usage: sfx.py [name-prefix ...]"""
import sys, json, os, glob
from multiprocessing import Pool
import dsp; from dsp import *
OUT = HERE + '/../../game/audio/sfx/'; X = {}
def D(name, k=1, lv=-12, q=.45):
    def w(f): X[name] = (k, lv, q, f); return f
    return w
def r(a, b): return float(dsp.rng.uniform(a, b))
click = lambda f=3200, s=.03: mix((burst(s, f * .6, f * 1.6, .004), 0), (burst(s, 700, 1600, .008), -6))
SHARP = {'explosion', 'anvil', 'churchbell', 'gong', 'revolver', 'pistol', 'shotgun', 'rifle', 'cannon', 'splash', 'door', 'thunder', 'glass', 'flameon', 'whoosh', 'nailgun'}
def cut_on(c, i, sec, **k): return cut(strike(src(c, i, **k), sec, .12 if c in SHARP else min(sec * .5, .7)), sec)
def hit(c, i, sec=.4, k=8): p = pieces(src(c, i), k, sec=sec); return p[dsp.rng.integers(len(p))]
mech = lambda i, sec=.25: hit('mech', i, sec)
# ------------------------------------------------------------------ guns
def shot(c, i, sec, low, drive=2.2, semi=0, body=0, crack=0):
    x = pit(cut_on(c, i, sec), semi); return sat(mix((hp(x, 90), 0), (thump(170, low, .30, 30), 1 + body), (burst(.09, 1800, 11000, .012), -5 + crack), (burst(.25, 150, 900, .05), -6 + body)), drive)
D('fire_pistol', 4, -6)(lambda i: shot('pistol', i, .8, 58, 2.6, r(-1, 0)))
D('fire_shotgun', 4, -4)(lambda i: sat(mix((shot('shotgun', i, 1.1, 40, 3.0, r(-2, -1), 4), 0), (lp(cut_on('cannon', i, .9), 500), 0)), 1.6))
D('fire_carbine', 5, -6)(lambda i: shot('rifle', i, .42, 66, 2.6, r(-.5, .5), -2, 2))
D('fire_harpoon', 3, -6)(lambda i: mix((thump(240, 60, .22, 40), 2), (cut(hp(src('steam', i), 700), .5), -5), (cut_on('harpoonrope', i, .9), 0), (mech(1), -4), (dec(noise(.12), .03), -8)))
D('fire_revolver', 4, -3)(lambda i: sat(mix((shot('revolver', i, 1.4, 36, 3.4, r(-3, -2), 5, 2), 0), (lp(cut_on('explosion', i, 1.0), 300), -1)), 1.6))
D('fire_censer', 3, -6)(lambda i: mix((thump(210, 48, .4, 18), 3), (pit(cut_on('cannon', i, .7), 3), -3), (cut(src('chain', i), .5), -8), (cut(hp(src('steam', i + 1), 900), .4), -9)))
D('fire_vigil', 3, -10)(lambda i: mix((cut_on('flameon', i, .9), 0), (thump(120, 50, .3), -4)))
D('fire_choir', 4, -5)(lambda i: sat(mix((pit(cut_on('gong', i, 1.4), 7 + r(-1, 1)), 0), (cut(pit(src('choir', i), 5), 1.3), 0), (thump(150, 36, .5, 14), 3), (pit(cut(src('organ', i), .9), [0, 3, -5, 7][i]), -3), (burst(.1, 2000, 9000, .02), -6)), 2.2))
D('alt_pistol', 2, -5)(lambda i: sat(mix((shot('pistol', i, .7, 60, 3), 0), (shot('pistol', i + 1, .7, 60, 3), -1, .075), (shot('pistol', i + 2, .7, 60, 3), 0, .15)), 1.5))
D('alt_shotgun', 3, -3)(lambda i: sat(mix((shot('shotgun', i, 1.2, 34, 3.4, -4, 6), 0), (shot('shotgun', i + 1, 1.2, 38, 3, -3, 5), 0, .02), (cut_on('fireloop', i, 1.4), -4), (cut(src('scream_m', i), .8), -16)), 1.8))
D('alt_carbine', 3, -6)(lambda i: mix((shot('rifle', i, .6, 60, 3, 4), -3), (cut(pit(src('choir', i), 12), 1.0), 0), (sine(1800, 500, .5, 6), -9), (pit(cut_on('nailgun', i, .3), 5), -4)))
D('alt_harpoon', 2, -6)(lambda i: mix((X['fire_harpoon'][3](i), 0), (cut(src('chain', i), 1.0), -2), (cut_on('scrape', 0, .8), -8)))
D('alt_revolver', 3, -2)(lambda i: sat(mix((X['fire_revolver'][3](i), 0), (pit(cut_on('gong', i, 2.0), 2), -5), (pit(cut_on('thunder', i, 2.4), 0), -4)), 1.8))
D('alt_censer', 3, -5)(lambda i: mix((X['fire_censer'][3](i), 0), (cut_on('flameon', i, 1.2), 0), (cut(src('gurgle', i), .8), -6)))
D('alt_vigil', 2, -5)(lambda i: sat(mix((cut_on('explosion', i, 1.6), 0), (cut_on('flameon', i, 1.4), 2), (rev(swell(cut(src('fireloop', i), .4)))[:n(.3)], -4)), 1.6))
D('alt_choir', 2, -3)(lambda i: sat(verb(mix((X['fire_choir'][3](i), 0), (cut(pit(src('choir', i + 1), -5), 3.0), 0), (cut(pit(src('scream_f', i), -9), 2.2), -8), (thump(110, 28, 1.0, 6), 3)), 2.8, -7), 1.8))
for nm, sec, dk, wet, ex in (('room', .7, 3000, 0, 0), ('hall', 2.6, 2600, 0, 0), ('cave', 3.6, 1700, 0, 0), ('open', 2.2, 1100, -3, 1), ('cathedral', 5.0, 2300, 0, 0), ('small', .4, 4200, 0, 0)):
    D('tail_' + nm, 3, -13)(lambda i, sec=sec, dk=dk, wet=wet, ex=ex: mix((conv(mix((cut_on('rifle', i, .25), 0), (thump(140, 50, .2), 2)), ir(sec, dk, .02, 30 + i)), wet), *([(lp(cut_on('thunder', i, 3), 700), -8)] if ex else [])))
D('pump', 3, -11)(lambda i: mix((mech(i, .12), 0), (mech(i + 1, .14), -1, .13), (click(2400), -6, .13)))
D('dry', 2, -16)(lambda i: mix((click(2800 + i * 300), 0), (click(1700), -5, .02)))
D('shell_in', 5, -14)(lambda i: mix((mech(i, .12), -2), (click(1900 + i * 160), 0, .03), (hit('shell', i, .12), -12, .01)))
RL = dict(pistol=1, carbine=2, harpoon=3, revolver=4, censer=5, vigil=0, choir=2, shotgun=3)
for w, j in RL.items():
    D(f'reload_{w}_a', 1, -13)(lambda i, j=j, w=w: mix((mech(j, .22), 0), (click(2100), -5, .05), *([(cut(src('steam', j), .5), -10, .05)] if w in ('vigil', 'choir', 'harpoon') else [])))
    D(f'reload_{w}_b', 1, -12)(lambda i, j=j, w=w: mix((mech(j + 1, .2), 0), (thump(200, 90, .08, 30), -4), (click(1500), -4, .04), *([(cut(src('chain', j), .5), -8)] if w in ('censer', 'harpoon') else [])))
    D(f'reload_{w}_c', 1, -11)(lambda i, j=j, w=w: mix((mech(j + 2, .14), 0), (mech(j + 3, .2), 0, .12), (click(2600), -3, .13)))
D('draw', 3, -17)(lambda i: mix((bp(cut(src('whoosh', i), .35), 300, 5000), 0), (mech(i, .15), -4, .12)))
D('holster', 2, -19)(lambda i: bp(cut(src('whoosh', i + 2), .3), 200, 2500))
D('shell_drop', 5, -18)(lambda i: hit('shell', i, .45))
D('casing', 5, -20)(lambda i: hp(hit('shell', i, .35), 1500))
D('ricochet', 4, -14)(lambda i: mix((dec(bp(cut(src('whoosh', i), .5), 1500, 9000), .1), -4), (np.concatenate([sine(3400 - i * 350, 900 + i * 60, .55, 5)]), 0), (click(4200), 0)))
D('flame_loop', 1, -13)(lambda i: loopx(tile(mix((src('flameloop', 0), 0), (lp(tile(src('fireloop', 1), 6), 1800), -3)), 7), 1))
D('flame_end', 1, -14)(lambda i: mix((cut(hp(src('steam', 0), 500), .7), 0), (cut_on('flameon', 0, .5), -4)))
D('bomb_pin', 1, -15)(lambda i: mix((mech(2, .15), 0), (cut(src('chain', 1), .35), -6)))
D('bomb_bounce', 3, -14)(lambda i: mix((hit('stone', i, .2), 0), (dec(sine(900 + i * 80, 860, .4, 2), .07), -6)))
D('throw', 3, -15)(lambda i: cut_on('whoosh', i, .45))
D('explosion', 4, -2)(lambda i: sat(mix((pit(cut_on('explosion', i, 3.2), -2), 2), (thump(95, 26, 1.1, 7), 4), (lp(cut_on('thunder', i, 3), 900), -4), (grains([hit('stone', k, .15) for k in range(4)], 1.6, 16), -14, .25)), 2.4))
D('fire_burst', 3, -9)(lambda i: mix((cut_on('flameon', i, 1.4), 0), (thump(90, 40, .5), 0)))
D('fire_loop', 1, -18)(lambda i: loopx(tile(src('fireloop', 0), 9), 1.2)); D('torch_loop', 1, -22)(lambda i: loopx(tile(hp(src('fireloop', 1), 120), 8), 1.2))
# ------------------------------------------------------------------ blades, meat, stone
D('knife_swing', 3, -14)(lambda i: hp(cut_on('whoosh', i, .35), 400)); D('swing', 5, -13)(lambda i: pit(cut_on('whoosh', i, .5), -3 - i % 2))
D('knife_flesh', 4, -10)(lambda i: mix((hit('knife', i + 3, .35), 0), (hit('squish', i, .35), 0), (thump(140, 60, .12), -2)))
D('knife_stone', 3, -13)(lambda i: mix((hit('stone', i, .25), 0), (hp(hit('knife', i, .3), 1500), 0), (dec(sine(2900 + i * 200, 2850, .4, 1), .06), -10)))
D('hit_flesh', 6, -11)(lambda i: mix((hit('squish', i, .3), 0), (thump(160, 70, .10), 0), (burst(.05, 900, 4500, .008), -6)))
D('hit_heavy', 4, -8)(lambda i: sat(mix((hit('squish', i, .5), 0), (thump(120, 44, .28), 4), (hit('bone', i, .35), -2)), 1.6))
D('hit_ash', 4, -13)(lambda i: mix((bp(hit('stone', i, .3), 400, 5000), 0), (dec(bp(noise(.5), 800, 7000), .12), -9), (thump(130, 70, .1), -4)))
D('hit_metal', 5, -11)(lambda i: mix((cut_on('anvil', i, .7), 0), (click(3600), 0), (thump(180, 90, .08), -4)))
D('ward', 3, -11)(lambda i: verb(mix((dec(pit(cut_on('gong', i, 1.0), 12), .25), 0), (dec(sine(1240 + 110 * i, 1230, .8, 1), .2), -8)), 1.0, -9))
D('hit_player', 4, -9)(lambda i: mix((hit('squish', i, .35), 0), (thump(150, 50, .22), 4), (hit('bone', i, .2), -6)))
D('hit_bullet', 4, -10)(lambda i: mix((thump(190, 60, .16), 3), (hit('squish', i + 3, .25), 0), (hp(cut_on('whoosh', i, .15), 1800), -6)))
D('gore_burst', 4, -8)(lambda i: sat(mix((pit(hit('squish', i, .8), -3), 2), (hit('squish', i + 2, .6), 0, .04), (hit('bone', i, .5), -1), (thump(110, 45, .25), 2), (cut_on('splash', i, .7), -8, .05)), 1.6))
D('gore_sever', 4, -9)(lambda i: mix((hit('bone', i, .5), 2), (hit('squish', i + 1, .5), 0), (hit('knife', i, .3), -4)))
D('gore_drip', 4, -16)(lambda i: grains(pieces(src('drip', i), 6, sec=.2) + pieces(src('squish', i), 3, sec=.2), 1.2, 5)); D('splat', 5, -15)(lambda i: pit(hit('squish', i, .35), r(-2, 2)))
D('gorger_pop', 3, -5)(lambda i: sat(mix((pit(hit('squish', i, 1.0), -5), 3), (cut_on('splash', i, 1.4), 0), (cut_on('explosion', i, .7), -3), (cut(src('gurgle', i), 1.2), -4, .1)), 2))
D('spear_flesh', 3, -8)(lambda i: mix((hit('knife', i + 3, .35), 0), (hit('squish', i, .5), 1), (thump(130, 50, .2), 2))); D('spear_wall', 3, -9)(lambda i: mix((cut_on('anvil', i, .6), -4), (hit('stone', i, .4), 0), (dec(sine(190, 180, .7, 1), .16), -4)))
D('impact_stone', 6, -15)(lambda i: mix((hit('stone', i, .25), 0), (grains(pieces(src('stone', i), 6, sec=.08), .35, 14), -10, .05)))
D('land', 3, -13)(lambda i: mix((hit('step_stone', i, .3), 0), (thump(110, 55, .15), 2), (bp(cut(src('whoosh', 1), .2), 200, 1500), -10))); D('land_wet', 3, -12)(lambda i: mix((hit('step_wet', i, .4), 0), (cut_on('splash', i, .6), -6), (thump(100, 50, .15), 0)))
D('slam', 4, -4)(lambda i: sat(mix((cut_on('explosion', i, .9), -3), (hit('stone', i, .9), 0), (thump(85, 28, .7, 9), 5), (grains(pieces(src('stone', i), 8, sec=.12), 1.4, 14), -10, .1)), 2))
D('wall_break', 2, -5)(lambda i: sat(mix((hit('stone', i, 1.0), 2), (hit('stone', i + 1, 1.0), 0, .08), (thump(90, 36, .5), 3), (grains(pieces(src('stone', i + 2), 8, sec=.2), 2.2, 16), -4, .1), (cut_on('glass', 0, .7), -14)), 1.6))
D('stone_grind', 2, -11)(lambda i: verb(lp(mix((tile(pit(src('scrape', 0), -8), 3.4), 0), (tile(pit(src('rumble', i), -2), 3.4), 0), (grains(pieces(src('stone', i), 6, sec=.12), 3.2, 7), -10)), 3500), 1.6, -10))
D('chain_whip', 3, -10)(lambda i: mix((cut(src('chain', i), .8), 0), (cut_on('whoosh', i, .4), 0), (hp(hit('knife', i, .2), 1500), -4, .18)))
D('whizz', 4, -14)(lambda i: mix((bp(cut(src('whoosh', i), .28), 1200, 9000), 0), (sine(2600, 1100, .22, 9), -14)))
# ------------------------------------------------------------------ feet and water
for g, c, k in (('stone', 'step_stone', 8), ('wood', 'step_wood', 6), ('metal', 'step_metal', 6), ('wet', 'step_wet', 7)):
    D('step_' + g, k, -14)(lambda i, c=c: mix((hit(c, i, .3, 12), 0), (thump(95, 60, .07), -7)))
D('step_water', 6, -13)(lambda i: mix((cut_on('splash', i, .55), 0), (hit('step_wet', i, .35), -3))); D('step_dirt', 5, -15)(lambda i: lp(mix((hit('step_stone', i, .3), 0), (dec(bp(noise(.2), 300, 3000), .05), -14)), 2600))
D('step_flesh', 5, -14)(lambda i: mix((pit(hit('squish', i, .3), -3), 0), (hit('step_wet', i, .25), -5))); D('step_heavy', 5, -9)(lambda i: mix((thump(80, 32, .35, 14), 5), (hit('stone', i, .4), -4), (hit('chain', i, .3), -14)))
D('jump', 2, -17)(lambda i: mix((bp(cut(src('whoosh', i), .25), 200, 2500), 0), (hit('step_stone', i, .2), -4))); D('slide', 2, -15)(lambda i: lp(cut(src('scrape', 0, i * .4), .8), 2400))
D('submerge', 2, -8)(lambda i: mix((cut_on('splash', i, 1.4), 0), (cut(src('underwater', i), 2.0), 0, .1), (thump(90, 40, .4), 0))); D('surface', 2, -9)(lambda i: mix((cut_on('splash', i + 1, 1.4), 0), (cut_on('gasp', i, 1.4), -2, .15)))
D('swim', 4, -14)(lambda i: lp(cut(src('underwater', i), .9), 1400))
D('drink', 1, -14)(lambda i: mix((hit('gurgle', 1, .5), 0), (hit('gurgle', 2, .4), 0, .45), (cut_on('gasp', 1, .8), -4, .95), (cut_on('glass', 1, .3), -16)))
# ------------------------------------------------------------------ Callum, the Hush, powers, lamp
D('callum_hurt', 6, -12)(lambda i: cut_on('agony', i, .7) if i < 3 else pit(cut_on('gasp', i, .6), -2)); D('callum_die', 2, -9)(lambda i: mix((pit(cut_on('agony', i, 2.2), -2), 0), (cut(src('gurgle', i), 2), -6, .6)))
D('heartbeat', 1, -9)(lambda i: lp(mix((thump(72, 40, .22, 18), 0), (thump(62, 36, .22, 18), -3, .21)), 220))
D('hush_in', 1, -8)(lambda i: mix((rev(swell(rev(cut(lp(src('gong', 1), 1800), 1.0))))[:n(.7)], -2), (sine(420, 38, 1.8, 2.2), 0), (cut(lp(src('breath', 0), 3000), 1.4), -6), (lp(cut(src('underwater', 1), 2.2), 700), -4))); D('hush_out', 1, -10)(lambda i: mix((swell(cut(bp(noise(.7), 200, 3500), .7), 3), -8), (np.concatenate([rev(sine(300, 40, .7, 4))]), -2), (thump(90, 45, .3), 0, .66)))
D('tether', 2, -8)(lambda i: mix((cut(src('chain', i), 1.1), 0), (pit(cut_on('whoosh', i, .7), -5), 0), (pit(cut(src('growl', 2), .8), -4), -10), (thump(130, 40, .3), 0)))
D('caul_in', 1, -9)(lambda i: verb(mix((pit(cut(src('choir', 0), 2.2), 0), -2), (sine(80, 240, 1.0, 1.5), -4), (dec(pit(cut_on('gong', 3, 2.0), 5), .7), -3)), 1.8, -8)); D('caul_out', 1, -11)(lambda i: mix((cut_on('glass', 1, 1.0), -4), (dec(pit(cut_on('gong', 2, 1.2), 9), .3), 0)))
D('keening', 1, -3)(lambda i: sat(verb(mix((pit(cut(src('scream_f', 0), 2.4), -4), 0), (pit(cut(src('scream_m', 1), 2.2), -9), 0), (pit(cut(src('scream_f', 2), 2.2), 3), -7), (thump(100, 30, .9, 8), 3)), 2.4, -7), 2.2))
D('lantern_toggle', 2, -17)(lambda i: mix((mech(2 + i, .12), 0), (cut_on('flameon', i, .5), -8, .05))); D('lantern_out', 1, -13)(lambda i: mix((cut(hp(src('steam', 1), 900), .7), -4), (cut(lp(src('breath', 1), 2500), .8), 0)))
D('draught', 2, -15)(lambda i: fade(bp(cut(src('wind', i), 3.0), 150, 2600), .5, 1.2)); D('veil_burn', 1, -8)(lambda i: verb(mix((cut_on('fireloop', 2, 2.6), 0), (pit(cut(src('whisper', 2), 2.4), -3), -3), (swell(cut(src('choir', 1), 2.2)), -8)), 2, -9)); D('breath_close', 4, -12)(lambda i: lp(cut_on('breath', i, 2.2), 6000))
# ------------------------------------------------------------------ doors, bells, house
D('door_heavy', 2, -9)(lambda i: verb(mix((tile(pit(src('creak', i), -6), 2.4), 0), (pit(cut_on('door', i, 1.6), -5), 0), (lp(cut(src('rumble', 0), 2.0), 200), -4)), 1.8, -10)); D('door_creak', 3, -14)(lambda i: cut(pit(src('creak', i), -2), 2.4)); D('door_slam', 2, -5)(lambda i: verb(sat(mix((pit(cut_on('door', i, 1.0), -4), 0), (thump(90, 34, .5, 10), 4), (hit('stone', i, .4), -6)), 1.6), 2.4, -8))
D('door_locked', 2, -12)(lambda i: mix((mech(i, .12), 0), (mech(i + 1, .12), 0, .14), (pit(cut_on('door', i, .3), -2), -4, .02), (thump(120, 70, .1), 0))); D('gate_open', 2, -11)(lambda i: verb(mix((pit(cut(src('creak', i + 2), 2.4), -3), 0), (cut(src('chain', i), 2.0), -3), (cut_on('anvil', 1, .8), -12, 1.7)), 1.8, -10))
D('knock', 1, -7)(lambda i: verb(mix((pit(hit('knock', 1, .3), -5), 0), (thump(120, 55, .18, 20), 2)), 2.2, -12, 2200)); D('seal_on', 1, -9)(lambda i: verb(mix((cut_on('flameon', 1, 1.2), 0), (pit(cut_on('gong', 0, 1.8), -5), -2), (cut(src('chain', 2), 1.0), -4)), 1.8, -9)); D('seal_off', 1, -11)(lambda i: verb(mix((cut(hp(src('steam', 2), 500), 1.2), -4), (rev(cut_on('gong', 1, 1.0)), -5), (cut(src('chain', 0), .9), 0, .5)), 1.6, -10))
D('bell_toll', 2, -5)(lambda i: sat(mix((pit(cut_on('churchbell', i, 6.0, ), -9), 0), (thump(62, 40, 2.0, 2), -2)), 1.5)); D('bell_ping', 3, -14)(lambda i: dec(pit(cut_on('churchbell', i, 2.0), 12), .6)); D('shrine', 1, -12)(lambda i: verb(mix((cut_on('flameon', 3, .9), -4), (fade(cut(src('choir', 2), 3.0), .5, 1.6), 0), (dec(sine(1318, 1317, 2.4, 1), .8), -14), (dec(sine(880, 879, 2.4, 1), .9), -13)), 2.6, -7))
D('tape_click', 1, -13)(lambda i: mix((mech(1, .1), 0), (cut(src('static', 1), .5), -14, .06))); D('spawn_mist', 2, -11)(lambda i: verb(mix((rev(cut(src('breath', i), 1.2)), 0), (pit(cut(src('whisper', i), 1.4), -7), -2), (lp(cut(src('rumble', 1), 1.4), 160), 2)), 1.6, -9))
D('rope_drag', 1, -13)(lambda i: loopx(lp(mix((tile(pit(src('scrape', 0), -9), 8), 0), (tile(src('harpoonrope', 1), 8), -6), (tile(pit(src('chain', 2), -6), 8), -12)), 2200), 1.2)); D('fathom_breath', 1, -12)(lambda i: loopx(mix((tile(pit(src('breath', 0), -9), 9), 0), (tile(pit(src('gurgle', 0), -7), 9), -8)), 1.2)); D('fathom_reach', 1, -6)(lambda i: verb(sat(mix((pit(cut(src('roar', 0), 2.6), -9), 0), (cut(src('harpoonrope', 2), 1.5), 0), (thump(80, 26, 1.0, 5), 4)), 1.8), 2.6, -8))
# ------------------------------------------------------------------ enemies: spells and specials
D('sh_fire', 5, -8)(lambda i: sat(mix((shot('rifle', i + 1, .5, 70, 2.4, -2), 0), (cut_on('nailgun', i, .3), -6)), 1.5)); D('sh_reload', 2, -13)(lambda i: mix((mech(i, .2), 0), (mech(i + 2, .2), 0, .5), (click(2200), 0, .52), (mech(i + 3, .15), 0, 1.1)))
D('shade_whisper', 4, -13)(lambda i: verb(pit(cut_on('whisper', i, 2.4), -4), 1.4, -7)); D('shade_vanish', 2, -11)(lambda i: verb(mix((rev(cut(src('whisper', i + 4), 1.0)), 0), (cut_on('whoosh', i, .5), 0, .5), (swell(cut(bp(noise(.9), 300, 5000), .9), 3), -14)), 1.5, -8))
D('thurible_idle', 1, -18)(lambda i: loopx(mix((tile(src('chain', 1), 7), -6), (tile(lp(src('fireloop', 2), 2000), 7), 0), (tile(pit(src('choir', 3), -3), 7), -8)), 1.2)); D('lamprey_swim', 2, -12)(lambda i: lp(mix((cut(src('underwater', i + 2), 1.8), 0), (pit(cut_on('splash', i, 1.2), -7), 0)), 900))
D('seraph_burn', 1, -14)(lambda i: loopx(mix((tile(src('fireloop', 1), 8), 0), (tile(pit(src('choir', 0), 7), 8), -9), (tile(pit(src('fly', 0), -5), 8), -14)), 1.2)); D('seraph_shoot', 3, -9)(lambda i: mix((cut_on('flameon', i, .8), 0), (pit(cut(src('scream_f', i), .5), 5), -10), (sine(1500, 300, .4, 8), -9)))
D('note_hit', 3, -10)(lambda i: verb(mix((dec(pit(cut_on('gong', i, 1.4), 10), .3), 0), (cut_on('glass', i, .6), -8)), 1.2, -9)); D('cantor_note', 4, -11)(lambda i: verb(cut(pit(src('choir', i), [0, 3, 5, 7][i]), 1.2), 2.2, -6)); D('cantor_ring', 2, -8)(lambda i: verb(mix((cut(pit(src('choir', i), -7), 2.6), 0), (swell(cut(pit(src('scream_f', 1), -7), 1.6)), -7), (pit(cut_on('gong', i, 2.4), -4), 0)), 2.6, -7))
def org(p, sec, a=.01): x, sr = sf.read(f'/opt/dl/vsco/Keys/Organ/Loud/{p}.wav', always_2d=True); x = nrm(sg.resample_poly(x.mean(1), R, sr).astype('float32')) if sr != R else nrm(x.mean(1).astype('float32')); return fade(onset(x)[:n(sec)], a, sec * .3)
D('organ_note', 5, -8)(lambda i: verb(sat(mix((org(f'Rode_Pedal_{[1, 4, 7, 13, 10][i]:02d}', 1.6), 0), (org(f'Rode_Man3Open_{[13, 16, 19, 25, 22][i]:02d}', 1.4), 0)), 2.0), 3, -8)); D('organ_chord', 2, -4)(lambda i: verb(sat(mix((org('Rode_Pedal_01', 3), 2), *[(org(f'Rode_Man3Open_{k:02d}', 3), 0) for k in ([13, 19, 25, 28, 37] if i else [10, 13, 16, 22, 34])], (thump(60, 28, 1.2, 4), 2)), 2.4), 3.6, -7))
D('pipe_erupt', 2, -6)(lambda i: verb(sat(mix((X['slam'][3](i), 0), (org('Rode_Pedal_04', 2), 0), (cut(src('steam', i), 1.5), -4)), 1.8), 2, -9)); D('pipe_hum', 1, -16)(lambda i: loopx(tile(org('Rode_Pedal_10', 4), 9, 1.0), 1.2)); D('pipe_break', 2, -7)(lambda i: verb(mix((cut_on('anvil', i, 1.2), 0), (pit(cut_on('anvil', i + 1, 1.2), -7), 0, .06), (cut(src('steam', i), 1.4), -2), (pit(org('Rode_Man3Open_40', 1.2), -5) * np.linspace(1, 0, len(pit(org('Rode_Man3Open_40', 1.2), -5))), -4)), 1.6, -9))
D('raft_scream', 2, -4)(lambda i: verb(sat(mix((pit(cut(src('scream_m', i), 3.0), -8), 0), (pit(cut(src('scream_f', i), 3.0), -5), -3), (pit(cut(src('zombie', i), 3.0), -9), 0), (cut(src('agony', i), 2.0), -8, .3)), 2), 2.8, -8)); D('raft_rise', 1, -5)(lambda i: mix((cut_on('splash', 0, 2.4), 2), (pit(cut_on('splash', 1, 2.4), -6), 2, .2), (X['raft_scream'][3](0), -4, .3), (lp(cut(src('rumble', 0), 3), 160), 2))); D('raft_throw', 2, -9)(lambda i: mix((pit(cut_on('whoosh', i, .8), -6), 0), (hit('squish', i, .6), 0), (pit(cut(src('zombie', i + 2), .9), -6), -3)))
D('devil_roar', 1, -2)(lambda i: verb(sat(mix((pit(cut(src('roar', 1), 4.0), -10), 0), (pit(cut(src('roar', 3), 4.0), -14), 2), (pit(cut(src('scream_m', 3), 3.4), -12), -3), (rev(pit(cut(src('kidlaugh', 1), 2.4), -4)), -16), (thump(58, 22, 3, 1.5), 3)), 2.6), 4.5, -7)); D('boss_die', 1, -3)(lambda i: verb(mix((X['devil_roar'][3](0), -2), (pit(cut_on('churchbell', 1, 5), -12), 0), (X['explosion'][3](0), -2, .4)), 4, -8))
# ------------------------------------------------------------------ throats
def vox(c, i, sec, semi, low=0, grit=1.6, wet=-14, gur=None, rs=1.4):
    x = pit(cut_on(c, i, sec * 2 ** (semi / 12)), semi + r(-.6, .6)); L = [(x, 0)]
    if low: L.append((pit(cut_on(c, i, sec * 2 ** ((semi + low) / 12)), semi + low), -2))
    if gur is not None: L.append((cut(src('gurgle', i), sec), gur))
    return verb(sat(mix(*L), grit), rs, wet)
V = dict(
    drowned=dict(alert=('zombie', 1.6, -2, -5), idle=('zombie', 2.0, -4, 0), chase=('zombie', 1.4, -1, -7), attack=('growl', .9, -2, -5), hurt=('zombie', .6, 0, -5), die=('zombie', 2.0, -4, -5), _=dict(gur=-5)),
    suppliant=dict(alert=('scream_f', 1.0, 2, -12), idle=('skitter', 1.4, 0, 0), chase=('skitter', .9, 2, 0), attack=('scream_f', .8, 4, -9), hurt=('agony', .5, 4, 0), die=('scream_f', 1.3, 0, -8), _=dict()),
    gorger=dict(alert=('growl', 1.8, -6, -5), idle=('gurgle', 2.0, -3, 0), chase=('growl', 1.4, -5, 0), attack=('roar', 1.2, -4, 0), hurt=('growl', .7, -3, 0), die=('roar', 1.6, -7, 0), _=dict(gur=-1)),
    shriven=dict(alert=('gasp', .8, -4, 0), idle=('breath', 1.6, -3, 0), chase=('breath', 1.0, -2, 0), attack=('growl', .7, 0, 0), hurt=('agony', .5, -3, 0), die=('agony', 1.5, -4, 0), _=dict(wet=-18)),
    shade=dict(alert=('whisper', 1.6, -5, -7), idle=('cry', 2.2, -3, 0), chase=('whisper', 1.6, -3, -9), attack=('scream_f', 1.0, -2, -8), hurt=('cry', .7, 2, 0), die=('scream_f', 2.2, -5, -7), _=dict(wet=-7, rs=2.4, grit=1.1)),
    flagellant=dict(alert=('scream_m', 1.3, -3, 0), idle=('laugh_m', 1.8, -5, 0), chase=('scream_m', 1.2, -1, 0), attack=('scream_m', .8, -2, -7), hurt=('laugh_m', .7, -3, 0), die=('scream_m', 2.0, -6, 0), _=dict(grit=2.2)),
    congregation=dict(alert=('roar', 2.4, -7, -5), idle=('agony', 2.4, -8, -4), chase=('roar', 1.6, -6, 0), attack=('roar', 1.3, -5, -7), hurt=('growl', .9, -8, 0), die=('roar', 2.8, -10, 5), charge=('scream_m', 2.0, -9, 5), _=dict(grit=2.4, wet=-10)),
    doorbearer=dict(alert=('growl', 1.8, -9, 0), idle=('growl', 2.0, -11, 0), chase=('growl', 1.4, -9, 0), attack=('roar', 1.1, -6, 0), hurt=('growl', .6, -7, 0), die=('roar', 2.2, -9, 0), charge=('roar', 1.6, -7, 0), _=dict(grit=2.0)),
    thurible=dict(alert=('chain', 1.2, -2, 0), idle=('choir', 2.0, -8, 0), chase=('chain', 1.0, 0, 0), attack=('choir', 1.0, 0, 0), hurt=('anvil', .5, 3, 0), die=('anvil', 1.2, -4, 0), _=dict(wet=-8)),
    lamprey=dict(alert=('roar', 1.8, -3, -9), idle=('underwater', 2.2, -4, 0), chase=('growl', 1.4, -4, 0), attack=('roar', 1.1, 0, -9), hurt=('growl', .7, 0, 0), die=('roar', 2.2, -6, 0), _=dict(gur=-1)),
    seraph=dict(alert=('scream_f', 1.6, -5, 7), idle=('choir', 2.2, 5, 0), chase=('scream_f', 1.2, -3, 0), attack=('scream_f', .9, 1, 0), hurt=('scream_f', .5, -2, 0), die=('scream_f', 2.4, -8, 5), _=dict(wet=-8, rs=2.4, grit=2.4)),
    fathom=dict(alert=('roar', 2.6, -12, 0), idle=('breath', 2.4, -10, 0), chase=('roar', 2.0, -11, 0), attack=('roar', 1.8, -9, 0), hurt=('growl', 1.0, -12, 0), die=('roar', 3, -14, 0), _=dict(gur=-4, wet=-8, rs=2.6)),
    abbot=dict(alert=('roar', 2.4, -9, 0), idle=('choir', 2.6, -12, 0), chase=('growl', 1.8, -10, 0), attack=('roar', 1.4, -7, 0), hurt=('growl', .9, -8, 0), die=('roar', 3.2, -12, 5), charge=('roar', 2.0, -6, -5), _=dict(grit=2.2, wet=-8, rs=2.8)),
    raft=dict(alert=('scream_m', 2.4, -7, 4), idle=('agony', 2.4, -7, 3), chase=('zombie', 1.8, -6, 0), attack=('scream_m', 1.4, -6, 0), hurt=('scream_f', .9, -6, 0), die=('scream_m', 3.4, -10, 7), _=dict(gur=-2, wet=-8, rs=2.6)),
    cantor=dict(alert=('choir', 2.6, 5, -12), idle=('choir', 2.4, 0, 0), chase=('scream_f', 1.4, -5, 0), attack=('scream_f', 1.1, -2, 5), hurt=('scream_f', .7, -4, 0), die=('scream_f', 3.0, -9, 7), _=dict(wet=-6, rs=3.0)),
    organist=dict(alert=('laugh_m', 2.2, -8, 0), idle=('laugh_m', 2.0, -9, 0), chase=('growl', 1.4, -6, 0), attack=('growl', 1.0, -4, 0), hurt=('growl', .8, -5, 0), die=('scream_m', 3.0, -9, 0), _=dict(wet=-7, rs=3.0)),
    answerer=dict(alert=('laugh_m', 2.2, -10, 0), idle=('whisper', 2.4, -9, 0), chase=('whisper', 1.6, -7, 0), attack=('roar', 1.2, -8, 0), hurt=('kidlaugh', .9, -6, 0), die=('roar', 3.4, -13, 7), charge=('laugh_m', 1.8, -7, 0), _=dict(wet=-6, rs=3.2)))
for f, d in V.items():
    for k in ('alert', 'idle', 'chase', 'attack', 'hurt', 'die', 'charge'):
        if k in d:
            c, s, p, lo = d[k]; D(f'{f}_{k}', {'die': 2, 'charge': 1}.get(k, 3), {'idle': -16, 'hurt': -12}.get(k, -10))(lambda i, c=c, s=s, p=p, lo=lo, o=d['_']: vox(c, i, s, p, lo, **o))
# ------------------------------------------------------------------ interface, stings, music box
def mb(f, sec=2.2): t = T(sec); return sum(np.sin(2 * np.pi * f * a * t) * np.exp(-t * d) * g for a, g, d in ((1, 1, 2.4), (2.76, .35, 6), (5.4, .16, 11), (8.9, .06, 18))).astype('float32')
A4 = 440; note = lambda m: A4 * 2 ** ((m - 69) / 12); LUL = [(76, 0), (72, 1), (69, 2), (71, 3), (72, 3.5), (74, 4), (71, 5), (67, 6), (76, 8), (72, 9), (69, 10), (71, 11), (69, 12), (64, 13)]
D('musicbox_ding', 1, -14)(lambda i: verb(mix((mb(note(88)), 0), (mb(note(84)), -2, .14), (mb(note(91)), -1, .30)), 2.2, -8)); D('musicbox_far', 1, -20)(lambda i: loopx(verb(mix(*[(pit(mb(note(m)), r(-.12, .12)), 0, .3 + b * .62) for m, b in LUL], (np.zeros(n(12), 'float32'), 0)), 2.6, -4, 3000), .5))
D('weapon_get', 1, -9)(lambda i: verb(mix((cut_on('anvil', 1, 1.2), -4), (pit(cut_on('churchbell', 2, 3.0), -7), -3, .05), (fade(cut(pit(src('choir', 0), -5), 3.0), .3, 1.6), -2, .05), (mech(3, .2), -2)), 2.6, -8)); D('study', 1, -14)(lambda i: verb(mix((mb(note(81)), -4), (cut(src('page', 0), .8), 0), (mb(note(88)), -6, .2)), 1.8, -9))
D('ui_hover', 1, -26)(lambda i: lp(click(1300, .04), 3000)); D('ui_click', 1, -18)(lambda i: mix((mech(4, .1), 0), (thump(160, 90, .07), -2))); D('ui_open', 1, -16)(lambda i: mix((cut(src('page', 1), .6), 0), (lp(cut(src('whoosh', 2), .5), 1400), -4))); D('ui_deny', 1, -16)(lambda i: mix((dec(sine(155, 148, .4, 1), .1), 0), (pit(hit('knock', 0, .2), -7), 0)))
D('craft', 1, -11)(lambda i: mix((hit('anvil', 0, .4), -6), (mech(1, .2), 0, .22), (hit('anvil', 1, .5), -7, .42), (cut(hp(src('steam', 1), 700), .8), -10, .6))); D('forge', 1, -7)(lambda i: verb(mix((cut_on('anvil', 0, 1.4), 0), (cut_on('flameon', 0, 1.4), 0, .1), (pit(cut(src('scream_m', 2), 1.6), -7), -8, .2), (cut_on('anvil', 2, 1.4), 0, .8), (cut(src('steam', 0), 1.8), -5, 1.0)), 2.2, -9)); D('research', 1, -13)(lambda i: verb(mix((cut_on('flameon', 2, .8), -4), (mb(note(69), 3), -3), (mb(note(76), 3), -4, .12), (cut(src('whisper', 1), 1.8), -14)), 2.2, -8))
D('objective', 1, -15)(lambda i: verb(mix((dec(pit(cut_on('churchbell', 3, 2.0), 5), .7), 0), (cut(src('page', 2), .5), -6)), 1.6, -10)); D('paper', 3, -16)(lambda i: cut_on('page', i, .9)); D('pick_ammo', 3, -14)(lambda i: mix((hit('shell', i, .3), 0), (mech(i, .15), 0))); D('pick_item', 3, -16)(lambda i: mix((bp(cut(src('whoosh', i), .2), 300, 3000), -4), (hit('stone', i, .15), 0), (dec(sine(1040 + 90 * i, 1038, .5, 1), .12), -12)))
D('title_hit', 1, -4)(lambda i: verb(sat(mix((thump(70, 26, 2.4, 3), 4), (pit(cut_on('churchbell', 1, 6), -12), 0), (pit(cut_on('gong', 0, 5), -7), -2), (cut_on('door', 3, 1.0), -4)), 1.8), 4.5, -7)); D('death_sting', 1, -6)(lambda i: verb(mix((pit(cut_on('gong', 2, 5), -12), 0), (rev(pit(cut(src('choir', 1), 2.0), -7)), -4), (pit(cut_on('churchbell', 0, 5), -14), -2, 1.4)), 4, -7)); D('sting_clear', 1, -13)(lambda i: verb(mix((fade(cut(pit(src('choir', 2), -5), 4.0), .4, 2.4), 0), (pit(cut_on('churchbell', 2, 4), -5), -5)), 3.4, -8)); D('sting_boss', 1, -4)(lambda i: verb(sat(mix((org('Rode_Pedal_01', 3.5), 2), (org('Rode_Man3Open_13', 3), 0), (org('Rode_Man3Open_14' if 0 else 'Rode_Man3Open_16', 3), -2), (pit(cut(src('foghorn', 0), 3), -5), 0), (thump(56, 24, 2.4, 2), 4)), 2), 4, -8))
# ------------------------------------------------------------------ beds (stereo loops) and far-off things
def bed(parts, sec=28): L = [mix(*[(pit(tile(src(c, i + 0), sec * 1.6, 2.0), p)[:n(sec)], g) for c, i, p, g in parts]) for _ in (0,)]; a = L[0]; b = np.roll(a, n(sec * .43)); return loopx(st(a, b)[:, 0], 3), loopx(st(a, b)[:, 1], 3)
def beds(name, parts, lv=-22, dark=9000):
    def f(i): a, b = bed(parts); return np.stack([lp(a, dark), lp(b, dark)], 1)
    D(name, 1, lv, .35)(f)
beds('amb_deep', [('underwater', 0, -4, 0), ('rumble', 0, -5, -2), ('cave', 1, -7, -4)], -20, 1600); beds('amb_abbey', [('cave', 0, -2, 0), ('wind', 0, -5, -4), ('underwater', 2, -5, -7), ('drip', 2, -2, -14)], -22); beds('amb_hub', [('fireloop', 0, -2, -4), ('cave', 1, -3, -2), ('wind', 1, -7, -8)], -25, 5000)
beds('amb_crypt', [('cave', 2, -4, 0), ('wind', 2, -8, -5), ('rumble', 1, -4, -5)], -22, 4200); beds('amb_house', [('wind', 3, -6, -4), ('clock', 0, -1, -14), ('rumble', 0, -7, -6), ('creak', 1, -6, -24)], -25, 5200); beds('amb_cistern', [('cave', 3, -5, 0), ('drip', 0, -1, -9), ('underwater', 1, -6, -2)], -21)
beds('amb_ash', [('wind', 4, -5, 0), ('fireloop', 1, -7, -5), ('choir', 0, -12, -15), ('rumble', 1, -5, -4)], -21); beds('amb_works', [('machine', 0, -5, 0), ('machine', 2, -8, -3), ('steam', 0, -7, -14), ('rumble', 0, -3, -4)], -20); beds('amb_void', [('choir', 1, -17, -6), ('underwater', 3, -9, 0), ('rumble', 1, -9, -2)], -21, 2400); beds('amb_hell', [('lava', 0, -5, 0), ('fireloop', 2, -8, -2), ('agony', 1, -14, -18), ('rumble', 0, -4, 0)], -19)
D('amb_drips', 1, -26)(lambda i: loopx(verb(grains([hp(g, 400) for k in range(4) for g in pieces(src('drip', k), 6, sec=.35)], 24, 1.1), 2.8, -3), 2))
def far(nm, k, f, lv=-15): D('far_' + nm, k, lv)(f)
far('bell', 2, lambda i: lp(verb(pit(cut_on('churchbell', i, 6), -10 - i * 2), 5, 0, 1800), 1500)); far('scream', 3, lambda i: lp(verb(pit(cut(src(('scream_m', 'scream_f', 'agony')[i], i), 2.6), -5), 4, 3, 1800, dry=-14), 1700)); far('door', 2, lambda i: lp(verb(pit(cut_on('door', i, 1.4), -7), 4, 2, 1500, dry=-8), 1200)); far('chain', 2, lambda i: verb(cut(src('chain', i), 2.0), 3, 0, 2500, dry=-8)); far('moan', 3, lambda i: lp(verb(pit(cut(src('foghorn', i), 4.0), -8), 4, 0, 1200, dry=-6), 900)); far('choir', 2, lambda i: lp(verb(fade(cut(pit(src('choir', i), -7), 5), 1.2, 2.5), 5, 2, 1800, dry=-12), 1800))
far('stone', 3, lambda i: verb(lp(hit('stone', i, .6), 2000), 3, 2, 2000, dry=-8)); far('kid', 3, lambda i: lp(verb(cut(src('kidlaugh', i), 2.6), 4, 3, 2200, dry=-14), 2200)); far('crawl', 3, lambda i: verb(lp(cut(src('skitter', i), 2.0), 3000), 2, -2)); far('whale', 2, lambda i: lp(verb(pit(cut(src('didge', i), 5), -5), 5, 2, 900, dry=-6), 700)); far('gong', 2, lambda i: lp(verb(pit(cut_on('gong', i, 5), -9), 4, 0, 1400), 1200)); far('creak', 3, lambda i: verb(pit(cut(src('creak', i + 2), 2.6), -5), 2.4, -3, 2500)); far('steam', 2, lambda i: verb(cut(hp(src('steam', i), 300), 1.6), 2.6, -2, 2500, dry=-8)); far('clang', 3, lambda i: verb(pit(cut_on('anvil', i, 1.0), -4), 3.2, 2, 2200, dry=-10)); far('cry', 2, lambda i: lp(verb(cut(src('cry', i), 3.0), 3, 2, 2200, dry=-10), 2600))
D('phone', 1, -13)(lambda i: verb(cut(src('phone', 0), 4), .8, -12)); D('tick', 1, -20)(lambda i: loopx(tile(src('clock', 1), 8, .1), .2)); D('tv_static', 1, -20)(lambda i: loopx(tile(src('static', 0), 8), 1)); D('radio_static', 1, -19)(lambda i: loopx(tile(bp(src('static', 2), 400, 3800), 8), 1)); D('ring_rosie', 1, -18)(lambda i: verb(cut(src('ringrosie', 0), 14), 2.6, -4)); D('machine_loop', 1, -15)(lambda i: loopx(tile(pit(src('machine', 1), -3), 9), 1.4)); D('lava_loop', 1, -16)(lambda i: loopx(tile(src('lava', 0), 9), 1.4)); D('flood', 1, -7)(lambda i: mix((tile(src('splash', 1), 6), -4), (tile(pit(src('underwater', 0), 3), 6), 0), (lp(tile(src('rumble', 0), 6), 220), 3))); D('water_loop', 1, -20)(lambda i: loopx(tile(lp(src('underwater', 4), 2500), 9), 1.6)); D('valve', 2, -11)(lambda i: verb(mix((pit(cut(src('creak', 3 + i), 1.6), 2), 0), (cut_on('anvil', 0, .4), -10), (cut(src('steam', i), 1.4), -8, .5)), 1.6, -10)); D('quake', 2, -6)(lambda i: mix((lp(cut(src('rumble', i), 4), 260), 4), (lp(cut_on('thunder', i, 4), 500), 0), (grains(pieces(src('stone', i), 8, sec=.2), 3.6, 6), -10, .3))); D('rise_sting', 2, -9)(lambda i: verb(mix((swell(cut(pit(src('choir', i), -3), 3.0), 2.5), 0), (swell(cut(bp(noise(3), 200, 4000), 3), 4), -14), (swell(rev(pit(cut_on('gong', i, 3), -4)), 1.5), 0)), 2, -9)); D('scare', 3, -3)(lambda i: verb(sat(mix((pit(cut_on('scream_f', i, 1.4), -5), 0), (pit(cut_on('gong', i, 2), 3), 0), (org(f'Rode_Man3Open_{[31, 34, 28][i]}', 1.2), -2), (thump(80, 28, .9, 8), 4)), 2.2), 2.4, -9))
def build(a):
    import time; t0 = time.time(); nm, i = a; k, lv, q, f = X[nm]; dsp.seed(f'{nm}{i}')
    try:
        x = f(i)
        if x.ndim == 1: loopy = nm.endswith('_loop') or nm in LOOPS; x = loud(x if loopy else fade(x, .001, .04), lv, .4 if loopy else .05)
        else: g = db(lv) / np.sqrt((x ** 2).mean() + 1e-9) * 1.4; x = lim(x * g)
        ogg(f'{OUT}{nm}_{i}.ogg', x, q); return nm, len(x) / R, time.time() - t0
    except Exception as e: import traceback; return nm, 0, repr(e) + traceback.format_exc()[-300:]
LOOPS = {'thurible_idle', 'seraph_burn', 'pipe_hum', 'fathom_breath', 'rope_drag', 'musicbox_far', 'amb_drips', 'tick', 'tv_static', 'radio_static'}
if __name__ == '__main__':
    want = [k for k in X if len(sys.argv) < 2 or any(k.startswith(a) for a in sys.argv[1:])]; J = [(k, i) for k in want for i in range(X[k][0])]; bad = 0; slow = []
    with Pool(4) as p:
        for nm, s, e in p.imap_unordered(build, J, 4):
            slow.append((e, nm)) if s else 0
            if not s: bad += 1; print('BAD', nm, e)
    json.dump({k: v[0] for k, v in sorted(X.items())}, open(HERE + '/../../game/data/sfx.json', 'w'), indent=0); print(sorted(slow)[-6:]); print(len(X), 'sounds', len(J), 'files', bad, 'bad')
