%Function for I-S
function S = image2sound(Image)

max_dimension = 10000;

Red = Image(:,:,1);
Green = Image(:,:,2);
Blue = Image(:,:,3);

[heightR,widthR] = size(Red);
%Dimensions are all same for R,G,B
he = (heightR/max_dimension)*2 - 1;%normalised
we = (widthR/max_dimension)*2 - 1;

ODR = (double(Red(:))/255)*2 -1; %ODR = One Dimension Red,Normalised
ODG = (double(Green(:))/255)*2 -1;
ODB = (double(Blue(:))/255)*2 -1;

%Adding height and width so easier to decode
S = cat(1,he,we,ODR,ODG,ODB);

%sound(S,25000);
end


%% 

%Function for S-I
function I = sound2image(Sound)
max_dimension = 10000;


%finding height and width and chaning to integers
height = round((Sound(1)+1)*max_dimension/2);
width = round((Sound(2)+1)*max_dimension/2);

Sound = Sound(3:end);
S = reshape(Sound,[],3);

R = S(:,1);
G = S(:,2);
B = S(:,3);



%error check
if (height*width*3~=length(Sound))
    disp("Error with image Sizing")
end


%reverse R,G,B to their original values(remove normalization)
R = uint8((R+1)*255/2);
G = uint8((G+1)*255/2);
B = uint8((B+1)*255/2);

% Reshape image to its original dimensions
I = zeros(height, width, 3,'uint8'); %important use uint8 since imread takes uint8 data type
I(:,:,1) = reshape(R, height, width);
I(:,:,2) = reshape(G, height, width);
I(:,:,3) = reshape(B, height, width);

%I is the image matrix
end
%% 


%Example I-S-I
Original_Image = imread("../Images/image.png");
Created_SoundI = image2sound(Original_Image);

New_Image = sound2image(Created_SoundI);

% Display  original and reconstructed images side by side
figure;
subplot(1, 2, 1);
imshow(Original_Image);
title('Original Image');

subplot(1, 2, 2);
imshow(New_Image);
title('Reconstructed Image');
audiowrite("createdAudio.wav",Created_SoundI,25000)
%{
%Example S-I-S
Original_Sound = audioread("../Audio/Audio.wav");
Created_ImageS = sound2image(Original_Sound);

figure;
imshow(Created_ImageS);

New_Sound = image2sound(Created_ImageS);


% Play the original and newly created sounds
sound(Original_Sound, 25000);
pause(length(Original_Sound)/25000 + 1); % Wait for the sound to finish
sound(New_Sound, 25000);

%}