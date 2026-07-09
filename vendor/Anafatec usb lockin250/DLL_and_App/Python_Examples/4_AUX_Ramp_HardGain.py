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

# Connected AUX0 with In from USB Lockin
# the plot will show the usage of the gains by AUX

import time
import LockIn_IOCTL
import matplotlib.pyplot as plt

usb_lia = LockIn_IOCTL.LockIn()       # = init
tau = usb_lia.SetLockInTimeConst(10)  # 20 ms
usb_lia.SetLockInAmpl(0.5)            # 0.5 V

usb_lia.SetLockInFreq(39000)           # 39 kHz
usb_lia.SetLockInCoupling(0)          # 0= dc 1 = ac
time.sleep(2)

  
In_ = [[] for _ in range(3)]
gain = [1,10,100]

steps = 100  # Nr of points 
start = -10
stop = 10

# Create Range from start to stop
step_size = (stop - start) / (steps - 1)
scaled_range = [start + i * step_size for i in range(steps)]

for i in range(3):
    usb_lia.SetLockInHardGain(i+1)  # set gain 1 = x1, 2 = x10, 3 = x100
    time.sleep(1)

    t_= [] #clear
    for j in scaled_range:
        usb_lia.SetLockInAUX(0,1,j)
        time.sleep(tau)
        t_.append(j)
        In = usb_lia.GetLockInChannel(8)  #ADC In
        In_[i].append(In)
        #print(j, ' ', In) 

    plt.plot(t_,In_[i], label=f"Gain x{gain[i]}")
plt.legend()  
plt.show()

