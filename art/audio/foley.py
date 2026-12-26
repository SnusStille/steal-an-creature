"""Original metal, glass, steam and mechanical impacts. No external samples."""
from synthesis import rng, ring, breath, mix, delay, write
import numpy as np


def rattles(count, window, band, length):
    notes = []
    for _ in range(count):
        pitch = rng.uniform(*band)
        at = window * rng.random() ** 1.65
        ping = ring(pitch, length, 8, .001, pitch * .96)
        strike = breath(.031, .57, 9)
        notes.append(delay(at, (1 - .55 * at / window) * mix(ping, .6 * strike)))
    return mix(*notes)


# Torque on steel beams, two rivets popping, a long descending strain.
write("Buckling", mix(ring(184, 1.79, 2.8, .28, 62),
                      .39 * ring(496, 1.66, 4, .11, 142),
                      delay(.39, rattles(5, .22, (328, 782), .42)),
                      delay(1.09, rattles(3, .11, (168, 421), .25)),
                      .51 * breath(1.82, .038, 1.5)))
write("GlassFall", mix(.7 * breath(.59, .54, 7),
                       .22 * rattles(72, 1.3, (1460, 8230), .46),
                       .54 * ring(115, .45, 5, .001, 58)))
write("GroundHit", mix(1.33 * ring(85, .86, 5, .001, 24),
                       breath(1.97, .009, 4), .8 * breath(.41, .18, 8),
                       delay(.101, .19 * rattles(39, 1.15, (45, 142), .4)),
                       delay(.28, .58 * ring(57, 1.21, 5, .001, 39))))
# A cold hiss and a small droplet. The fire has a different, low whoosh.
write("Steam", mix(breath(.86, .68, 3), delay(.11, breath(.47, .28, 4)),
                   delay(.24, .38 * ring(730, .22, 6, .004, 1540))))
write("Ignite", mix(np.flip(breath(.22, .09, 3)), delay(.21, breath(.53, .028)),
                    delay(.215, .28 * rattles(16, .43, (528, 2300), .052))))
write("Plate", mix(ring(179, .39, 6, .001, 138), .56 * ring(385, .31, 8),
                   .38 * rattles(5, .075, (1004, 1790), .192),
                   delay(.064, .75 * ring(227, .184, 6))))
def step(pitch):
    return mix(ring(pitch, .15, 7, .001, 56), breath(.098, .075, 7),
               delay(.021, .44 * breath(.115, .29, 6)))
write("Tread", mix(step(144), delay(.173, .88 * step(164))))
