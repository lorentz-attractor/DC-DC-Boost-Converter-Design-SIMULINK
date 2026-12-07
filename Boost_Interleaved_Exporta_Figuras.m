function Boost_Interleaved_Exporta_Figuras(pasta)
% BOOST_INTERLEAVED_EXPORTA_FIGURAS Simula os modelos chaveados com PI e com backstepping
% e exporta as figuras dos degraus de ±100 V (T_deg1 a T_sim; PDF vetorial) para a pasta
% indicada, além de imprimir as métricas de cada trecho. Os modelos são fechados sem salvar.
%   Boost_Interleaved_Exporta_Figuras(pasta)
%
% Métricas: vC passa por uma média móvel de um período de chaveamento antes do critério
% de 2 % de cada degrau (o mesmo dos modelos médios do TCC).
%
% Estilo das figuras do TCC (legível impresso em tons de cinza): cor do controlador (PI azul,
% backstepping laranja), referência e D em preto pontilhado; no detalhe, i_L1 contínua, i_L2
% tracejada e d em traço-ponto;
% fonte de 9 pt no tamanho final (14,4 cm = 0,9\linewidth). PDF vetorial: na janela inteira,
% cada curva é reduzida ao mínimo e ao máximo de cada intervalo de tempo (reduz_minmax), o
% que preserva a faixa de ondulação com poucos pontos; os detalhes de quatro períodos usam
% todos os pontos.

if ~exist(pasta, 'dir'), mkdir(pasta); end
cor_pi = [0 0.4470 0.7410];  cor_bs = [0.8500 0.3250 0.0980];
casos = {'Boost_Interleaved_TCC_PI', 'Boost_Interleaved_PI_Parameters', 'pi_degraus_chaveado.pdf', 'PI', cor_pi; ...
         'Boost_Interleaved_TCC_BS', 'Boost_Interleaved_BS_Parameters', 'bs_degraus_chaveado.pdf', 'Backstepping', cor_bs};
ref_ = {':', 'Color', 'k', 'LineWidth', 1.0};
nb = 2500;                                   % intervalos da redução mínimo/máximo
for k = 1:size(casos,1)
    [mdl, par, arq, nome, cor] = casos{k,:};
    evalin('base', [par ';']);                   % os modelos leem os parâmetros do workspace base
    p = evalin('base', 'struct(''Ts'',Ts, ''Vref'',Vref, ''A1'',A1, ''A2'',A2, ''VC_ini'',VC_ini, ''D0'',D0, ''T_deg1'',T_deg1, ''T_deg2'',T_deg2, ''T_sim'',T_sim)');
    load_system(mdl);
    out = sim(mdl, 'ReturnWorkspaceOutputs', 'on');
    close_system(mdl, 0);
    vC = out.vC_sim;  i1 = out.iL1_sim;  i2 = out.iL2_sim;  d = out.d1_sim;  ref = out.vref_sim;

    %% Métricas por trecho, sobre a média móvel de um período
    tg = (0:p.Ts/200:p.T_sim)';
    [tu, iu] = unique(vC.Time);  y = squeeze(vC.Data);
    ym = movmean(interp1(tu, y(iu), tg), 200);
    r1 = p.Vref + p.A1;  r2 = r1 - p.A2;
    J = {0, p.T_deg1, p.Vref, p.VC_ini, 'Partida'; p.T_deg1, p.T_deg2, r1, p.Vref, 'Subida'; ...
         p.T_deg2, p.T_sim, r2, r1, 'Descida'};
    fprintf('%s chaveado:\n', nome);
    for w = 1:3
        m = tg >= J{w,1} + p.Ts & tg <= J{w,2};  tj = tg(m) - J{w,1};  yj = ym(m);  dA = J{w,3} - J{w,4};
        Mp = max([0; sign(dA)*(yj - J{w,3})])/abs(dA)*100;
        f = find(abs(yj - J{w,3}) > 0.02*abs(dA), 1, 'last');
        if isempty(f), ts = 0; elseif f == numel(yj), ts = NaN; else, ts = tj(f+1)*1e3; end
        fprintf('  %-8s: Mp = %.2f %% | ts(2%%) = %.2f ms\n', J{w,5}, Mp, ts);
    end

    %% Figura: vC, correntes de fase e ciclo de trabalho na janela dos degraus
    % e, na última linha, o detalhe de quatro períodos em regime, em r1 (antes da descida)
    % e em r2 (no fim da simulação), com as correntes de fase e o ciclo de trabalho.
    fig = figura_tcc(14.4, 18.3);
    tl = tiledlayout(fig, 4, 2, 'TileSpacing','compact', 'Padding','compact');
    ax = gobjects(3,1);
    lim = [p.T_deg1 p.T_sim];
    ax(1) = nexttile(tl, [1 2]);
    [tr, yr] = reduz_minmax(vC.Time, y, lim, nb);  plot(tr*1e3, yr, 'Color', cor);
    [tr, yr] = reduz_minmax(ref.Time, ref.Data, lim, nb);  plot(tr*1e3, yr, ref_{:});
    ylabel('v_C (V)'); legend('Modelo chaveado', 'Referência', 'Location','southeast');
    ax(2) = nexttile(tl, [1 2]);
    % Na janela inteira, as duas correntes formam a mesma faixa de ondulação: uma só entrada
    % na legenda; o detalhe da última linha separa as fases
    [tr, yr] = reduz_minmax(i1.Time, i1.Data, lim, nb);
    h2 = plot(tr*1e3, yr, 'Color', cor, 'LineWidth', 0.5);
    [tr, yr] = reduz_minmax(i2.Time, i2.Data, lim, nb);
    plot(tr*1e3, yr, 'Color', cor, 'LineWidth', 0.5);
    ylabel('i_L (A)'); legend(h2, 'i_{L1} e i_{L2}', 'Location','southeast');
    ax(3) = nexttile(tl, [1 2]);
    [tr, yr] = reduz_minmax(d.Time, d.Data, lim, nb);
    plot(tr*1e3, yr, 'Color', cor);  yline(p.D0, ref_{:});
    ylabel('d'); xlabel('t (ms)');
    linkaxes(ax, 'x'); xlim(ax(1), [p.T_deg1 p.T_sim]*1e3);
    ylim(ax(1), [r2 - 20, r1 + 20]);
    jan = {p.T_deg2 - 0.25e-3, r1; p.T_sim - 0.25e-3, r2};     % início da janela e tensão
    for w = 1:2
        t0 = jan{w,1};  tf = t0 + 4*p.Ts;
        az = nexttile(tl);
        m1 = i1.Time >= t0 & i1.Time <= tf;  m2 = i2.Time >= t0 & i2.Time <= tf;  md = d.Time >= t0 & d.Time <= tf;
        yyaxis(az, 'left');
        plot(az, i1.Time(m1)*1e3, squeeze(i1.Data(m1)), '-', 'Color', cor); hold(az, 'on');
        plot(az, i2.Time(m2)*1e3, squeeze(i2.Data(m2)), '--', 'Color', 0.55*cor); hold(az, 'off');
        ylabel(az, 'i_L (A)');
        yyaxis(az, 'right');
        dd = squeeze(d.Data(md));
        plot(az, d.Time(md)*1e3, dd, 'k-.', 'LineWidth', 0.9);
        ylim(az, mean(dd) + [-0.06 0.06]);                    % mesma escala nos dois controladores
        ylabel(az, 'd');
        az.YAxis(1).Color = [0.15 0.15 0.15];  az.YAxis(2).Color = [0.15 0.15 0.15];
        grid(az, 'on'); xlim(az, [t0 tf]*1e3); xlabel(az, 't (ms)');
        title(az, sprintf('Detalhe em %d V', round(jan{w,2})));
        if w == 2, lg = legend(az, 'i_{L1}', 'i_{L2}', 'd', 'Orientation','horizontal'); lg.Layout.Tile = 'south'; end
    end
    exporta_pdf(fig, fullfile(pasta, arq));
    close(fig);
end
fprintf('Figuras salvas na pasta %s.\n', pasta);
end

function f = figura_tcc(largura, altura)
% Figura no tamanho final do PDF do TCC (cm), com fonte de 9 pt (como figura_tcc.m do TCC)
f = figure('Theme','light', 'Color','w', 'Units','centimeters', 'Position', [2 2 largura altura]);
set(f, 'DefaultAxesFontSize', 9, 'DefaultTextFontSize', 9, ...
    'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultAxesTitleFontSizeMultiplier', 1, ...
    'DefaultAxesTitleFontWeight', 'normal', 'DefaultAxesLineWidth', 0.5, ...
    'DefaultAxesXGrid', 'on', 'DefaultAxesYGrid', 'on', 'DefaultAxesBox', 'on', ...
    'DefaultAxesNextPlot', 'add', 'DefaultLineLineWidth', 1.0, ...
    'DefaultLegendFontSize', 8, 'DefaultLegendAutoUpdate', 'off');
end
