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
tau = 11
freq_start = 100
freq_stop = 1000
nr_of_points = 200

mydelay = DLLfunc.SetTimeConstant(tau)[1]     
DLLfunc.SetSlope(2)                          # 0 .. 6dB    1 .. 12dB   2 .. 24dB
DLLfunc.SetHarmonic(1)                   
DLLfunc.SetAmplitude(0.5)                      # in V
DLLfunc.SetInputGain(10)                      # high = 1    normal = 10     low = 100
#DC -> AC switch needs 2s
DLLfunc.SetLockinCoupling(1)                 # 0 dc    1 ac    
time.sleep(10*mydelay+2)

f_=[]*nr_of_points              
R_=[]*nr_of_points

#log sweep frequency
curr_freq = freq_start
df = (freq_stop/freq_start)**(1/(nr_of_points-1))
for i in range(0, nr_of_points):

    # set frequency
    curr_freq = curr_freq * df # log sweep      
    f_.append(curr_freq)
    DLLfunc.SetFrequency(curr_freq)    
    time.sleep(mydelay)

    # channel
    # 0 = X     1 = Y     2 = R     3 = Phi
    R = DLLfunc.GetLockinChannel(2)   
    R_.append(R)
    print(curr_freq, ' ', R)
   
DLLfunc.SetAmplitude(0)     # switch Uac off

plt.plot(f_,R_)
plt.xlabel('frequency [Hz]')
plt.ylabel('R [V]')
#plt.xscale('log')
#plt.yscale('log')
plt.show()


