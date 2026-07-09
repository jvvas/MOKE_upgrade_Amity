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
#import numpy as np

# time constant:
# 0 = 10 µs     1 = 20 µs   2 = 50 µs    3 = 0.1 ms   4 = 0.2 ms
# 5 = 0.5 ms    6 = 1 ms    7 = 2 ms     8 = 5 ms     9 = 10 ms
# 10 = 20 ms    11 = 50 ms  12 = 100 ms  13 = 200 ms  14 = 500 ms
# 15 = 1 s      16 = 2 s    17 = 5 s  
tau = 10
nr_of_points = 500

mydelay = DLLfunc.SetTimeConstant(tau)[1]     
DLLfunc.SetSlope(2)                       # 0 .. 6dB    1 .. 12dB   2 .. 24dB
DLLfunc.SetHarmonic(1)                   
DLLfunc.SetAmplitude(0.5)                 # in V
DLLfunc.SetInputGain(10)                  # high = 1    normal = 10     low = 100
DLLfunc.SetFrequency(39000)
DLLfunc.SetLockinAUX(0,1,10)
#DC -> AC switch needs 2s
DLLfunc.SetLockinCoupling(1)              # 0 dc    1 ac    
time.sleep(10*mydelay+5)

t_=[]*nr_of_points              
In_=[]*nr_of_points

#lin sweep frequency
t = 0
df = mydelay
for i in range(0, nr_of_points):

    # set frequency
    t = t + df # lin sweep      
    t_.append(t)    
    time.sleep(mydelay)
    if i == (0.5*nr_of_points):
        DLLfunc.SetLockinAUX(0,1,0)
        time.sleep(0.1)

    # channel
    # 0 = X     1 = Y     2 = R     3 = Phi     4 = In
    In = DLLfunc.GetLockinChannel(2)   
    In_.append(In)
    print(t, ' ', In)
   
DLLfunc.SetAmplitude(0)     # switch Uac off

plt.plot(t_, In_)
plt.xlabel('time [s]')
plt.ylabel('R [V]')
#plt.xscale('log')
#plt.yscale('log')
plt.show()


