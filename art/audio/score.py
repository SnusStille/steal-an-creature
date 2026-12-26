"""Original 120 BPM ARK 07 cues and Foley. Python 3, numpy, FFmpeg. No samples."""
from pathlib import Path
import numpy as np
import subprocess as sp
from math import pi
rng=np.random.default_rng(86401)
out=Path(__file__).resolve().parents[2]/"assets/audio"
out.mkdir(exist_ok=True,parents=True)
hz=44100
def seconds(length):return np.arange(int(hz*length))/hz
def ring(f,d,decay=4,edge=.005,end=None):
    t=seconds(d)
    top=(end if end else f)
    ph=2*pi*(f*t+(top-f)*t*t/(2*d))
    return np.sin(ph)*(1-np.exp(-t/edge))*np.exp(-decay*t/d)*np.minimum(1,(d-t)*70)
def breath(d,band=.1,decay=6):
    from scipy.signal import butter,sosfilt
    t=seconds(d)
    v=sosfilt(butter(3,band,output='sos'),rng.normal(size=len(t)))
    return v/(np.std(v)*3)*np.clip(t*550,0,1)*np.exp(-t/d*decay)*np.minimum(1,(d-t)*80)
def mix(*sounds):
    v=np.zeros(max(len(q) for q in sounds))
    for q in sounds:v[:len(q)]+=q
    return v
def delay(d,v):return np.r_[np.zeros(int(hz*d)),v]
def write(name,data,level=.75):
    data=data/max(1e-6,np.max(abs(data)))
    data=np.tanh(1.33*data)*level
    assert np.isfinite(data).all() and np.std(data)>.02
    sp.run(['ffmpeg','-loglevel','error','-y','-f','f32le','-ar',str(hz),'-ac',str(data.ndim),'-i','-','-c:a','libvorbis','-q:a','5',str(out/(name+'.ogg'))],input=data.astype('<f4').tobytes(),check=True)
def bell(f,d=.7):
    return sum(a*ring(f*k,d,b,.003) for k,a,b in [(1,1,6),(2.004,.34,9),(3.001,.14,13),(4.027,.073,20)])
def hzNote(m):return 440*2**((m-69)/12)
def note(m,d=.61):return bell(hzNote(m),d)
for name,steps in {
 'Tap':[83],'Open':[62,69,76],'Close':[69,62],'Discover':[74,78,83,90],
 'Rescue':[79,86,88],'Place':[76,71],'Collect':[83,86,90],'Upgrade':[67,74,78,83],
 'Rare':[71,78,83,88,90,95,98],'Evolve':[62,66,73,78,81,86,90,93],
 'Rebuild':[55,62,69,74,78,79,83,86,88,90,93,95]}.items():
    spacing=.165 if name=='Rebuild' else .073
    write(name,mix(*(delay(i*spacing,note(n,.14 if name=='Tap' else .59+i*.068)) for i,n in enumerate(steps))))
def thud(f):return mix(ring(f,.24,7,.001,f*.2),.59*breath(.17,.18,12),.51*ring(f*.51,.43,8))
write('Train',mix(thud(193),delay(.048,note(78,.23))))
write('Punch',mix(breath(.113,.14,1),delay(.07,thud(152))))
write('Impact',mix(thud(142),.34*bell(361,.46),.27*bell(615,.48)))
write('Crack',mix(thud(175),*(delay(rng.random()*.15,breath(.042,.53)) for i in range(11))))
def chunks(d,n):
    return mix(*(delay(rng.random()**1.3*d,.6*breath(.126,rng.uniform(.012,.43),8)+.22*ring(rng.uniform(76,460),.126,6))for _ in range(n)))
write('Debris',chunks(1.22,29))
write('Break',mix(thud(129),breath(.68,.083),chunks(.62,24)))
write('Explosion',mix(thud(95),2*breath(1.9,.012),1.6*ring(69,1.4,6,.007,31),breath(.53,.19)))
write('Collapse',mix(*(delay(i*.47,mix(1.5*breath(2.4,.007),chunks(.44,26),thud(91+i*4))) for i in range(11))))
write('Fire',mix(.7*breath(3.2,.018,1.7),.29*chunks(2.78,72)))
write('Alarm',mix(ring(552,.26,1,.021,741),delay(.28,ring(740,.19,2,.021,557))),.47)
# Four interchangeable eight-bar loops. Wrap release tails into the next cycle.
chords=[(43,59,62,69),(47,59,66,74),(48,60,67,71),(50,62,66,69),
 (40,59,64,71),(45,60,64,71),(48,59,64,67),(50,57,62,69)]
motifs=[[78,74,None,71,76,None,81,79],[None,74,78,None,83,81,None,76],
 [79,None,None,83,88,86,None,83],[81,76,78,None,None,74,69,None],
 [76,None,83,86,81,None,79,None],[84,None,79,76,None,83,79,74],
 [71,74,None,76,None,79,83,None],[81,None,78,74,76,None,69,None]]
for name in ['Plaza','Explore','Danger','Restore']:
    loop=np.zeros((16*hz,2))
    def add(t,v,gain,pan=0):
        indices=(np.arange(len(v))+round(t*hz))%len(loop)
        loop[indices]+=v[:,None]*gain*np.sqrt([1-pan,1+pan])
    for bar,chord in enumerate(chords):
        t=bar*2
        for j,m in enumerate(chord):
            f=hzNote(m)
            pad=ring(f,3.8,3,.32)+.28*ring(f*2.005,3.8,4,.2)
            add(t,pad,.23 if j==0 else .094,(j-1.5)*.24)
        if name=='Restore':
            add(t+.32,bell(hzNote(chord[3]+12),2.42),.095,.4)
            continue
        if name=='Plaza':
            for j,m in enumerate(motifs[bar]):
                if m:add(t+j*.25+.032*(j%2),note(m,1.02),.125,-.24)
            for u in [.0,.75,1.5]:add(t+u,note(chord[0]+12,1.02),.175)
            for u in [.5,1.5]:add(t+u,breath(.12,.34),.097,.35)
        else:
            urgent=name=='Danger'
            for j,k in enumerate([1,3,2,1,0,2,3,2]):
                add(t+j*.25,note(chord[k]+(12 if j%3==1 else 0),.44),.11,.42 if j%2 else -.42)
                add(t+j*.25+.09,breath(.084,.65),.058)
            for j in range(4):
                add(t+j*.5,thud(90),.22 if urgent else .12)
                add(t+j*.5,ring(hzNote(chord[0]),.41,2),.24)
                if j%2:add(t+j*.5,breath(.28,.26),.146)
                if urgent:
                    add(t+j*.5+.26,thud(159),.17)
                    for k in range(2):add(t+j*.5+.325+k*.073,note(chord[2]+12,.14),.086,.1)
    loop=loop+.16*np.roll(loop[:,::-1],round(hz*.375),axis=0)
    write(name,loop,.73)
