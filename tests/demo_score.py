import numpy as np,wave
s=24000
a=np.zeros(60*s)
for i in range(75):
 f=[196,294,392,440,494,392,294,220,164.81,246.94,329.63,392,440,329.63,246.94,220][i%16]
 t=np.arange(min(s*3,len(a)-i*19200))/s
 a[i*19200:i*19200+len(t)]+=.095*(np.sin(6.283185*f*t)+.22*np.sin(12.574*f*t))*(1-np.exp(-60*t))*np.exp(-2*t)
for i,x in enumerate([4,8,10,12,15,19,21,25,29,40,44,47,50,54,57]):
 t=np.arange(s)/s
 a[x*s:x*s+s]+=.23*np.sin(6.283185*[523,659,784,880][i%4]*t)*np.exp(-7*t)
a[-s:]*=np.linspace(1,0,s)
with wave.open("score.wav","wb") as w:
 w.setparams((1,2,s,0,'NONE','NONE'));w.writeframes((a*32000).astype('<i2').tobytes())
