function report = validateBuild(flow)
%validateBuild - Require the generated Libero project to target MPF300TS
%   REPORT = validateBuild(FLOW) checks saved generated project identities
%   for an imported or matlab flow. This is not a timing-closure check.
%
%   See also fillab.program, fillab.verify

arguments
    flow {mustBeTextScalar, mustBeMember(flow,{'imported','matlab'})}
end
folder = flowDirectory(flow);
projects = dir(fullfile(folder,'**','*.prjx'));
if isempty(projects)
    error('fillab:MissingProject','No generated Libero project is available to validate.');
end
for index = 1:numel(projects)
    file = insideBuild(fullfile(projects(index).folder,projects(index).name));
    text = fileread(file);
    die = regexp(text,'KEY HDL_DIE "([^"]+)"','tokens','once');
    package = regexp(text,'KEY HDL_PACKAGE "([^"]+)"','tokens','once');
    if isempty(die) || isempty(package) || ...
            ~ismember(die{1},{'PA5M300TS','MPF300TS'}) || ...
            ~strcmp(package{1},'FCG1152')
        error('fillab:DeviceMismatch', ...
            'The generated project is not MPF300TS/FCG1152. No hardware action was started.');
    end
end
report = struct('Projects',numel(projects),'Die',"MPF300TS",'Package',"FCG1152");
fprintf('Generated project identity verified: MPF300TS / FCG1152.\n');
end
