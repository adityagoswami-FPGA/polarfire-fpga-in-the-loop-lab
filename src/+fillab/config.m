function cfg = config()
%CONFIG - Resolve repository paths and local FIL configuration
%   CFG = CONFIG() returns paths and environment-based board settings.
%   This function does not register tools, install packages, or use hardware.
%
%   See also fillab.preflight, fillab.buildMatlab

cfg.Root = fileparts(fileparts(fileparts(mfilename('fullpath'))));
cfg.Build = fullfile(cfg.Root, 'build');
cfg.Example = fullfile(cfg.Build, 'example');
cfg.BoardName = "Microsemi PolarFire Evaluation Kit";
cfg.BoardIP = "192.168.0.2";
cfg.BoardMAC = "00-0A-35-02-21-8A";
cfg.ExpectedDie = "MPF300TS";
cfg.LiberoExe = string(getenv('FIL_LIBERO_EXE'));
if strlength(cfg.LiberoExe) == 0
    drives = unique([string(getenv('SystemDrive')), "C:", "D:"]);
    for drive = drives
        candidate = fullfile(drive + filesep, 'Microchip', ...
            'Libero_SoC_2025.1', 'Libero_SoC', 'Designer', 'bin', 'libero.exe');
        if isfile(candidate)
            cfg.LiberoExe = candidate;
            break
        end
    end
end
if strlength(string(getenv('FIL_BOARD_NAME'))) > 0
    cfg.BoardName = string(getenv('FIL_BOARD_NAME'));
end
if strlength(string(getenv('FIL_BOARD_IP'))) > 0
    cfg.BoardIP = string(getenv('FIL_BOARD_IP'));
end
if strlength(string(getenv('FIL_BOARD_MAC'))) > 0
    cfg.BoardMAC = string(getenv('FIL_BOARD_MAC'));
end
end
