function [s, fs] = Billie_Jean

tempo = 120; %BPM
T = 1/(tempo/60)/2;
fs = 44100;
n = round(fs*T);

bass = [ ...
        repmat([00 00 00 00 00 00 00 00]',2,1); ...
        repmat([08 05 07 08 07 05 04 05]',12,1); ...
        repmat([ ...
                11 08 10 11 00 08 07 08 ...
                11 08 10 11 00 08 07 05 ...
                08 05 07 08 07 05 04 05 ...
                08 05 07 08 07 05 04 05 ...
                                       ]',2,1); ...
        repmat([08 05 07 08 07 05 04 05]',4,1); ...
        ];
    
keys = [ ...
        repmat([00 00 00 00 00 00 00 00]',6,1); ...
        repmat([ ...
                08 00 00 09 00 00 00 00 ...
                10 00 00 09 00 00 00 00 ...
                                       ]',4,1); ...
        repmat([ ...
                11 00 00 11 00 00 00 00 ...
                11 00 00 11 00 00 00 00 ...
                08 00 00 09 00 00 00 00 ...
                10 00 00 09 00 00 00 00 ...
                                       ]',2,1); ...
        repmat([ ...
                08 00 00 09 00 00 00 00 ...
                10 00 00 09 00 00 00 00 ...
                                       ]',2,1); ...
       ];

drums = repmat([01 03 02 03 01 03 02 03]',26,1);

s = zeros(length(bass)*n,1);
DrumSamples = GenerateDrums(n,T);

for i = 1:length(bass)
    
    if bass(i) ~= 0
        s = LoadSineNote(s,i,n,false,bass(i),1/8,0.25,T);
    end
    if keys(i) ~= 0
        s = LoadSineNote(s,i,n,false,keys(i)  ,1/2,0.05,T);
        s = LoadSineNote(s,i,n,false,keys(i)+2,1/4,0.05,T);
        s = LoadStepNote(s,i,n,false,keys(i)  ,1/2,0.007,T);
        s = LoadStepNote(s,i,n,false,keys(i)+2,1/4,0.007,T);
    end
    if drums(i) ~= 0
        s = LoadDrum(s,i,n,0.6,DrumSamples(:,drums(i)));
    end
end

sound(s,fs);

function Samples = GenerateDrums(n,T)

rng(0,'twister');

tn = linspace(0,T,n)';
Samples = zeros(n,3);

%bass drum
a = 2*pi*100/(n/T);
yn = filter(a,[1 a-1],(2*rand(size(tn))-1));
Samples(:,1) =  0.50*exp(-2*pi*3*tn).*sin(2*pi*(300./(300*tn+1)+60).*tn) + ...
                0.12*exp(-2*pi*3*tn).*sin(2*pi*(300./(300*tn+1)+90).*tn) + ...
                0.25*exp(-2*pi*6*tn).*yn;
%snare drum
a = 2*pi*2200/(n/T);
yn = filter(a,[1 a-1],(2*rand(size(tn))-1));
Samples(:,2) =  0.50*exp(-2*pi*6*tn).*sin(2*pi*(20./(10*tn+1)+150).*tn) + ...
                0.25*exp(-2*pi*6*tn).*sin(2*pi*(20./(10*tn+1)+300).*tn) + ...
                0.25*exp(-2*pi*4*tn).*yn;
%hi-hat
a = 2*pi*4500/(n/T);
yn = filter([1-a a-1],[1 a-1],(2*rand(size(tn))-1));
Samples(:,3) =  0.13*(1-1./exp(2*pi*128*tn)).*exp(-2*pi*8*tn).*yn;


function s = LoadDrum(s,i,n,v,DrumSample)

idx = NoteIndices(i,n,n);
s(idx) = s(idx) + v*DrumSample;

function idx = NoteIndices(i,n,len)
   
idx = (i-1)*n+1:(i-1)*n+len;

function[notes, scale] = GenerateNotes(major)

octaves = 2;
notes = 369.994*2.^((0:(octaves*12))/12); %F#
%1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 11 20 21 22 23 24 25
%1   2   3 4   5    6     7  8     2     3  4     5     6     7  8
%1   2 3   4   5 6     7     8     2  3     4     5  6     7     8
if major
    scale = [1 1+cumsum(repmat([2 2 1 2 2 2 1],1,octaves))];
else
    scale = [1 1+cumsum(repmat([2 1 2 2 1 2 2],1,octaves))];
end

function s = LoadStepNote(s,i,n,major,note,ff,gain,T)

[notes, scale] = GenerateNotes(major);
hm = [1.0 0.0 0.0 0.0 0.00];
hm = hm/sum(hm);

tn = linspace(0,T,n)';
en = interp1([0 0.05 T-0.05 T],[0 1 1 0],tn);

y = zeros(size(tn));
for h = 1:length(hm)
    y = y + gain*hm(h)*en.*square(2*pi*h*ff*notes(scale(note))*tn);
end

idx = NoteIndices(i,n,n);
s(idx) = s(idx) + y;

function s = LoadSineNote(s,i,n,major,note,ff,gain,T)

[notes, scale] = GenerateNotes(major);
hm = [1.0 0.5 0.02 0.1 0.01];
hm = hm/sum(hm);

tn = linspace(0,T,n)';
en = interp1([0 0.05 T-0.05 T],[0 1 1 0],tn);

y = zeros(size(tn));
for h = 1:length(hm)
    y = y + gain*hm(h)*en.*sin(2*pi*h*ff*notes(scale(note))*tn);
end

idx = NoteIndices(i,n,n);
s(idx) = s(idx) + y;