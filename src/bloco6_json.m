% bloco6_json.m — Exportar resultados como JSON
% Recebe do workspace: oo_phi0, M_phi0, oo_phi08, M_phi08, results_dir

fprintf('--- BLOCO 6: Exportando JSON ---\n\n');

modelos        = struct();
modelos.phi_0  = extrai_resultados(oo_phi0,  M_phi0);
modelos.phi_08 = extrai_resultados(oo_phi08, M_phi08);

json_str = jsonencode(modelos, 'PrettyPrint', true);
fid = fopen(fullfile(results_dir, 'resultados.json'), 'w');
fprintf(fid, '%s', json_str);
fclose(fid);
fprintf('  JSON salvo em output/results/resultados.json\n\n');

fprintf('==========================================================\n');
fprintf('  Script concluído com sucesso!\n');
fprintf('==========================================================\n');
