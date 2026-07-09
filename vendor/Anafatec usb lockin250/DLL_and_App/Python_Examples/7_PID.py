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
 See LED_Bias-Tee.py to determine Stepoint Range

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



Channel = 0      # AUX1
Input = 12       # Lia R
Setpoint = 0.002   
Kp = -1
Ti = 0.005
Td = 0
usb_lia.SetLockInPID(Channel, Input, Setpoint, Kp, Ti, Td)

