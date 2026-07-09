'''
 * (C) Copyright 01/2024
 *
 * Anfatec Instruments AG 
 * Melanchthonstr. 28 
 * 08606 Oelsnitz/i.V.
 * Germany
 * https://www.anfatec.de/
 *
 * Feel free to use it.
 *
 
'''

import MyClass
import time
 
#1D1 = PCI 50     ID2 = 24       ID3 = USB28
ID1='\\\\?\\pci#ven_1004&dev_6672&subsys_00000000&rev_01#0000000101000a3500#{a925fdcb-f1fa-4881-be23-e735c03bfb68}'
ID2='\\\\?\\usb#vid_2697&pid_2000#5&2a1e07f9&0&4#{172a36cd-2218-437b-94a9-ea69328af3c8}'
#ID3='\\\\?\\usb#vid_2697&pid_2000#5&12c98ce3&0&4#{172a36cd-2218-437b-94a9-ea69328af3c8}'

# Init Devices
Device1 = MyClass.MyDevice(ID1, "Lockin.dll")
Device2 = MyClass.MyDevice(ID2, "Lockin2.dll")

#Device1.SetUsedDeviceByIndex(0);

# Change Settings
Device1.SetInputGain(1)
Device1.SetAmplitude(0.9);
Device1.SetFrequency(10000)
Device1.SetLockinCoupling(0)


Device2.SetInputGain(1)
Device2.SetAmplitude(0.5);
Device2.SetFrequency(1000);
Device2.SetLockinCoupling(0)

time.sleep(0.5)

# Output Device 1 should be Input Device 2
#print(Device2.GetLockinChannel(2))
#print(Device1.GetLockinChannel(2))

