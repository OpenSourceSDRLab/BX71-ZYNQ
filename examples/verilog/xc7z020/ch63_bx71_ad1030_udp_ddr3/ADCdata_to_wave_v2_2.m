%====================================================================%
%Set the valid ADC data width
ADC_DATA_WIDTH = 12;
%ADC Input voltage range±VOL_RANGE (V)
VOL_RANGE = 5;
%Sampling rate (Hz)
SAMPLE_RATE = 50000000;
%ADC Voltage resolution LSB
LSB = VOL_RANGE*2/(2^ADC_DATA_WIDTH);
%====================================================================%

%Read the file data and plot it as a waveform
% Put the captured data file next to this script, or change the file name here
fileID = fopen('ETH_DATA_ACM1030_2023_03_29_12_02_01');
src_data = fread(fileID);
fclose(fileID);
src_data_hex = src_data;

DATA_NUM = length(src_data_hex);
if(DATA_NUM > 1024*64)
  DATA_NUM = 1024*64;
end

voltage_code = 1:DATA_NUM/2;
voltage_code = voltage_code';
for i=1:1:DATA_NUM/2
  if src_data_hex(2*i-1)+src_data_hex(i*2)*256 > 2^(ADC_DATA_WIDTH-1)
    voltage_code(i) = src_data_hex(2*i-1)+src_data_hex(i*2)*256-2^ADC_DATA_WIDTH;
  else
    voltage_code(i) = src_data_hex(2*i-1)+src_data_hex(i*2)*256;
  end
end

%Convert binary ADC data to voltage
voltage = voltage_code*LSB - LSB/2;
%ADC Sampling time
sample_t = 1:DATA_NUM/2;
sample_t = sample_t';
for i=1:1:DATA_NUM/2
  sample_t(i) = 1000000/SAMPLE_RATE * i;
end
subplot(2,1,1)
plot(sample_t,voltage);
axis([0 1000000/SAMPLE_RATE*DATA_NUM/2 -VOL_RANGE VOL_RANGE]) 
title('ADC Acquired voltage display')
xlabel('Sampling time/(us)')
ylabel('Voltage/(V)')
grid on

%FFT
L = DATA_NUM/2;
NFFT = 2^nextpow2(L);
voltage=voltage';
Y = fft(voltage,NFFT)/L;
Fs = SAMPLE_RATE;
f = Fs/2*linspace(0,1,NFFT/2+1);
subplot(2,1,2)
plot(f,2*abs(Y(1:NFFT/2+1)));
xlabel('Frequency (Hz)')
ylabel('|Y(f)|')