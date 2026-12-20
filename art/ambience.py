"""Generate Bellwick's mono environmental loops. Python 3, standard library only."""
import random, math, wave, array
from pathlib import Path
from math import sin, exp, tau
out=Path(__file__).resolve().parents[1]/"assets"/"ambience"
out.mkdir(exist_ok=True)
random.seed(146)
rate=16000
def write(name,data):
    peak=max(abs(x) for x in data)
    with wave.open(str(out/(name+".wav")),'wb') as wav:
        wav.setparams((1,2,rate,0,"NONE","not compressed"))
        pcm=array.array("h",(round(24576*v/peak*min(1,i/320,(len(data)-1-i)/320)) for i,v in enumerate(data)))
        wav.writeframes(pcm.tobytes())
def whistle(data,t0,length,f0,sweep,flutter,amp):
    phase=0.
    for i in range(int(length*rate)):
        u=i/(length*rate)
        phase+=tau*(f0+sweep*(u-.4)+flutter*sin(u*tau*1.55))/rate
        data[int(t0*rate)+i]+=amp*sin(math.pi*u)**1.8*(sin(phase)+.12*sin(2*phase))
birds=[0.]*(rate*17)
for start in [1.17,4.2,9.72,15.]:
    for j in range(random.choice([2,3,4])):
        whistle(birds,start+.242*j,.175,1620+random.uniform(-215,215),650 if j%2 else -533,97,random.uniform(.38,1.))
write('sparrows',birds)
crickets=[0.]*(rate*11)
for j in range(22):
    if random.random()>.67:continue
    for k in range(4):
        whistle(crickets,j*.48+.056*k,.048,3695+27*k,94,31,.6+.31*sin(j))
write('crickets',crickets)
wind=[]
fan=[]
low=mid=slow=0.
for i in range(13*rate):
    t=i/rate
    v=random.uniform(-.5,.5)
    low+=.093*(v-low)
    mid+=.41*(v-mid)
    slow+=.012*(v-slow)
    wind.append((low-slow+.081*mid)*(.65+.21*sin(2*t)+.16*sin(.845*t)))
    fan.append((.06*sin(87*t*tau)+.05*sin(174*t*tau)+.02*sin(352*t*tau)+low*.39)*(.79+.15*sin(7*t)))
write("leaves",wind)
write("fan",fan)
