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

start_voltage = 0
stop_voltage = 3
nr_of_steps = 100
AUX_channel = 0            # 0 AUX1  1 AUX2
Input_type = 1             # 0 In    10 X    11 Y    12 R    13 Phi

Ampl=0
f=1         #not used
tau=9    #9 .. 10 ms

mydelay = DLLfunc.SetTimeConstant(tau)[1]   #not used
DLLfunc.SetSlope(2)             # not used
DLLfunc.SetHarmonic(1)          # not used          
DLLfunc.SetAmplitude(Ampl)      # in V
DLLfunc.SetInputGain(1)         # high = 1    normal = 10     low = 100
DLLfunc.SetFrequency(f)         # not used
DLLfunc.SetLockinCoupling(0)    # 0 dc  
time.sleep(mydelay*10+2)

Voltage_=[]*nr_of_steps              
In_=[]*nr_of_steps

Voltage = start_voltage 
dVoltage =((stop_voltage - start_voltage)/nr_of_steps);

for i in range(0, nr_of_steps):    
    Voltage = Voltage + dVoltage      # lin sweep      
    Voltage_.append(Voltage)
    DLLfunc.SetLockinAUX(AUX_channel, Input_type, Voltage);
    time.sleep(0.1)

    # Get channel In
    # 0 = X     1 = Y     2 = R     3 = Phi     4 = In
    In = DLLfunc.GetLockinChannel(4)   
    In_.append(In)
    print(Voltage, ' ', In)

plt.subplot(211)
plt.plot(Voltage_, In_)
plt.ylabel('In [V]')



# 1. Ableitung
''' --------- '''
Ampl=0.01
f=10E3
tau=9    #9 .. 10 ms
''' --------- '''

mydelay = DLLfunc.SetTimeConstant(tau)[1]          
DLLfunc.SetAmplitude(Ampl)                     # in V
DLLfunc.SetInputGain(100)                      # high = 1    normal = 10     low = 100
DLLfunc.SetFrequency(f)
DLLfunc.SetLockinCoupling(1)    #1 ac = dc reject  
time.sleep(mydelay*10+2)

Voltage2_=[]*nr_of_steps              
R_=[]*nr_of_steps

Voltage = start_voltage 
DLLfunc.SetLockinAUX(AUX_channel, Input_type, 0);
time.sleep(0.3) #wait set AUX 0V

for i in range(0, nr_of_steps):    
    Voltage = Voltage + dVoltage      # lin sweep      
    Voltage2_.append(Voltage)
    DLLfunc.SetLockinAUX(AUX_channel, Input_type, Voltage);
    time.sleep(0.1)

    R = Ampl-DLLfunc.GetLockinChannel(2)   #Channel R
    R_.append(R)
    print(Voltage, ' ', R)

plt.subplot(212)
plt.plot(Voltage2_, R_)
plt.xlabel('AUX [V]')
plt.ylabel('R [V]')
plt.show()

