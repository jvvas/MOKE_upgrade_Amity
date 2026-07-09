'''
 * (C) Copyright 07/2025 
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
 LED Bias-Tee Example
 
 get schematics file for qucs:
 https://www.anfatec.net/de/Support/1_Lockin/qucs/Diode2.sch

'''

import LockIn_IOCTL  
import time
import matplotlib.pyplot as plt


usb_lia = LockIn_IOCTL.LockIn()         # = init
usb_lia.SetLockInHardGain(1)            # dyn. high
tau = usb_lia.SetLockInTimeConst(10)    # 20 ms
usb_lia.SetLockInFreq(100000)           # 100 kHz
usb_lia.SetLockInCoupling(0)            # 0 = dc
usb_lia.SetLockInAmpl(0.1)             # 0.1 V
usb_lia.SetLockInHarm(1)                


steps = 100  # Nr of points 
start = -5
stop = 5

# Create Range from start to stop
step_size = (stop - start) / (steps - 1)
scaled_range = [start + i * step_size for i in range(steps)]

In_ = []
R_ = []
for j in scaled_range:
    usb_lia.SetLockInAUX(0,1,j)  # AUX1
    print(j)
    time.sleep(3*tau)
    In = usb_lia.GetLockInChannel(8)   # ADC = In
    R = usb_lia.GetLockInChannel(12)   # R
    In_.append(In)
    R_.append(R)


plt.plot(scaled_range, In_, label="In")
plt.plot(scaled_range, R_, label="R")
plt.legend()  
plt.show()

