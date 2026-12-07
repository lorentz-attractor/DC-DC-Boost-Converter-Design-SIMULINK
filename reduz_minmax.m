function [tr, yr] = reduz_minmax(t, y, lim, nb)
% Mantém, em cada um dos nb intervalos de lim, o mínimo e o máximo de y, na ordem em que
% ocorrem: a curva reduzida cobre a mesma faixa que a original, com até 2*nb pontos.
t = t(:);  y = squeeze(y);  y = y(:);
m = t >= lim(1) & t <= lim(2);  t = t(m);  y = y(m);
if numel(t) <= 2*nb, tr = t; yr = y; return; end
b = min(nb, floor((t - lim(1))/diff(lim)*nb) + 1);
ini = [1; find(diff(b)) + 1];  fim = [ini(2:end) - 1; numel(b)];
tr = zeros(2*numel(ini), 1);  yr = tr;
for k = 1:numel(ini)
    s = ini(k):fim(k);
    [~, a] = min(y(s));  [~, z] = max(y(s));
    q = s(sort([a z]));
    tr(2*k-1:2*k) = t(q);  yr(2*k-1:2*k) = y(q);
end
end
