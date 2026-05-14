function make_image_and_golden()
%MAKE_IMAGE_AND_GOLDEN
% Generate a 5x5 grayscale test image and a Sobel golden reference.
% Output files:
%   image_in.mem
%   image_golden.mem
%   image_in.png
%   image_golden.png
%   golden.mat
%
% The golden frame is stored in a 5x5 layout (same stride as input),
% with the valid 3x3 Sobel output placed in the top-left 3x3 region
% and the remaining border positions set to 0.

N = 5;
pattern = "square";  % "square" or "gradient"

switch lower(pattern)
    case "square"
        img = zeros(N, N, 'uint8');
        img(2:4, 2:4) = 255;
    case "gradient"
        img = uint8(zeros(N, N));
        for y = 1:N
            for x = 1:N
                img(y, x) = uint8((y-1)*32 + (x-1)*16);
            end
        end
    otherwise
        error('Unknown pattern: %s', pattern);
end

Kx = [-1 0 1; -2 0 2; -1 0 1];
Ky = [-1 -2 -1; 0 0 0; 1 2 1];

gx = conv2(double(img), Kx, 'valid');
gy = conv2(double(img), Ky, 'valid');

gold_valid = abs(gx) + abs(gy);
gold_valid = round(gold_valid);

% Put the valid 3x3 result into a 5x5 frame, top-left corner.
gold_frame = zeros(N, N, 'uint32');
gold_frame(1:3, 1:3) = uint32(gold_valid);

write_mem_u32('image_in.mem', uint32(img));
write_mem_u32('image_golden.mem', gold_frame);

imwrite(uint8(img), 'image_in.png');
imwrite(uint8(min(double(gold_frame), 255)), 'image_golden.png');
save('golden.mat', 'img', 'gx', 'gy', 'gold_valid', 'gold_frame');

fprintf('Generated image_in.mem and image_golden.mem.\n');
fprintf('Pattern: %s\n', pattern);
fprintf('Valid Sobel output (3x3):\n');
disp(gold_valid);
fprintf('Golden frame (5x5):\n');
disp(gold_frame);
end

function write_mem_u32(filename, mat_u32)
fid = fopen(filename, 'w');
if fid < 0
    error('Cannot open %s for writing', filename);
end
mat_u32 = uint32(mat_u32);
for r = 1:size(mat_u32,1)
    for c = 1:size(mat_u32,2)
        fprintf(fid, '%08X\n', mat_u32(r,c));
    end
end
fclose(fid);
end
