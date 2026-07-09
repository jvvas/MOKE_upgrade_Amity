// (C) Copyright 04/2022 
//
// Anfatec Instruments AG 
// Melanchthonstr. 28 
// 08606 Oelsnitz/i.V.
// Germany
// https://www.anfatec.de/
//
// Feel free to use it.

clear

FilePath=get_absolute_file_path('Multiple_Devices.sce')
exec(FilePath+'DLLFunctions.sci', -1)

// 2 Devices
// Input Device 1 should be Output Device 2 & the other way

ID1='\\?\pci#ven_1004&dev_6672&subsys_00000000&rev_01#0000000101000a3500#{a925fdcb-f1fa-4881-be23-e735c03bfb68}'    //PCI50
ID2='\\?\pci#ven_1004&dev_6672&subsys_00000000&rev_01#4&38d01f93&0&30a4#{a925fdcb-f1fa-4881-be23-e735c03bfb68}'     //PCI24

//SetDevice(ID1, 'LockinSciLab.dll')
//SetDevice(ID2, 'LockinSciLab2.dll')
//disp(link("show"))

//disp(GetVersion(0))
//disp(GetVersion(1))

a=link(FilePath+'\LockinSciLab.dll', list_functions);
b=link(FilePath+'\LockinSciLab.dll', list_functions);
