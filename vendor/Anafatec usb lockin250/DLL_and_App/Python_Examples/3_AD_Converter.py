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

'''

# Connect In and Ref Out of USB Lockin
# Set Freq to 1Hz -> that should display a sine wave

import time
import LockIn_IOCTL
import matplotlib.pyplot as plt

usb_lia = LockIn_IOCTL.LockIn()         # = init
usb_lia.SetLockInHardGain(1)            # dyn. high
tau = usb_lia.SetLockInTimeConst(10)    # 20 ms
usb_lia.SetLockInAmpl(0.5)              # 0.5 V
usb_lia.SetLockInFreq(1)                # 1 Hz
usb_lia.SetLockInHarm(1)   
time.sleep(1)

t_ = []
In_ = []

for i in range (200):
    In = usb_lia.GetLockInChannel(8)
    time.sleep(tau)     #!!
    t_.append(i * tau)
    In_.append(In)

plt.plot(t_, In_)
plt.show()
