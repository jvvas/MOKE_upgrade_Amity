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

 get osc data over IOCTL
 tested in python 3.12.7 64-bit

'''

import time
import LockIn_IOCTL
import matplotlib.pyplot as plt

# init 
usb_lia = LockIn_IOCTL.LockIn()         # = init
usb_lia.SetLockInHardGain(1)            # dyn. high
tau = usb_lia.SetLockInTimeConst(7)     # 2 ms
usb_lia.SetLockInFreq(100)               # in Hz
usb_lia.SetLockInCoupling(0)            # 0= dc 1 = ac
usb_lia.SetLockInAmpl(0.1)              # in V
usb_lia.SetLockInRollOff(0)             # 6 dB/oct
usb_lia.SetLockInHarm(1)   


# SetLockInTimeBase calls OsziInit1
usb_lia.RestartXAxis()
#timebase = usb_lia.SetLockInTimeBase(0.01)  # time between two data points in s

timebase = usb_lia.SetLockInTimeBase(0.001)  # time between two data points in s
print(timebase)

time.sleep(0.4) # wait enough time until getting data

# usb lockin buffer is filled with old data points
# so discard the first data points
data = usb_lia.GetOszi()  
time.sleep(0.1)
data = usb_lia.GetOszi()
time.sleep(0.1)
data = usb_lia.GetOszi()

# 0 = time now, 3 = LiaX, 4 = LiaY
plt.plot(data[0],data[3], label ="Lia X")  # 0=X-axis, 3=X
plt.plot(data[0],data[4], label ="Lia Y")  # 0=X-axis, 4=Y
plt.xlabel('time')
plt.ylabel('LiaX, LiaY')
plt.legend()
plt.show()
