%% Automatic Night Lamp using LDR and BJT
% Author  : Manav Singh Chauhan
% Aim     : Design the night lamp circuit and check it using the Simulink model
%           night_lamp_model.slx
%           (keep this file and the model in the same folder)
clc; clear; close all;
% Force standard white MATLAB light interface for figures and plots
try
    s = settings;
    s.matlab.appearance.MATLABTheme.TemporaryValue = 'Light';
catch
end
set(groot, 'defaultFigureColor', 'w');
set(groot, 'defaultAxesColor', 'w');
set(groot, 'defaultAxesXColor', 'k');
set(groot, 'defaultAxesYColor', 'k');
set(groot, 'defaultAxesZColor', 'k');
set(groot, 'defaultTextColor', 'k');
try
    set(groot, 'defaultLegendColor', 'w');
    set(groot, 'defaultLegendTextColor', 'k');
catch
end
set(groot, 'defaultLineLineWidth', 1.3);   % thicker graph lines

%% 1. Given values
Vcc  = 9;        % battery voltage (V)
VBE  = 0.7;      % base-emitter voltage when BJT is fully ON (V)
Vcut = 0.6;      % cut-in voltage, BJT starts to turn ON here (V)
VCE  = 0.2;      % collector-emitter voltage in saturation (V)
VF   = 3;        % forward voltage of white LED (V)
Iled = 0.015;    % current we want in each LED (A)
hfe  = 110;      % minimum hFE of BC547 / BC557
R10  = 10e3;     % LDR resistance at 10 lux (ohm)
g    = 0.7;      % LDR slope (gamma)
R    = 82e3 + 5e3;   % upper resistor used = R1 (82k) + pot (10k, set at 5k)

%% 2. Design calculations
Rldr20 = R10*(20/10)^(-g);                 % LDR resistance at 20 lux
Rtry   = Rldr20*(Vcc - VBE)/VBE;           % first trial: VB = 0.7 V at 20 lux
Rneed  = Rldr20*(Vcc - Vcut)/Vcut;         % final: VB = 0.6 V at 20 lux (lamp starts switching at cut-in)
Esth   = 10*((R*Vcut/(Vcc - Vcut))/R10)^(-1/g);   % switching level of final circuit (lux)
Rled   = (Vcc - VF)/Iled;                  % LED resistor (we use 390 ohm)
I1     = (Vcc - VCE - VF)/390;             % actual current in one LED
Ilamp  = 4*I1;                             % total lamp current (4 LEDs)
Vth    = Vcc*1e6/(1e6 + R);                % Thevenin voltage of divider in dark (LDR = 1 Mohm)
Rth    = 1e6*R/(1e6 + R);                  % Thevenin resistance
IB     = (Vth - VBE)/Rth;                  % base current available in dark
ICmax  = hfe*IB;                           % max current one BC547 can give
R2     = (Vcc - VBE - VCE)/(Ilamp/20);     % Q2 base resistor (forced beta = 20), we use 2.2k
Roff   = Vcut/((Vcc - Vcut)/R + (Vcc - VCE - Vcut)/220e3);   % LDR value where lamp turns OFF (with Rf)
Eoff   = 10*(Roff/R10)^(-1/g);             % light level where lamp turns OFF (with Rf)

fprintf('LDR at 20 lux       = %.2f kohm\n', Rldr20/1e3);
fprintf('R with VB = 0.7 V   = %.1f kohm  (first trial)\n', Rtry/1e3);
fprintf('R with VB = 0.6 V   = %.1f kohm  (final, used 82k + 10k pot)\n', Rneed/1e3);
fprintf('Switching level     = %.1f lux (theory)\n', Esth);
fprintf('LED resistor        = %.0f ohm  (used 390 ohm)\n', Rled);
fprintf('Current per LED     = %.2f mA,  lamp current = %.1f mA\n', I1*1e3, Ilamp*1e3);
fprintf('One BC547 gives max = %.1f mA only, so BC557 is added\n', ICmax*1e3);
fprintf('R2                  = %.0f ohm  (used 2.2k)\n', R2);
fprintf('With Rf = 220k lamp turns OFF above %.1f lux\n\n', Eoff);

%% 3. Graph 1: LDR resistance vs light
E    = [1 2 5 10 20 50 100 200 300];      % light (lux)
Rldr = R10*(E/10).^(-g);                  % LDR resistance (ohm)
createLightFigure();
loglog(E, Rldr/1e3, 'b-o'); grid on;
xlabel('Light intensity (lux)'); ylabel('R_{LDR} (k\Omega)');
title('Graph 1: LDR resistance vs light');

%% 4. Run the Simulink model (light goes 300 -> 1 -> 300 lux in 100 s)
mdl = 'night_lamp_model';
rf  = [mdl '/Rf = 220k (hysteresis)'];
load_system(mdl);
try
    set_param(mdl, 'ScreenColor', 'white');   % standard white Simulink canvas
catch
end
set_param(rf, 'R', '1e12');     % run 1: without Rf (1e12 ohm = open circuit)
out1 = sim(mdl);
set_param(rf, 'R', '220e3');    % run 2: with Rf = 220k
out2 = sim(mdl);

t   = out1.t_sim;     % time (s), one value every 0.1 s
lux = out1.lux_sim;   % light (lux)
VB  = out1.VB_sim;    % base voltage of Q1 (V), without Rf
I   = out1.I_sim;     % lamp current (mA), without Rf
I2  = out2.I_sim;     % lamp current (mA), with Rf
n   = 501;            % points 1 to 501 = 0 to 50 s = light going down

%% 5. Readings from the simulation (light going down, without Rf)
Et   = [300 100 50 30 25 20 15 10 5 1];
VBt  = interp1(lux(1:n), VB(1:n), Et);
It   = interp1(lux(1:n), I(1:n), Et);
Rt   = R10*(Et/10).^(-g);
VBf  = Vcc*Rt./(Rt + R);                  % divider formula
fprintf(' lux   R_LDR(k)  VB formula  VB Simulink  I lamp(mA)\n');
fprintf('%4g %9.2f %10.2f %11.3f %11.2f\n', [Et; Rt/1e3; VBf; VBt; It]);

% switching points (where lamp current crosses half of full current)
k = find(I(1:n) > max(I)/2, 1);       Esw  = lux(k);         % lamp ON, without Rf
k = find(I2(1:n) > max(I2)/2, 1);     Eon  = lux(k);         % lamp ON, with Rf
k = find(I2(n:end) < max(I2)/2, 1);   Eoff2 = lux(n + k - 1); % lamp OFF, with Rf

%% 6. Theory vs simulation (% error)
th  = [VBE,   I1*1e3,   Ilamp*1e3, Esth, Esth, Eoff,  Eoff - Esth];
sm  = [VB(n), max(I)/4, max(I),    Esw,  Eon,  Eoff2, Eoff2 - Eon];
err = abs(th - sm)./th*100;
fprintf('\n                     Theory  Simulink  %%error\n');
fprintf('VB in dark (V)      %7.2f %8.3f %7.1f\n', th(1), sm(1), err(1));
fprintf('I per LED (mA)      %7.2f %8.2f %7.1f\n', th(2), sm(2), err(2));
fprintf('I lamp (mA)         %7.2f %8.2f %7.1f\n', th(3), sm(3), err(3));
fprintf('Switch level (lux)  %7.1f %8.1f %7.1f\n', th(4), sm(4), err(4));
fprintf('Rf: ON below (lux)  %7.1f %8.1f %7.1f\n', th(5), sm(5), err(5));
fprintf('Rf: OFF above (lux) %7.1f %8.1f %7.1f\n', th(6), sm(6), err(6));
fprintf('Hysteresis (lux)    %7.1f %8.1f %7.1f\n', th(7), sm(7), err(7));

%% 7. Effect of LDR tolerance and battery voltage (formula)
R10v = [8e3 10e3 15e3 20e3];                         % LDR datasheet: 8k to 20k at 10 lux
E_R10 = 10*((R*Vcut/(Vcc - Vcut))./R10v).^(-1/g);
V    = [9.5 9 8 7];                                  % new battery to old battery
E_V  = 10*((R*Vcut./(V - Vcut))/R10).^(-1/g);
I_V  = 4*(V - VCE - VF)/390*1e3;
fprintf('\nR10 (k)     : %6.0f %6.0f %6.0f %6.0f\n', R10v/1e3);
fprintf('Switch (lux): %6.1f %6.1f %6.1f %6.1f\n', E_R10);
fprintf('\nBattery (V) : %6.1f %6.1f %6.1f %6.1f\n', V);
fprintf('Switch (lux): %6.1f %6.1f %6.1f %6.1f\n', E_V);
fprintf('I lamp (mA) : %6.1f %6.1f %6.1f %6.1f\n', I_V);

%% 8. Graphs from the simulation
createLightFigure();                      % Graph 2: like the scope
subplot(3,1,1); semilogy(t, lux, 'k'); grid on; ylabel('Light (lux)');
title('Graph 2: Simulink output (without R_f)');
subplot(3,1,2); plot(t, VB, 'b'); grid on; ylabel('V_B (V)');
subplot(3,1,3); plot(t, I, 'r'); grid on; ylabel('I_{lamp} (mA)'); xlabel('Time (s)');

createLightFigure();                      % Graph 3: VB and lamp current vs light
subplot(2,1,1);
plot(lux(1:n), VB(1:n), 'b', Et, VBf, 'g--o'); grid on;
xlim([0 100]); ylim([0 1.5]); ylabel('V_B (V)');
legend('Simulink', 'Formula'); title('Graph 3: Base voltage and lamp current vs light');
subplot(2,1,2);
plot(lux(1:n), I(1:n), 'r', Et, It, 'ro'); grid on;
xlim([0 100]); ylim([0 70]); xlabel('Light intensity (lux)'); ylabel('I_{lamp} (mA)');

createLightFigure();                      % Graph 4: hysteresis
plot(lux(1:n), I(1:n), 'k:', lux(1:n), I2(1:n), 'b', lux(n:end), I2(n:end), 'r--', 'LineWidth', 1.5);
grid on; xlim([10 60]); ylim([0 70]);
xlabel('Light intensity (lux)'); ylabel('I_{lamp} (mA)');
legend('Without R_f', 'With R_f, light going down', 'With R_f, light going up');
title('Graph 4: Hysteresis with R_f = 220k');

%% Local helper for standard white MATLAB figures across versions
function fig = createLightFigure()
    fig = figure('Color', 'w');
    try
        theme(fig, 'light');
    catch
    end
end
