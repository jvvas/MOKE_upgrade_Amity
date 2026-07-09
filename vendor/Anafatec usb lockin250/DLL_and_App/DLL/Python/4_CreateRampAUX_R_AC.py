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

start_voltage = -10
stop_voltage = 10
nr_of_steps = 500
AUX_channel = 0            # 0 AUX1  1 AUX2
Input_type = 1            # 0 In    10 X    11 Y    12 R    13 Phi

tau=9
Ampl=0.5
mydelay = DLLfunc.SetTimeConstant(tau)[1]     
DLLfunc.SetSlope(2)                          # 0 .. 6dB    1 .. 12dB   2 .. 24dB
DLLfunc.SetHarmonic(1)                   
DLLfunc.SetAmplitude(Ampl)                      # in V
DLLfunc.SetInputGain(10)                      # high = 1    normal = 10     low = 100
DLLfunc.SetFrequency(39000)
DLLfunc.SetLockinCoupling(1)    #0 dc  
time.sleep(mydelay*10+3)

Voltage_=[]*nr_of_steps              
In_=[]*nr_of_steps

Voltage = start_voltage
dVoltage =((stop_voltage - start_voltage)/nr_of_steps);
#Kugel an Magnet 
DLLfunc.SetLockinAUX(AUX_channel, Input_type, 10);
time.sleep(5)

for i in range(0, nr_of_steps):    
    Voltage = Voltage + dVoltage      # lin sweep
    Voltage_.append(Voltage)
    DLLfunc.SetLockinAUX(AUX_channel, Input_type, Voltage);
    time.sleep(0.1)

    # Get channel In
    # 0 = X     1 = Y     2 = R     3 = Phi     4 = In
    In = Ampl-DLLfunc.GetLockinChannel(4)   
    In_.append(In)
    print(Voltage, ' ', In)
   
#DLLfunc.SetAmplitude(0)     # switch Uac off

plt.plot(Voltage_, In_)
plt.xlabel('AUX [V]')
plt.ylabel('R [V]')
#plt.xscale('log')
#plt.yscale('log')
plt.show()
