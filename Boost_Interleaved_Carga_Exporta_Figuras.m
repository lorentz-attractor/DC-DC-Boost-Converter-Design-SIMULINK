function Boost_Interleaved_Carga_Exporta_Figuras(pasta, r)
% BOOST_INTERLEAVED_CARGA_EXPORTA_FIGURAS Simula os degraus de carga nos modelos chaveados
% com PI e com backstepping (Boost_Interleaved_Carga, cargas de 60 e 120 Ohm) e exporta a
% figura do cap. 5 do TCC (PDF vetorial) para a pasta indicada: a tensão no barramento dos
% dois controladores em cada degrau e as correntes de fase com o PI no degrau para a
% carga mais leve, em que a condução fica descontínua.
%   Boost_Interleaved_Carga_Exporta_Figuras(pasta)
%   Boost_Interleaved_Carga_Exporta_Figuras(pasta, r)   reaproveita o resultado r de Boost_Interleaved_Carga
%
% Estilo das figuras do TCC (legível impresso em tons de cinza), como carga_degraus_medio:
% PI azul contínuo, backstepping laranja traço-ponto, faixa de ±1 % em cinza pontilhado,
% fonte de 9 pt no tamanho final (15,2 cm = 0,95\linewidth). As curvas são reduzidas ao
% mínimo e ao máximo de cada intervalo de tempo da janela (reduz_minmax).

if ~exist(pasta, 'dir'), mkdir(pasta); end
if nargin < 2, r = Boost_Interleaved_Carga; end
Vref = 280;  R = 30;  T_carga = 0.02;  faixa = 0.01;      % como em Boost_Interleaved_Carga
R_novos = unique([r.Rn], 'stable');
janela  = T_carga*1e3 + [-0.5 12];                         % como em carga_degraus_medio (ms)
nb = 2500;                                                  % intervalos da redução mínimo/máximo

f1 = figure('Theme','light', 'Color','w', 'Units','centimeters', 'Position', [2 2 15.2 10.7]);
set(f1, 'DefaultAxesFontSize', 9, 'DefaultTextFontSize', 9, ...
    'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultAxesTitleFontSizeMultiplier', 1, ...
    'DefaultAxesTitleFontWeight', 'normal', 'DefaultAxesLineWidth', 0.5, ...
    'DefaultAxesXGrid', 'on', 'DefaultAxesYGrid', 'on', 'DefaultAxesBox', 'on', ...
    'DefaultAxesNextPlot', 'add', 'DefaultLineLineWidth', 1.2, ...
    'DefaultLegendFontSize', 8, 'DefaultLegendAutoUpdate', 'off');
cor = [0 0.4470 0.7410; 0.8500 0.3250 0.0980];  estilo = {'-', '-.'};   % PI, backstepping
n = numel(R_novos);
tiledlayout(f1, n + 1, 1, 'TileSpacing','compact', 'Padding','compact');
for k = 1:n
    nexttile;
    rk = r([r.Rn] == R_novos(k));
    h = gobjects(numel(rk), 1);
    for m = numel(rk):-1:1                                 % o PI por cima do backstepping
        [tr, yr] = reduz_minmax(rk(m).t, rk(m).vC, janela/1e3, nb);
        h(m) = plot(tr*1e3, yr, estilo{m}, 'Color', cor(m,:));
    end
    yline(Vref*(1 + [-1 1]*faixa), ':', 'Color', [0.45 0.45 0.45], 'LineWidth', 0.9, 'HandleVisibility','off');
    xlim(janela);  ylim(Vref + [-60 60]);
    ylabel('v_C (V)');  title(sprintf('Carga: %g \\Omega \\rightarrow %g \\Omega', R, R_novos(k)));
    if k == 1, legend(h, 'PI', 'Backstepping', 'Location','northeast'); end
end
% Correntes de fase com o PI no último degrau
pik = r(strcmp({r.nome}, 'PI') & [r.Rn] == R_novos(end));
nexttile;
% As duas correntes formam a mesma faixa de ondulação: uma só entrada na legenda
[tr, yr] = reduz_minmax(pik.t, pik.i1, janela/1e3, nb);
hc = plot(tr*1e3, yr, 'Color', cor(1,:), 'LineWidth', 0.5);
[tr, yr] = reduz_minmax(pik.t, pik.i2, janela/1e3, nb);
plot(tr*1e3, yr, 'Color', cor(1,:), 'LineWidth', 0.5);
xlim(janela);  ylim([0 7]);
ylabel('i_L (A)');  xlabel('t (ms)');
title(sprintf('Correntes de fase com o PI: %g \\Omega \\rightarrow %g \\Omega', R, R_novos(end)));
legend(hc, 'i_{L1} e i_{L2}', 'Location','northeast');
exporta_pdf(f1, fullfile(pasta, 'carga_degraus_chaveado.pdf'));
close(f1);
fprintf('Figura salva na pasta %s.\n', pasta);
end
