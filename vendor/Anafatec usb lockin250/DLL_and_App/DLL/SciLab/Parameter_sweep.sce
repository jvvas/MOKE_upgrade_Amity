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
clf()

FilePath=get_absolute_file_path('Parameter_sweep.sce')
exec(FilePath+'DLLFunctions.sci', -1)

SetACCoupling(0)    //0 dc
SetAmplitude(0)

start_voltage = 0
stop_voltage = 3
steps = 100
AUX_Channel = 0    //AUX1 = 0, AUX2 = 1
Input_Type = 1     //0=In, 1=0, 10=X, 11=Y, 12=R, 13=Phi

In = zeros(steps, 1)
AUX = linspace(start_voltage, stop_voltage, steps)

for i=1:steps
    SetLockinAUX(AUX_Channel, Input_Type, AUX(i))
    printf('%f\n',AUX(i));
    sleep(100)
    In(i)=GetLockinChannel(4)
end

subplot(2,1,1)
plot(AUX, In)
xlabel('AUX [V]')
ylabel('In [V]')

///////////////////////////////////////////////////////////////////

//1. Differentiation
Ampl = 0.01
SetAmplitude(Ampl)
SetFrequency(10E3)
SetLockinGain(100)
Tau=SetTimeConstant(9)
SetACCoupling(1)
sleep(Tau*10 + 2000)

R = zeros(steps, 1)
SetLockinAUX(AUX_Channel, Input_Type, 0);
sleep(300) //wait set AUX 0V

for i=1:steps
    SetLockinAUX(AUX_Channel, Input_Type, AUX(i))
    printf('%f\n',AUX(i));
    sleep(100)
    R(i)=Ampl-GetLockinChannel(2)
end

subplot(2,1,2)
plot(AUX, R)
xlabel('AUX [V]')
ylabel('R [V]')
