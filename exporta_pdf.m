function exporta_pdf(f, arquivo)
% PDF vetorial. Na exportação vetorial, textos TeX com índices (_ ou ^) saem menores; o
% prefixo \fontsize{n} mantém o tamanho (como salva_tcc.m do TCC)
for t = findall(f, 'Type', 'text')'
    t.String = fixa_tamanho(t.String, t.Interpreter, t.FontSize);
end
for L = findall(f, 'Type', 'legend')'
    L.String = fixa_tamanho(L.String, L.Interpreter, L.FontSize);
end
exportgraphics(f, arquivo, 'ContentType', 'vector', 'BackgroundColor', 'white');
end

function s = fixa_tamanho(s, interp, tam)
if ~strcmp(interp, 'tex'), return; end
prefixo = sprintf('\\fontsize{%d}', round(tam));
precisa = @(x) ischar(x) && ~isempty(regexp(x, '[_^]', 'once')) && ~startsWith(x, '\fontsize');
if ischar(s)
    if precisa(s), s = [prefixo s]; end
else
    for k = 1:numel(s)
        if precisa(s{k}), s{k} = [prefixo s{k}]; end
    end
end
end
