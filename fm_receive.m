function [audio, Fa] = fm_receive(iq, offsetHz)
%FM_RECEIVE Recover one mono FM channel from 2.6 MS/s complex samples.
% offsetHz is the desired RF frequency minus the recording center, in Hz.
% Requires Signal Processing Toolbox. Supply at least 0.1 s of data.
Fs = 2600000;
Fd = Fs/10;
Fa = 48000;
assert(isvector(iq) && numel(iq) >= Fs/10, 'Supply at least 0.1 s of IQ samples.');
assert(isscalar(offsetHz) && isreal(offsetHz) && abs(offsetHz)+105000 < Fs/2, ...
    'The full channel must fit inside the capture.');
iq = double(iq(:));

% Translate the selected channel to zero, filter and decimate by ten.
t = (0:numel(iq)-1)' / Fs;
tuned = iq .* exp(-1j*2*pi*offsetHz*t);
b = fir1(400, 105000/(Fs/2), kaiser(401,7.5));
z = upfirdn(tuned,b,1,10);
% Compensate 200 input samples of group delay and discard edge transients.
z = z(21:20+floor(numel(iq)/10));
z = z(21:end-20);

% Phase advance in radians per sample gives a frequency estimate in Hz.
v = Fd/(2*pi) * angle(z(2:end) .* conj(z(1:end-1)));
v = v - mean(v);
mono = conv(v, fir1(400,15000/(Fd/2),kaiser(401,7.5)), 'same');

% Apply 50 microsecond de-emphasis and convert from 260 to 48 kHz.
a = exp(-1/(Fd*50e-6));
audio = resample(filter(1-a,[1 -a],mono),12,65);
audio = audio - mean(audio);
audio = 0.95*audio / max(max(abs(audio)),eps);
end
