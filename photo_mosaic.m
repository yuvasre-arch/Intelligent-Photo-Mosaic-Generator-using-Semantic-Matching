% --- Settings ---
tileFolder = 'C:\Users\dauru\OneDrive\Documents\MATLAB\photo_mosaic\archive'; % Folder with your raw images
outputFolder = 'C:\Users\dauru\OneDrive\Documents\MATLAB\photo_mosaic\tile_database';   % New folder for standardized tiles
tileSize = [100 100]; % Define your standard tile size (e.g., 100x100)

% Create the output folder if it doesn't exist
if ~exist(outputFolder, 'dir')
   mkdir(outputFolder);
end

% Create an imageDatastore to read all your images
imds = imageDatastore(tileFolder, 'IncludeSubfolders', true);

% Loop through all images
while hasdata(imds)
    [img, fileInfo] = read(imds);
    [~, fname, ext] = fileparts(fileInfo.Filename);
    
    % Resize the image
    imgResized = imresize(img, tileSize);
    
    % Save the new standardized tile
    newFilename = fullfile(outputFolder, [fname, ext]);
    imwrite(imgResized, newFilename);
end

disp('Tile pre-processing complete!');