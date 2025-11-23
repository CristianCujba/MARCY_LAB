%% IMPORTANT!!!! - PRELIMINARY OPERATIONS - BEFORE RUNNING THIS CODE
%
%  1) Generate the test signal by using an AWG (Arbitrary Waveform Generator).
%     Start with a very simple test signal, e.g. a sinewave: v(t)=V0*sin(2*pi*f0*t),
%     by setting an amplitude value V0=1V and a frequency value f0=20Hz.
%     Then, try different values by changing frequency and amplitude.
% 
%     Important: the load impedance of the AWG must be set to the value "high impedance". 
%     In this circuit the load, for the AWG, is represented by the DAQ that has an input
%     impedance very high (about GOhm - read the manual to obtain this value). 
%
%  2) Visualize the signal with a digital oscilloscope (DSO) and verify the settings of the parameters. 

%% INTRODUCTION
% This code implements a finite acquisition of a data-set composed by a given number of samples.
% The purpose of this experience is to create a first "Hello world!" program in order to start acquiring
% data with a commericial DAQ.

%% PRELIMINARY OPERATION
% 0) Obtain the list of all the devices connected to the PC. Choose the correct device!
%    Pay attention to the flag "isSimulated" in order to distinguish between simulated DAQ and real DAQ.

devices = daq.getDevices;


%% HELLO WORLD! PROGRAM
%% 1) Initialization of a new session. Take a look at the different parameters of the variables "session".

session = daq.createSession('ni');

% For a finite acquisition we must set two parameters that define the timing properties of the DAQ:
% - Rate [Sps], that specifies the sampling frequency
% - DurationInSeconds [s], that defines the time duration of the acuired interval
% These two values must be chosen on the basis of the signal that we want to acquire.
% Important: make a sketch of the portion of signal that you expect to see!

session.Rate = 300;
session.DurationInSeconds = 3;

%% 2) Initialization of the virtual channels.
% Now, for each physical channel from which we want to acquire samples, we must inizialize a virtual channel.
% The virtual channel must be associated to the corresponding physical channel 'aiX', where X is 
% an integer number. The parameters of the virtual channel must be properly configured, as explained here below. 

ch = session.addAnalogInputChannel('Dev5', 'ai0', 'Voltage');
ch.TerminalConfig = 'SingleEnded';

% In "SingleEnded" mode, the electric signal, provided in input to the ADC, corresponds to the voltage difference 
% between the input terminal 'aiX' and the ground terminal. Look at the physical connections to find the correct
% terminal configuration. The two options here considered are: "SingleEnded" and "Differential".

%% 3) Acquisition of a data-set
data = session.startForeground();


%% 4) Visualization
% Compare the signal provided by Matlab with your initial sketch.

N  = session.NumberOfScans;
Fs = session.Rate;

t=[0:1.0/Fs:N-1];
figure(1); 
plot(t,data, '-x');
xlabel('time [s]');
ylabel('amplitude [V]');
title('Raw samples');