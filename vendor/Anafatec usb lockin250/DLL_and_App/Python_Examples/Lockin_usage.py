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


usb_lia = LockIn_IOCTL.LockIn()     # = init
usb_lia.SetLockInFreq(100)
usb_lia.SetLockInAmpl(0.1)
usb_lia.SetLockInPhase(90)
usb_lia.SetLockInHarm(1)
usb_lia.SetLockInPllOn(0)
usb_lia.SetLockInTimeConst(7)
usb_lia.SetLockInRollOff(1)
In = usb_lia.GetLockInChannel(8)
Status = usb_lia.GetLockInStatus()
usb_lia.SetLockInHardGain(1)
usb_lia.SetLockInCoupling(0)
usb_lia.SetLockInTimeBase(0.001)
usb_lia.SetLockInSync(1)
usb_lia.SetLockInAUX(0,1,1.0)
usb_lia.SetLockInPID(0, 0, 20, 0.1, 1, 0) 
usb_lia.SetLockInInputConf(0)
usb_lia.RestartXAxis()
usb_lia.GetOszi()


