clc; clear; close all;

% Cargar imagen
imagen = imread('imagen_p1.jpg');
gray = rgb2gray(imagen);

%% Transformada de Fourier para realzar frecuencias altas (números)
F = fft2(double(gray)); % Transformada de Fourier
Fshift = fftshift(F); % Centrar el espectro

% Crear un filtro pasaaltos direccional para realzar segmentos horizontales
[m, n] = size(Fshift);
[x, y] = meshgrid(1:n, 1:m);
D0 = 15; % Radio del filtro (ajusta este valor para controlar la fuerza del filtro)

% Filtro para segmentos horizontales (más fuerte)
H_horizontal = 1 - exp(-((y-m/2).^2) / (2*(D0/2)^2)); % Filtro más estrecho para horizontales

% Filtro para segmentos verticales (menos fuerte)
H_vertical = 1 - exp(-((x-n/2).^2) / (2*D0^2)); % Filtro más ancho para verticales

% Combinar ambos filtros (énfasis en horizontales)
H = H_horizontal + 0.5 * H_vertical; % Dar más peso a los horizontales
H = H / max(H(:)); % Normalizar el filtro

% Aplicar el filtro
F_filtered = Fshift .* H; % Multiplicar el espectro por el filtro
fourier_result = uint8(abs(ifft2(ifftshift(F_filtered)))); % Transformada inversa

%% Invertir la lógica para resaltar los números (negros)
img_invertida = imcomplement(fourier_result); % Invertir la imagen

%% Binarización
bw = imbinarize(img_invertida, 'adaptive', 'ForegroundPolarity', 'dark', 'Sensitivity', 0.4); % Binarización

%% Aplicar filtro de mediana para eliminar píxeles negros no deseados
bw_filtrada = medfilt2(bw, [30 30]); % Filtro de mediana con ventana 30x30
bw_filtrada2 = medfilt2(bw_filtrada, [28 28]);

%% Operaciones morfológicas para mejorar los números
se = strel('disk', 1); % Elemento estructurante de disco con radio 1

bw_dilatada = imdilate(bw_filtrada2, se);
bw_dilatada1 = imdilate(bw_dilatada, se);
bw_dilatada2 = imdilate(bw_dilatada1, se);
bw_dilatada3 = imdilate(bw_dilatada2, se);
bw_dilatada4 = imdilate(bw_dilatada3, se);

bw_erosionada = imerode(bw_dilatada4, se);

bw_dilatada5 = imdilate(bw_erosionada, se);
bw_dilatada6 = imdilate(bw_dilatada5, se);
bw_dilatada7 = imdilate(bw_dilatada6, se);
bw_dilatada8 = imdilate(bw_dilatada7, se);
bw_dilatada9 = imdilate(bw_dilatada8, se);

%% OCR
results = ocr(bw_dilatada9, 'CharacterSet', '0123456789.,-'); % Aplicar OCR

% Mostrar resultados
figure;
subplot(2,2,1), imshow(imagen), title('Imagen Original');
subplot(2,2,2), imshow(fourier_result), title('Transformada');
subplot(2,2,3), imshow(bw), title('binaria');
subplot(2,2,4), imshow(bw_dilatada9), title('Binarizada Filtrada y Dilatada');

% Mostrar texto reconocido
disp('Texto reconocido:');
disp(strtrim(results.Text));

% Guardar resultados en un archivo txt
fid = fopen('resultado_ocr.txt', 'w');
fprintf(fid, '%s', strtrim(results.Text));
fclose(fid);
disp('Resultados guardados en resultado_ocr.txt');