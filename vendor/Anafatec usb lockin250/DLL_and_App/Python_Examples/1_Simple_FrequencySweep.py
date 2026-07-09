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
usb_lia.SetLockInRollOff(0)
tau = usb_lia.SetLockInTimeConst(11)  # 10 ms
time.sleep(1)


# sweep frequency
#start_freq = 99500
#stop_freq = 100500

start_freq = 1000
stop_freq = 100000

nr_of_points = 300
steps = (stop_freq - start_freq) / nr_of_points

# init arrays
R_ = [] 
f_ = []*nr_of_points

curr_freq = start_freq
for i in range(nr_of_points):

    curr_freq += steps
    usb_lia.SetLockInFreq(curr_freq)
    f_.append(curr_freq)

    time.sleep(tau)
    
    # channel R
    R = usb_lia.GetLockInChannel(12)  
    R_.append(R)

plt.plot(f_,R_)
plt.show()

