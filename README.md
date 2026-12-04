# PolarFire FPGA-in-the-Loop Lab

A source-only, personal engineering lab for four MATLAB/Simulink FPGA-in-the-loop (FIL) workflows targeting the PolarFire Evaluation Kit. The intended toolchain is **MATLAB R2026b Update 1 + Libero SoC 2025.1**. The repository separates example acquisition, reference capture, generation, explicit programming, and hardware verification.

MathWorks example assets are acquired locally through official `openExample` into ignored `build/`. No original vendor VHDL, models, licensed IP implementations, corporate documentation, or original run scripts are copied into the tracked source tree.

## Status and Evidence

**Historical hardware-test results are preserved below.** No full R2026b Update 1 / Libero 2025.1 rebuild or new board run was performed during publication. The Microchip FPGA and MinGW compiler support packages are now registered, and the MinGW compiler binary is present. The current MATLAB session has not selected a C++ compiler, so build preflight remains blocked until compiler configuration is refreshed.

Preparation checks on December 4, 2026: **21/21 software unit tests passed** using R2026b Update 1, with **zero Code Analyzer findings**. Clean official-example acquisition and capture of **60,001 aligned fixed-point reference samples** passed. The MATLAB project loaded successfully, and a running-tool probe confirmed **Libero 2025.1.0.14**. Missing build prerequisites were verified to stop before build or hardware actions. These are not hardware-validation results.

Historical evidence from **R2026a Update 2 / Libero 2024.1**, not validation of this repository or the new toolchain:

| Workflow | Historical observation | Boundary |
| --- | --- | --- |
| 2 | First 2,000 of 60,001 reference samples: zero LSB mismatches | Contiguous prefix only, not the complete 60,001-sample sequence |
| 4 | Displayed zero difference over 2,000 samples against its own PID reference | Not proof of LSB identity with the shipped Simulink PID |

Historical screenshots are excluded pending rights/privacy review. Raw logs, device serial numbers (DSNs), licensed IP, internal whitepapers, and corporate slides are not included. This is not a certified controller, a motor-hardware demonstration, a claim of 60,000-sample coverage, or evidence of new-toolchain post-route timing closure.

## Workflows

```mermaid
flowchart LR
    A[Official openExample acquisition] --> B[Ignored build/example assets]
    B --> H[Example HDL]
    H --> W[FIL Wizard: manual review and Build only]
    W --> F1[1: Simulink host / build/flow1]
    W --> F2[2: System object / build/flow2]
    B --> C[Acquired Simulink Controller]
    C --> G[HDL Workflow Advisor]
    G --> F3[3: Simulink host / build/flow3]
    P[Authored MATLAB PID] --> X[Fixed-point conversion and HDL]
    X --> F4[4: Native MATLAB FIL / build/flow4]
    F2 --> Q[Separate explicit programming]
    F4 --> Q
    Q --> R[Confirmed fresh DUT state]
    R --> V[Ethernet replay and strict comparison]
```

1. **Official example HDL to Wizard / Simulink host.** Select the locally acquired example HDL and generate a FIL Simulink block/model under `build/flow1`.
2. **Official example HDL to Wizard / System object.** Select the same HDL and generate `Controller_fil` under `build/flow2`; replay captured fixed-point reference inputs with the repository verifier.
3. **Acquired Simulink Controller to Workflow Advisor.** `fillab.buildSimulink()` targets `fil_pid/Controller`, generates VHDL, and requests a FIL build under `build/flow3` with device programming disabled. It does not run the generated host model.
4. **Authored MATLAB PID to fixed-point HDL / native FIL.** `fillab.buildMatlab()` generates fixed-point code and HDL only. `BuildFIL=true` additionally requests native MATLAB FIL generation, producing `pid_controller_fixpt_fil`; automatic FIL simulation remains disabled.

## Prerequisites

- MATLAB **R2026b Update 1**, with Simulink, HDL Coder, HDL Verifier, and Fixed-Point Designer as required by these workflows.
- **Libero SoC 2025.1**, a suitable local license, and the stable R2026b **HDL Coder Support Package for Microchip FPGA and SoC Devices**.
- A MATLAB-supported C++ compiler selected for the active MATLAB installation.
- Standard board selection: **`Microsemi PolarFire Evaluation Kit`**, expecting **MPF300TS / FCG1152**. If the installed stable board catalog uses a different name, explicitly configure `FIL_BOARD_NAME` to its verified entry.
- Board power, Ethernet connectivity for FIL sample transport, and a supported programmer/JTAG connection for configuration. Ethernet data streaming and JTAG programming are distinct paths; neither substitutes for the other.

`fillab.config()` accepts `FIL_LIBERO_EXE`, `FIL_BOARD_NAME`, `FIL_BOARD_IP`, and `FIL_BOARD_MAC`. Defaults are board IP `192.168.0.2` and MAC `00-0A-35-02-21-8A`; confirm they match the intended board. Keep machine-specific settings outside tracked files.

After installing MinGW, restart MATLAB if necessary and select the compiler with `mex -setup C++` before a new build. Support-package registration alone is not proof that the running MATLAB session has configured its compiler.

No helper installs software or automatically changes NIC settings, credentials, or persistent system configuration. Any required host network setup is a separate, manually reviewed responsibility.

The old prerelease support-package **MPF300T versus MPF300TS** targeting issue is historical. It is not evidence that the new stable package has the same bug or that a license upgrade is required. Before programming, inspect the **operative generated Libero project**, confirm MPF300TS / FCG1152, and review implementation, clock constraints, and setup/hold timing reports. A wrapper completion message is not timing closure.

## Repository Layout

```text
.
|-- README.md
|-- matlab.toml                 # Project paths and ignored Simulink outputs
|-- .gitignore / .gitattributes
|-- libero/
|   `-- probe_version.tcl       # Running-tool version receipt
|-- src/
|   |-- pid_controller.m        # Authored mathematical PID
|   |-- pid_controller_tb.m
|   `-- +fillab/                # Configuration, acquisition, build, safety gates
|-- tests/                      # Software-only PID, comparison, and safety tests
`-- build/                      # Ignored; created/acquired/generated locally
    |-- toolchain/              # Libero version receipt
    |-- example/                # Official acquired assets
    |-- flow2_golden.mat
    |-- flow1/ ... flow4/        # Independent workflow outputs
    `-- cache/ and codegen/     # Project-managed Simulink outputs
```

## Future-Use Commands

The following commands describe the intended workflow. They do **not** record actions already completed. Use MATLAB with this repository as the current folder:

```matlab
project = openProject(pwd);
report = fillab.preflight();
```

`preflight()` is read-only: it reports release/version, available product licenses, support-package presence, selected compiler, and a matching Libero receipt. It does not launch Libero, install packages, or access hardware. Its readiness check is not an Update 1 or exact board-catalog certification; independently confirm those versions and the selected board entry.

Probe the actual running Libero version, not its generic Windows executable metadata. In PowerShell at the repository root, with `FIL_LIBERO_EXE` set locally to the intended executable:

```powershell
& $env:FIL_LIBERO_EXE "SCRIPT:libero/probe_version.tcl"
```

This writes `build/toolchain/libero_version.txt`. Rerun `fillab.preflight()` afterward; `fillab.preflight(RequireBuild=true)` rejects missing FIL prerequisites. Regenerate the receipt if the executable changes.

### Acquire and Capture

```matlab
modelFile = fillab.prepareExample();
goldenFile = fillab.captureGolden();
```

The official R2026b PID example ID is `hdlcoder/VerifyHDLImplementationOfPIDControllerUsingFPGAintheLoopExample`; acquisition uses `openExample` and checks for `fil_pid.slx`. This identifier differs from older HDL Verifier releases. If official packaging changes, use a verified `ExampleID` with `fillab.prepareExample(ExampleID="...")`. There is no fallback to an original working folder. The helper checks the model, not completeness of the supporting HDL; confirm the official HDL assets are available locally before Wizard selection.

Acquisition refuses an existing `build/example` or a conflicting loaded `fil_pid`. It marks the two reference signals for logging and saves only the acquired, ignored working copy; the PID arithmetic is unchanged. Reference capture simulates that Controller for 30 seconds with temporary logging overrides, checks input/output timestamp alignment, and retains signed fixed-point input **32/16** and output **32/28** word/fraction lengths. It saves the full aligned reference; this is not a hardware PASS. Capture again for the actual model/toolchain rather than reusing an old reference.

### Generate Without Programming

```matlab
fillab.openWizard();                 % Workflows 1 and 2: opens UI only
% Optionally reopen a reviewed configuration inside build/:
% fillab.openWizard(Configuration=fullfile(pwd,"build","flow2","reviewed.mat"));

simulinkOutput = fillab.buildSimulink();  % Workflow 3: FIL build, no programming
matlabOutput = fillab.buildMatlab();      % Workflow 4: fixed-point + HDL only
```

For workflows 1/2, manually review and approve the acquired HDL files, top-level Controller, clock/reset/enable mappings, numeric ports/types, board, and Ethernet configuration. Select the Simulink host output into `build/flow1`, or the System object output into `build/flow2` with class name `Controller_fil`. Use **Build only**, not **Load**. "Skip FPGA programming file generation" skips bitstream generation; it is not a programming safety switch.

For native workflow 4 FIL generation, choose this instead of the default HDL-only command on a fresh flow4 output tree:

```matlab
matlabOutput = fillab.buildMatlab(BuildFIL=true);
```

Build helpers refuse existing workflow output directories rather than silently replacing results. MATLAB HDL-only generation still requires HDL Coder, Fixed-Point Designer, and a configured compiler. Workflow 3 clears the active tasks, then enables only RTL generation and FIL building, with HDL cosimulation disabled. Its active FIL workflow contains no device-programming task; the similarly named IP-core workflow property must not be used here. Workflow 4 sets `SimulateFILTestBench=false`. Do not execute generated `gs_*` interface scripts, programming helpers, hardware testbenches, or original run scripts as part of a build-only step.

### Explicit Hardware Operations

Only after reviewing the generated device, implementation/timing reports, cabling, and intended board, explicitly program the selected System object route:

```matlab
fillab.program("imported",Confirm=true);  % Workflow 2, changes the FPGA
% Or: fillab.program("matlab",Confirm=true); % Workflow 4, changes the FPGA
```

Allow the Ethernet link to recover and establish fresh DUT history state before the first replay sample. Then, and only then:

```matlab
result = fillab.verify("imported",FreshStateConfirmed=true);
% Or: result = fillab.verify("matlab",FreshStateConfirmed=true);
```

`program` defaults to refusing programming; `verify` defaults to refusing an unconfirmed state and never programs. These helpers accept only `"imported"` (workflow 2) and `"matlab"` (workflow 4). Workflows 1/3 produce Simulink hosts and require a separately reviewed manual programming/run procedure; no generic repository hardware runner is provided for them.

## Comparison and PID Semantics

Verification replays a **contiguous prefix of up to 2,000 samples by default**, not all 60,001 historical example samples. `MaxSamples=N` changes the requested prefix length, capped by available stimulus. Preserve every preceding state update; do not skip samples or start at an offset and claim equivalent initial conditions.

The default `fillab.compare` requires nonempty, finite, real vectors, equal sample counts, and matching binary-point `fi` metadata: signedness, word length, and fraction length. It compares exact stored integers of **32 bits or less** and raises errors for mismatches. There is no floating-point fallback in hardware verification. The comparator's separate `Mode="numeric"` option requires matching floating classes and is not an LSB hardware-equivalence claim. Workflow 4 requires its generated `pid_controller_fixpt` reference, not the floating MATLAB function or Simulink PID. Imported-flow verification also checks that the staged model SHA-256 still matches the captured reference.

`release` frees host resources; it is **not a hardware reset**. `FreshStateConfirmed=true` is the caller's assertion, not an automated reset or state measurement. The caller is responsible for a verified fresh-state procedure before each prefix replay.

The authored MATLAB PID preserves the original mathematical algorithm and state semantics: `Ts=0.0005`, `Kp=0.5`, integral coefficient `0.5*Ts`, derivative coefficient `0.05/Ts`, zero-initialized persistent integrator/previous error, and output clipping to **[-8, 8]** with **no anti-windup**. Its original 2,000-sample stimulus is 500 step samples, 500 ramp samples, 500 half-amplitude tone samples with a 100-sample period, and 500 settling zeros. This PID is intentionally not represented as LSB-identical to the shipped Simulink PID.

## Publication and Rights

No open-source license has been assigned. Review employer permission for custom-authored work and applicable MathWorks example/generated-code terms before any public release. Ignoring generated files does not itself grant redistribution rights. This is a personal lab, **not an official Microchip design** or vendor endorsement.

Only source, configuration, documentation, and software tests are version-controlled. Acquired examples, reference vectors, tool receipts, generated FIL classes, logs, and programming files remain excluded. Review each source change before committing or publishing it.
