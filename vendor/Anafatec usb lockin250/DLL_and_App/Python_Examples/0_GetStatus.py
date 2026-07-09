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


import time
import LockIn_IOCTL

def CheckOverloadStatus():
    Status = usb_lia.GetLockInStatus()
    if ((Status & 2) == 2):
        print('Overload!')
    elif ((Status & 2) == 0):
        print('OK')
        

usb_lia = LockIn_IOCTL.LockIn()     # = init
usb_lia.SetLockInFreq(100)
usb_lia.SetLockInHardGain(1)
usb_lia.SetLockInAmpl(0.1)
for i in range(5):
    CheckOverloadStatus()
    time.sleep(0.5)
    

# make overload
usb_lia.SetLockInHardGain(100)
for i in range(5):
    CheckOverloadStatus()
    time.sleep(0.5)




