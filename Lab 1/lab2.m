%% PRELIMINARY OPERATIONS - BEFORE RUNNING THIS CODE
%  1) Generate a test signal. Choose a sinewave: v(t)=V0*sin(2*pi*f0*t).
%     Amplitude: for instance V0=1V.
%     Frequency: start with a very low frequency value, e.g.: f0=1Hz.
%     Do you remember? A software-timed acquisition mode is useful to acquire very slow-varying
%     signals, like some environmental parameters (e.g., temperature of a room, humidity, etc.)
%     This frequeny must be increased in order to find the limits of the implmented acquisition system!
%     For instance, test this code with these values: f0=[1, 10, 100] Hz.
%     
%  2)The load impedance of the AFG must be set to the value "high impedance".
%
%  3) Visualize the signal with a digital oscilloscope (DSO) in order to verify it.

%% INTRODUCTION
% This code implements a software-timed finite acquisition of a data-set composed by N samples.
% The purpose of this experience is to identify the main limits in using this kind of acquisition.
% The sampling frequency Fs is determined by the system: PC+DAQ, by using the Matlab command pause(T) 
% where T is the wait time in seconds. Therefore, you don't have to initialize the Rate parameter
% for your session, and neither the DurationInSeconds or the NumberOfScans! These parameters are 
% meanigless with a software-timed acquisition mode.


%% 0) List of all the devices connected to the PC. Choose the correct device!

devices = daq.getDevices;


%% 1) Initialization of a new session.

session = daq.createSession('ni');

%% 2) Initialization of a virtual channel for each physical channel. 
%    'aiX', where X is an integer number, corresponds to the analog physical channel.
%    The physical channel (input terminal) must be configure in a "SingleEnded" mode or in a 
%    "Differential" mode, it depends on your physical connections.

ch = session.addAnalogInputChannel('Dev7', 'ai1', 'Voltage');
ch.TerminalConfig = 'SingleEnded';

%% 3) Parameters: N= number of samples, Fs= sampling frequency. 
%     These two parameters must be chosen in order to  properly calculate the FFT of the signal.

N  = 256;
Fs = 5;

%% 4) Acquisition buffer (the acquisition buffer is now on the PC)

data = zeros(1,N);

%% 5) Acquisition loop for a software-timed acquisition mode.
%     To read a single sample from each virtual channel previously initialized, we use
%     the Matlab command: "inputSingleScan". This corresponds to a read command that, through
%     our user interface - the Matlab prompt - we send to the DAQ board in order to acquire a single
%     value. The value is immediately return to the user.
%     The communication interface between Matlab and DAQ is the USB interface, therefore the transmission 
%     latencies over this interface will affect the minimum time distance before sending another read 
%     command.
%     "inputSingleScan" is a blocking function: it's duration depends on our PC and on the transmittion 
%     delay  over the USB cable. 
%     So, the duration of a cycle of the acquisition loop is: 
%
%     Tcycle = Ts + Tread = 1/Fs + Tread
%
%     where 1/Fs is the delay specified for the "pause" command and it corresponds to the sampling period,
%     than it is chosen in accordance with the test signal properies.
%     As long as Ts>>Tread, we have that: 
%
%     Tcycle = Ts = 1/Fs   for Ts >> Tread.
%    
%     A coarse estimation of Tread can be obtained by using the Matlab counter "tic-toc", as you can see
%     directly in the loop here below.

Tread = zeros(1,N);
for n=1:N
    tic
    data(n) = session.inputSingleScan();
    Tread(n) = toc;
    pause(1/Fs);
end


%% 7) Visualization
%  We define here the time axis by assuming: Ts>> Tread. On the contrary, the code should be changed
%  in order to include this contribution.
%  Compare the period of the visualized sinewave with the reference value provided by the AWG. What is the 
%  error:
%
%  error_prc = 100*abs(true_T0 - hat_T0)/true_t0 


t=(0:1:N-1)/Fs; 	% [s]  approximated time axis

figure(1); 
plot(t,data);
xlabel('time [s]');
ylabel('amplitude [V]');
title('Raw samples');


%% 8) Elaboration 
%
%     With the following code it is possible to obtain a better estimate of the error. We consider
%     now the frequency of the acquired time signal and we compare the estimated frequency with the 
%     reference value (provided by the AWG) in order to obtain the error:
%
%     error_prc = 100*abs(true_f0 - hat_f0)/true_f0

X=fft(data,N)/N;
f=(0:1:N-1)*(Fs/N);  %[Hz] approximated frequency axis
minpeakheight = 1/(2*Fs);
[PEAKS,LOCS] = findpeaks(abs(X),"MinPeakHeight",minpeakheight);



%% 9) To check the frequency spectrum: 

figure(2);
plot(f,20*log10(abs(X)));

xlabel('frequency [Hz]');
ylabel('amplitude [dBV]');
title('FFT');

%%

peak_max = max(PEAKS);
indices_peaks = find(PEAKS == peak_max);
hat_f0 = LOCS(indices_peaks(1))*(Fs/N);
true_f0 = Fs;

error_program = 100*abs*true_f0 - hat_f0)/true_f0;