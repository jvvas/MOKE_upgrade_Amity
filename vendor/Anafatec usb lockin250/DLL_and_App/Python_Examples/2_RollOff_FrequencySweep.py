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

# Connected external Generator output with 100 kHz Sine wave with 1.0 Vrms
# to Input of USB Lockin

import time
import LockIn_IOCTL
import matplotlib.pyplot as plt

usb_lia = LockIn_IOCTL.LockIn()     # = init
usb_lia.SetLockInHardGain(1)
usb_lia.SetLockInFreq(100000)
usb_lia.SetLockInHarm(1)
usb_lia.SetLockInCoupling(0)
time_const = usb_lia.SetLockInTimeConst(6)  # 1 ms

# init arrays
R_ = [[] for _ in range(3)]
RollOff = [6,12,24]  #dB

# sweep frequency
start_freq = 95000
stop_freq = 105000
nr_of_points = 100
steps = (stop_freq - start_freq) / nr_of_points

for j in range(3):
    #Set RollOff
    usb_lia.SetLockInRollOff(j)
    curr_freq = start_freq
    time.sleep(1)

    f_ = []*nr_of_points
    for i in range(nr_of_points):

        curr_freq += steps
        usb_lia.SetLockInFreq(curr_freq)
        f_.append(curr_freq)

        time.sleep(time_const)
    
        # channel R
        R = usb_lia.GetLockInChannel(12)  
        R_[j].append(R)

    plt.plot(f_,R_[j], label=f"RollOff {RollOff[j]} dB/oct")
plt.legend()  
plt.show()

