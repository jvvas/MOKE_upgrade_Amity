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
 Demonstrate impact of 3 different Kps
 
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
usb_lia.SetLockInAmpl(0.1)              # 0.1 V
usb_lia.SetLockInHarm(1)                

Channel = 0      # AUX1
Input = 12       # Lia R
Ti = 0.005
Td = 0

Kp_Array = [-5, -10, -20]
R_ = [[] for _ in range(len(Kp_Array))]     

for i in range(len(Kp_Array)):
    Setpoint = 0.002   
    usb_lia.SetLockInPID(Channel, Input, Setpoint, Kp_Array[i], Ti, Td)
    time.sleep(5)
    
    t = 0
    t_ = []
    print('Kp = ' + str(Kp_Array[i]))
    for j in range(100):   # get 100 datapoins
        R = usb_lia.GetLockInChannel(12)   # R
        t_.append(t)
        R_[i].append(R)
        time.sleep(tau)
        t += tau

        if (j == 30):
            Setpoint = 0.002 * 1.1   # change Setpoint the setpoint by 10%
            usb_lia.SetLockInPID(Channel, Input, Setpoint, Kp_Array[i], Ti, Td)
  
    plt.plot(t_,R_[i], label=f"Kp ={Kp_Array[i]}")
plt.legend()
plt.xlabel('time [s]')
plt.ylabel('R [V]')
plt.show()
   

        
