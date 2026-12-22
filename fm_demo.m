function fm_demo
%FM_DEMO Verify the FM receiver on two simulated stations, without files.
% Run fm_demo from this folder in MATLAB with Signal Processing Toolbox.
Fs = 2600000;
t = (0:Fs/2-1)'/Fs;
offsets = [-400000 300000];
tones = [1000 2200];
deviation = [60000 50000];
amplitude = [1 0.65];
iq = zeros(size(t));
for k = 1:2
    phase = 2*pi*offsets(k)*t + deviation(k)/tones(k)*sin(2*pi*tones(k)*t);
    iq = iq + amplitude(k)*exp(1j*phase);
end

% Compare the full spectrum and the mean of shorter FFT magnitudes.
L = 65536;
blocks = reshape(iq(1:L*floor(numel(iq)/L)),L,[]);
avg = fftshift(mean(abs(fft(blocks,[],1)),2));
fullMag = abs(fftshift(fft(iq)));
figure('Name','Simulated FM channels');
subplot(3,1,1)
plot((-numel(iq)/2:numel(iq)/2-1)*Fs/numel(iq)/1e3, ...
    20*log10(fullMag/max(fullMag)+eps))
hold on
plot((-L/2:L/2-1)*Fs/L/1e3,20*log10(avg/max(avg)+eps))
ylim([-100 5])
xlabel('Offset (kHz)')
ylabel('Relative dB')
legend('Full FFT','Averaged magnitude')
title('Synthetic input | Each spectrum normalized to its own peak')
grid on

for k = 1:2
    [audio,Fa] = fm_receive(iq,offsets(k));
    spectrum = abs(fft(audio.*hann(numel(audio))));
    spectrum = spectrum(1:floor(numel(audio)/2)+1);
    freq = (0:numel(spectrum)-1)'*Fa/numel(audio);
    [~,peak] = max(spectrum);
    measured = freq(peak);
    fprintf('Expected %d Hz, recovered %.2f Hz\n',tones(k),measured);
    assert(abs(measured-tones(k)) < 4,'Audio tone outside tolerance.');
    subplot(3,1,k+1)
    plot(freq,spectrum/max(spectrum))
    xlim([0 4000])
    xlabel('Audio frequency (Hz)')
    ylabel('Relative magnitude')
    title(sprintf('Channel at %+d kHz | Recovered %.2f Hz',offsets(k)/1000,measured))
    grid on
end
disp('Both tone checks passed.')
end
