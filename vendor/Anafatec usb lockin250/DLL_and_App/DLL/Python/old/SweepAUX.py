'''
 * (C) Copyright 04/2022 
 *
 * Anfatec Instruments AG 
 * Melanchthonstr. 28 
 * 08606 Oelsnitz/i.V.
 * Germany
 * https://www.anfatec.de/
 *
 * Feel free to use it.
 *
 
'''

# -*- coding: UTF-8 -*-
import sys
import time
import DLLfunc    #dll functions
import matplotlib
import matplotlib.pyplot as plt

mydelay = DLLfunc.SetTimeConstant(10)[1]    #20 ms
DLLfunc.SetAmplitude(0.5)
DLLfunc.SetInputGain(10)
DLLfunc.SetFrequency(39000)
DLLfunc.SetLockinCoupling(0)
time.sleep(4)

steps = 100
t_=[]*(10*steps)       
R_=[]*(10*steps)

for j in range(steps, 0, -1):
    DLLfunc.SetLockinAUX(0,1,-j*0.1)
    time.sleep(mydelay*5)
    t_.append(-j*0.1)
    R = DLLfunc.GetLockinChannel(2)
    R_.append(R)
    print(-j, ' ', R)
for j in range(0, steps ,1):
    DLLfunc.SetLockinAUX(0,1,j*0.1)
    time.sleep(mydelay*5)
    t_.append(j*0.1)
    R = DLLfunc.GetLockinChannel(2)
    R_.append(R)
    print(j, ' ', R)

plt.plot(t_,R_)
plt.show()
