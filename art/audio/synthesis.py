"""Shared offline sound synthesis and Ogg Vorbis encoder."""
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
