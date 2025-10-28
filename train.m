% --- 1. SETTINGS: (CHANGE THESE PATHS) ---
% ⚠️ This MUST be the 'outputFolder' from your LAST script
standardTileFolder = 'C:\Users\dauru\OneDrive\Documents\MATLAB\photo_mosaic\tile_database'; 
outputFeatureFile = 'tile_features.mat'; % This is the database file we will create

% --- 2. SETUP THE NETWORK ---
fprintf('Loading pre-trained network (resnet50)...\n');
net = resnet50;
inputSize = net.Layers(1).InputSize;
featureLayer = 'avg_pool';
featureSize = 2048; % For resnet50, 'avg_pool' has 2048 features

% --- 3. SETUP THE IMAGE DATA ---
fprintf('Finding standardized tiles...\n');
imds = imageDatastore(standardTileFolder);
allFilePaths = imds.Files;
numImages = numel(allFilePaths);
fprintf('Found %d tile images.\n', numImages);

% Create an augmented datastore...
% This is the line that fixes the grayscale error
%
% 👇👇👇 NOTE: We have REMOVED 'MiniBatchSize' from this line 👇👇👇
auds = augmentedImageDatastore(inputSize(1:2), imds, ...
    'ColorPreprocessing', 'gray2rgb');

% --- 4. EXTRACT FEATURES (THE NEW, SIMPLER WAY) ---

% Set your batch size
batchSize = 64; 

fprintf('Starting feature extraction...\n');
disp('MATLAB will process this in batches automatically.');
disp('This is the slowest part. It may take a long time.');
startTime = tic;

% This single command does everything:
% 1. Passes the ENTIRE datastore 'auds' to the network.
% 2. Tells 'activations' to process it in batches of 64.
% 3. Automatically handles the last (smaller) batch.
% 4. Returns ONE big matrix with all the features.
%
% 👇👇👇 THIS IS THE NEW, CORRECTED COMMAND 👇👇👇
allFeatures = activations(net, auds, featureLayer, ...
    'MiniBatchSize', batchSize, ...
    'OutputAs', 'rows');

elapsedTime = toc(startTime);
fprintf('Finished processing all %d images in %.2f seconds.\n', numImages, elapsedTime);

% --- 5. SAVE YOUR "INTELLIGENT DATABASE" ---
fprintf('Saving feature database to %s...\n', outputFeatureFile);
% We save 'allFeatures' (from Step 4) and 'allFilePaths' (from Step 3)
% Using -v7.3 is important for files larger than 2GB
save(outputFeatureFile, 'allFeatures', 'allFilePaths', '-v7.3');

totalTime = toc(startTime);
fprintf('--------------------------------------------------\n');
fprintf('Feature extraction complete!\n');
fprintf('Your "Intelligent Database" is saved.\n');
fprintf('Total time: %.2f seconds (%.2f minutes)\n', totalTime, totalTime/60);