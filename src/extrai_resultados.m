function res = extrai_resultados(oo, M)
% Extrai estado estacionário, IRFs e desvios padrão do Dynare para struct.

vars  = cellstr(M.endo_names);
nv    = length(vars);
n_var = size(oo.var, 1);

ss = struct();
for i = 1:nv
    ss.(vars{i}) = oo.dr.ys(i);
end

irfs = struct();
for i = 1:nv
    field = [vars{i} '_e'];
    if isfield(oo.irfs, field)
        irfs.(vars{i}) = oo.irfs.(field)';
    end
end

% Usa find+strcmp para não estourar índice nas variáveis auxiliares do Dynare
std_dev = struct();
for i = 1:nv
    idx = find(strcmp(vars, vars{i}), 1);
    if ~isempty(idx) && idx <= n_var
        std_dev.(vars{i}) = sqrt(oo.var(idx, idx)) * 100;
    end
end

res = struct('steady_state', ss, 'irfs', irfs, 'std_dev_pct', std_dev);
end
