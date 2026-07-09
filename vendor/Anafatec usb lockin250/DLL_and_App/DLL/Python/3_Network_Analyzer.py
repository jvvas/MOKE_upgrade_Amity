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

mydelay = DLLfunc.SetTimeConstant(6)[1]      # 10 ms
DLLfunc.SetSlope(0)                          # 0 .. 6dB    1 .. 12dB   2 .. 24dB
DLLfunc.SetHarmonic(1)                       # 1
DLLfunc.SetAmplitude(1)                      # 0 V
DLLfunc.SetInputGain(1)                      # high res.
DLLfunc.SetLockinCoupling(0)                 # 0 dc    1 ac
time.sleep(1)

freq_start = 37000
freq_stop = 41000
nr_of_points = 200

f_=[]*nr_of_points              
R_=[]*nr_of_points
Phi_=[]*nr_of_points

#sweep frequency
for i in range(0, nr_of_points):

    # set frequency
    curr_freq = freq_start*((freq_stop/freq_start)**(i/(nr_of_points-1)))   
    f_.append(curr_freq)
    DLLfunc.SetFrequency(curr_freq)    
    time.sleep(mydelay+0.00001)

    # channel R
    R = DLLfunc.GetLockinChannel(2)   
    R_.append(R)

    # channel Phi
    Phi = DLLfunc.GetLockinChannel(3)   
    Phi_.append(Phi)    
    print(curr_freq, ' ', R, ' ', Phi)

fig, ax1 = plt.subplots()


# R
color = 'r'  #red

ax1.set_xscale('linear') # 'linear' / 'log'
ax1.set_yscale('linear') # 'linear' / 'log'
ax1.set_xlabel('frequency [Hz]')
ax1.set_ylabel('R [V]', color=color)
ax1.plot(f_, R_, color=color)
ax1.tick_params(axis='y', labelcolor=color)


ax2 = ax1.twinx()
# Phase
color = 'b' #blue
ax2.set_ylabel('Phase [°]', color=color)
ax2.plot(f_, Phi_, color=color)
ax2.tick_params(axis='y', labelcolor=color)

fig.tight_layout()
plt.show()

