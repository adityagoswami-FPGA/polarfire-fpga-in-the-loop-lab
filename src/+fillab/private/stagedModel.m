function [model, wasLoaded] = stagedModel()
%stagedModel - Load only the acquired PID model and check its saved identity

cfg = fillab.config();
file = insideBuild(fullfile(cfg.Example,'fil_pid.slx'));
if ~isfile(file)
    error('fillab:MissingExample','Run fillab.prepareExample first.');
end
model = 'fil_pid';
wasLoaded = bdIsLoaded(model);
if wasLoaded && ~strcmpi(get_param(model,'FileName'),file)
    error('fillab:ModelConflict','A different fil_pid model is loaded; it was not changed.');
end
load_system(file);
if ~strcmpi(get_param(model,'FileName'),file)
    error('fillab:ModelConflict','The loaded PID filename is not the acquired file.');
end
if get_param(Simulink.ID.getFullName([model ':92']),'BlockType') ~= "SubSystem"
    error('fillab:ExampleLayout', ...
        'This workflow requires the shipped Controller subsystem; review a changed example layout.');
end
end
