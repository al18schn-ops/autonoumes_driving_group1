% plot_path_A.m - run the model, read Path Error / Velocity Error, plot the path
% Person A helper script. Put it in the I2A_Challenge folder and type: plot_path_A
%
% The model file itself is NOT changed. The extra sim options only save the
% final integrator states (= the values shown in the Path Error and
% Velocity Error boxes); they do not change the simulation result.

model = 'stanleyHighway_v3_stanley_A';   % <-- change for v4 etc.
tag   = 'v3';                            % <-- used in the image file names

% --- run the simulation and measure the run time ---
tic
out = sim(model, 'SaveFinalState', 'on', 'FinalStateName', 'xFinal', ...
    'SaveFormat', 'Structure');
runTime = toc;

% --- read Path Error and Velocity Error from the Evaluation block ---
% Evaluation/Integrator  = integral of (VelRef - xdot)^2 -> Velocity Error
% Evaluation/Integrator1 = integral of e^2               -> Path Error
xF = out.xFinal;
pathErr = NaN;
velErr  = NaN;
for k = 1:numel(xF.signals)
    name = xF.signals(k).blockName;
    if endsWith(name, 'Evaluation/Integrator1')
        pathErr = xF.signals(k).values;
    elseif endsWith(name, 'Evaluation/Integrator')
        velErr = xF.signals(k).values;
    end
end
fprintf('\n%s:  Path Error = %.4f   Velocity Error = %.4f   Run time = %.1f s\n\n', ...
    tag, pathErr, velErr, runTime);

% --- find the logged Pose signal [X, Y, psi] ---
ds = out.logsout;
P = [];
for i = 1:ds.numElements
    v = ds.getElement(i).Values;
    if ~isa(v, 'timeseries'), continue; end   % skip buses / structs
    d = squeeze(v.Data);
    if size(d,1) == 3 && size(d,2) ~= 3, d = d.'; end
    if size(d,2) == 3, P = d; break; end
end
if isempty(P)
    error('Pose not found - mark the Pose line in StanleyController for logging in THIS model');
end

% --- plot reference vs driven path ---
figure; hold on; grid on; axis equal
plot(xRef2, yRef2, 'ko-', 'MarkerSize', 3)
plot(P(:,1), P(:,2), 'r', 'LineWidth', 1.5)
legend('Reference path', ['Driven path (' tag ')'])
xlabel('X [m]'); ylabel('Y [m]')
title(sprintf('%s: Path Error = %.3f, Velocity Error = %.3f', tag, pathErr, velErr))
exportgraphics(gcf, [tag '_path_full.png'], 'Resolution', 200)

% --- zoom into the S-bend ---
xlim([3610 3680]); ylim([2330 2440])
exportgraphics(gcf, [tag '_path_zoom.png'], 'Resolution', 200)

fprintf('Saved %s_path_full.png and %s_path_zoom.png\n', tag, tag);
