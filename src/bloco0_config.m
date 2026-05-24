% bloco0_config.m — Configuração de caminhos e Dynare
% Recebe do workspace: proj_dir, src_dir

build_dir   = fullfile(proj_dir, 'output', 'dynare_build');
fig_dir     = fullfile(proj_dir, 'output', 'figures');
results_dir = fullfile(proj_dir, 'output', 'results');
logs_dir    = fullfile(proj_dir, 'output', 'logs');

if exist(build_dir, 'dir'), rmdir(build_dir, 's'); end
mkdir(build_dir);
if ~exist(fig_dir,     'dir'), mkdir(fig_dir);     end
if ~exist(results_dir, 'dir'), mkdir(results_dir); end
if ~exist(logs_dir,    'dir'), mkdir(logs_dir);    end

copyfile(fullfile(src_dir, 'model3_habits.mod'), build_dir);
cd(build_dir);

dynare_path = 'C:\dynare\7.0\matlab';
if ~any(strcmp(strsplit(path, pathsep), dynare_path))
    addpath(dynare_path);
    fprintf('Dynare adicionado ao path: %s\n', dynare_path);
end

fprintf('==========================================================\n');
fprintf('  Análise: Formação de Hábitos em Modelos DSGE (Cap. 3)\n');
fprintf('==========================================================\n\n');
