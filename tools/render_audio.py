"""Render original alternate samples for the in-game cue sheet. Requires numpy."""
from pathlib import Path
import wave, re
import numpy as np

root = Path(__file__).resolve().parents[1]
out = root / 'assets/audio/Ranch'
out.mkdir(exist_ok=True)
score = (root / 'src/client/AudioFeedback.luau').read_text(encoding='utf8')
sr = 44100
rng = np.random.default_rng(1207)

def voice(key, speed, ms):
    t = np.arange(round(sr * ms / 1000)) / sr
    u = t * speed
    x = t * 1000 / ms
    noise = rng.normal(size=len(t))
    phase = 2 * np.pi
    if key == 'B':
        f = phase * 440 * u
        y = (np.sin(f) + .36*np.sin(2.004*f)*np.exp(-15*t)
             + .21*np.sin(3.98*f)*np.exp(-38*t)) * np.exp(-4*x)
    elif key == 'K':
        y = (.8*np.sin(phase*315*u) + .45*np.sin(phase*536*u)
             + .33*noise) * np.exp(-7*x)
    elif key == 'H':
        y = (np.sin(phase*(85*u+3*(1-np.exp(-45*u))))
             + .24*noise*np.exp(-28*t)) * np.exp(-4*x)
    else:
        soft = np.convolve(noise,np.hanning(19)/4,mode='same')
        y = soft*np.sin(phase*(190*u+620*u*u))*np.sin(np.pi*x)**2
    return y*np.minimum(1,t/.0015)*np.minimum(1,(1-x)*ms/8)

clips = []
for name, notes in re.findall(r'^\s*(\w+) = "([BKHW]\d+:[^"]+)"', score, re.M):
    mix = np.zeros(sr)
    for note in notes.split():
        ms, speed, volume, duration = map(float,note[1:].split(':'))
        start = round(ms*sr/1000)
        sample = voice(note[0],speed,duration)
        mix[start:start+len(sample)] += volume*sample
    mix = mix[:np.flatnonzero(mix)[-1]+2]
    mix *= min(.68/np.max(abs(mix)),.055)
    pcm = np.round(mix*32767).astype('<i2').tobytes()
    assert .01 < np.sqrt(np.mean(mix**2)) and np.max(abs(mix)) < .7
    with wave.open(str(out/(name+'.wav')),'wb') as f:
        f.setparams((1,2,sr,0,'NONE','not compressed'))
        f.writeframes(pcm)
    clips.append(pcm)
assert len(set(clips)) == len(clips) == 27
print(len(clips), 'unique clips',min(map(len,clips))/88200,max(map(len,clips))/88200)
