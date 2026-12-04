function openWizard(options)
%openWizard - Open the documented FIL Wizard without building or programming
%   openWizard() opens the Wizard for a locally acquired HDL design.
%
%   openWizard(Configuration=FILE) also reopens a Wizard configuration
%   inside build. Selecting Build is separate from Load or simulation.
%
%   See also filWizard, fillab.prepareExample

arguments
    options.Configuration {mustBeTextScalar} = ''
end
fillab.preflight(RequireBuild=true);
if strlength(string(options.Configuration)) == 0
    filWizard;
else
    file = insideBuild(options.Configuration);
    if ~isfile(file)
        error('fillab:MissingConfiguration','The saved Wizard configuration is missing.');
    end
    filWizard(file);
end
fprintf('Wizard opened. Build only; do not Load or run generated programming helpers.\n');
end
