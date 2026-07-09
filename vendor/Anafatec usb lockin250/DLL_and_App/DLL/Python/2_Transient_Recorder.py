'''
 * (C) Copyright 05/2025 
 *
 * Anfatec Instruments AG 
 * Melanchthonstr. 28 
 * 08606 Oelsnitz/i.V.
 * Germany
 * https://www.anfatec.de/
 *
 * Feel free to use it.
 *

 tested in python 3.12.7 64-bit

'''

# Connect In and Ref of USB Lockin
# Set Freq to 1Hz -> that should display a sine wave

# -*- coding: UTF-8 -*-
import DLLfunc    #dll functions
import time
import matplotlib.pyplot as plt

tau = DLLfunc.SetTimeConstant(8)[1]    
DLLfunc.SetAmplitude(0.5)
DLLfunc.SetInputGain(1)
DLLfunc.SetFrequency(1)                # 1 Hz
time.sleep(1)

t_ = []
In_ = [] 

for i in range (100):
    time.sleep(tau)
    t_.append(i * tau)

    # Channels: 0 = X     1 = Y     2 = R     3 = Phi
    In = DLLfunc.GetLockinChannel(4)  # In = ADC
    In_.append(In)

plt.plot(t_, In_)
plt.show()
