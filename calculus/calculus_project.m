%% Calculus in MATLAB - 23MAT107 course project
% Manav Singh Chauhan
% Needs MATLAB with the Symbolic Math Toolbox. Angles are in radians.

clc; clear; close all;

save_plots = true;   % set true to save all 9 graphs in ./Graphs

syms x y z t u v real

% Values given to me for this project
a = 3; b = 2; c = 1; d = 4; e = 1; k = 50; r = 1; s = 4;

fprintf('Parameters: a=%d, b=%d, c=%d, d=%d, e=%d, k=%d, r=%d, s=%d\n\n', ...
    a, b, c, d, e, k, r, s);

% The curve g, the surface f and the vector field (P, Q)
g = x^3 - a*x^2 + b*x + sin(c*x);
f = a*x^2 + b*y^2 + c*x*y + d*x + e*y + k;
P = r*x - (b + 1)*y;
Q = (a + 1)*x + s*y;

g_fn = matlabFunction(g, 'Vars', x);
f_fn = matlabFunction(f, 'Vars', [x, y]);

%% Task 1: Single-Variable Calculus
fprintf('--- TASK 1: SINGLE-VARIABLE CALCULUS ---\n');
fprintf('g(x) = %s\n', char(g));
fprintf('Domain: (-Inf, +Inf) since polynomial and sin(x) are defined on all R.\n');

lim_pos   = limit(g, x, inf);
lim_neg   = limit(g, x, -inf);
lim_ratio = limit(g/x^3, x, inf);
lim_zero  = limit(g/x, x, 0);

fprintf('Limits:\n');
fprintf('  lim_{x->+Inf} g(x) = %s,   lim_{x->-Inf} g(x) = %s\n', char(lim_pos), char(lim_neg));
fprintf('  lim_{x->+Inf} g(x)/x^3 = %s,   lim_{x->0} g(x)/x = %s\n', char(lim_ratio), char(lim_zero));

% Continuity check around x = 1
lhl  = limit(g, x, 1, 'left');
rhl  = limit(g, x, 1, 'right');
g_at_1 = subs(g, x, 1);
fprintf('\nContinuity at x = 1: LHL = RHL = g(1) = %s = %.10f\n', char(g_at_1), double(g_at_1));
fprintf('  h         g(1-h)         g(1+h)         |g(1+h)-g(1-h)|\n');
for h = [1e-1, 1e-3, 1e-5, 1e-7]
    fprintf('  %-7.0e   %11.8f    %11.8f    %.3e\n', ...
        h, g_fn(1 - h), g_fn(1 + h), abs(g_fn(1 + h) - g_fn(1 - h)));
end

% Derivatives and critical points
dg  = diff(g, x);
ddg = diff(dg, x);
d3g = diff(ddg, x);

dg_fn  = matlabFunction(dg, 'Vars', x);
ddg_fn = matlabFunction(ddg, 'Vars', x);

fprintf('\nDerivatives:\n');
fprintf('  g''(x)   = %s\n', char(dg));
fprintf('  g''''(x)  = %s\n', char(ddg));
fprintf('  g''''''(x) = %s  (always >= 5 > 0)\n', char(d3g));
fprintf('  Sign check: g''(0)=%.4f, g''(1)=%.4f, g''(2)=%.4f\n', ...
    dg_fn(0), dg_fn(1), dg_fn(2));

opts = optimset('TolX', 1e-14, 'Display', 'off');
x_max = fzero(dg_fn, [0, 1], opts);
x_min = fzero(dg_fn, [1, 2], opts);

fprintf('\nExtrema:\n');
fprintf('  Local Max at x1 = %.10f, g(x1) = %.10f, g''''(x1) = %.6f\n', ...
    x_max, g_fn(x_max), ddg_fn(x_max));
fprintf('  Local Min at x2 = %.10f, g(x2) = %.10f, g''''(x2) = %.6f\n', ...
    x_min, g_fn(x_min), ddg_fn(x_min));
fprintf('  Increasing on (-Inf, %.6f) U (%.6f, +Inf)\n', x_max, x_min);
fprintf('  Decreasing on (%.6f, %.6f)\n', x_max, x_min);

% Concavity and inflection point
x_inf = fzero(ddg_fn, [1, 2], opts);
fprintf('\nInflection Point:\n');
fprintf('  x_I = %.10f, g(x_I) = %.10f, g''(x_I) = %.10f\n', ...
    x_inf, g_fn(x_inf), dg_fn(x_inf));
fprintf('  g''''(x_I - 0.1) = %.6f (< 0, concave down)\n', ddg_fn(x_inf - 0.1));
fprintf('  g''''(x_I + 0.1) = %.6f (> 0, concave up)\n', ddg_fn(x_inf + 0.1));

% Mean Value Theorem on [0, 1]
sec_slope = (g_fn(1) - g_fn(0)) / (1 - 0);
c_mvt = fzero(@(u_val) dg_fn(u_val) - sec_slope, [0, 1], opts);
fprintf('\nMean Value Theorem on [0, 1]:\n');
fprintf('  g(0) = %.6f, g(1) = %.10f, secant slope = %.10f\n', ...
    g_fn(0), g_fn(1), sec_slope);
fprintf('  c = %.10f in (0,1), g''(c) = %.10f, |g''(c) - slope| = %.2e\n\n', ...
    c_mvt, dg_fn(c_mvt), abs(dg_fn(c_mvt) - sec_slope));

% Figure 1: g(x) full view and zoomed view
f1 = figure('Name', 'Task 1 - Curve g(x)', 'Color', 'w', 'Position', [80 80 1040 430]);
if exist('theme', 'file') == 2, theme(f1, 'light'); end

subplot(1, 2, 1);
xv = linspace(-1.3, 3.2, 800);
plot(xv, g_fn(xv), 'Color', [0 0.4470 0.7410], 'LineWidth', 1.8); hold on; grid on;
plot(x_max, g_fn(x_max), 'rv', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
plot(x_inf, g_fn(x_inf), 'mo', 'MarkerSize', 8, 'MarkerFaceColor', 'm');
plot(x_min, g_fn(x_min), 'g^', 'MarkerSize', 8, 'MarkerFaceColor', [0 0.6 0]);
yline(0, 'k-', 'LineWidth', 0.6, 'HandleVisibility', 'off');
xline(0, 'k-', 'LineWidth', 0.6, 'HandleVisibility', 'off');
xlabel('x'); ylabel('g(x)');
title('g(x) = x^3 - 3x^2 + 2x + sin(x)');
legend('g(x)', 'Local Max', 'Inflection', 'Local Min', 'Location', 'northwest');

subplot(1, 2, 2);
xz = linspace(0.25, 2.0, 600);
plot(xz, g_fn(xz), 'Color', [0 0.4470 0.7410], 'LineWidth', 1.8); hold on; grid on;
plot(x_max, g_fn(x_max), 'rv', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
plot(x_inf, g_fn(x_inf), 'mo', 'MarkerSize', 8, 'MarkerFaceColor', 'm');
plot(x_min, g_fn(x_min), 'g^', 'MarkerSize', 8, 'MarkerFaceColor', [0 0.6 0]);
xline(x_max, ':r'); xline(x_inf, ':m'); xline(x_min, ':', 'Color', [0 0.6 0]);
text(x_max, g_fn(x_max) + 0.045, sprintf('Max (%.4f, %.4f)', x_max, g_fn(x_max)), ...
    'HorizontalAlignment', 'center', 'FontSize', 9, 'BackgroundColor', 'w');
text(x_inf - 0.10, g_fn(x_inf) - 0.035, sprintf('I (%.4f, %.4f)', x_inf, g_fn(x_inf)), ...
    'HorizontalAlignment', 'right', 'FontSize', 9, 'BackgroundColor', 'w');
text(x_min, g_fn(x_min) - 0.055, sprintf('Min (%.4f, %.4f)', x_min, g_fn(x_min)), ...
    'HorizontalAlignment', 'center', 'FontSize', 9, 'BackgroundColor', 'w');
xlim([0.15 2.1]); ylim([0.45 1.05]);
xlabel('x'); ylabel('g(x)');
title('Zoomed Region: Extrema & Inflection');

% Figure 2: First and Second Derivatives
f2 = figure('Name', 'Task 1 - Derivatives', 'Color', 'w', 'Position', [100 100 840 460]);
if exist('theme', 'file') == 2, theme(f2, 'light'); end

xd = linspace(-0.2, 2.6, 800);
plot(xd, dg_fn(xd), 'Color', [0.8500 0.3250 0.0980], 'LineWidth', 1.8); hold on; grid on;
plot(xd, ddg_fn(xd), '--', 'Color', [0.4940 0.1840 0.5560], 'LineWidth', 1.8);
yline(0, 'k-', 'LineWidth', 0.8, 'HandleVisibility', 'off');
plot([x_max x_min], [0 0], 'ko', 'MarkerFaceColor', [0.8500 0.3250 0.0980], 'MarkerSize', 7);
plot(x_inf, 0, 'ks', 'MarkerFaceColor', [0.4940 0.1840 0.5560], 'MarkerSize', 7);
text(x_max, -0.9, sprintf('x_1 = %.4f', x_max), 'HorizontalAlignment', 'center', 'FontSize', 9, 'BackgroundColor', 'w');
text(x_min, -0.9, sprintf('x_2 = %.4f', x_min), 'HorizontalAlignment', 'center', 'FontSize', 9, 'BackgroundColor', 'w');
text(x_inf, 1.2, sprintf('x_I = %.4f', x_inf), 'HorizontalAlignment', 'center', 'FontSize', 9, 'BackgroundColor', 'w');
xlim([-0.2 2.6]); ylim([-6 8]);
xlabel('x'); ylabel('Derivative value');
title('First Derivative g''(x) and Second Derivative g''''(x)');
legend('g''(x) = 3x^2 - 6x + 2 + cos(x)', 'g''''(x) = 6x - 6 - sin(x)', ...
    'Critical points (g''=0)', 'Inflection point (g''''=0)', 'Location', 'northwest');

% Figure 3: Mean Value Theorem
f3 = figure('Name', 'Task 1 - Mean Value Theorem', 'Color', 'w', 'Position', [120 120 840 460]);
if exist('theme', 'file') == 2, theme(f3, 'light'); end

xm = linspace(-0.1, 1.1, 500);
plot(xm, g_fn(xm), 'Color', [0 0.4470 0.7410], 'LineWidth', 1.8); hold on; grid on;
plot([0 1], [g_fn(0) g_fn(1)], '-', 'Color', [0.8500 0.3250 0.0980], 'LineWidth', 1.6);
plot(xm, g_fn(c_mvt) + sec_slope*(xm - c_mvt), '--', 'Color', [0.4660 0.6740 0.1880], 'LineWidth', 1.8);
plot([0 1], [g_fn(0) g_fn(1)], 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 6);
plot(c_mvt, g_fn(c_mvt), 'o', 'MarkerSize', 9, 'MarkerFaceColor', [0.9290 0.6940 0.1250], 'MarkerEdgeColor', 'k');
xline(c_mvt, ':', sprintf('  c = %.4f', c_mvt), 'LabelVerticalAlignment', 'bottom', 'HandleVisibility', 'off');
xlabel('x'); ylabel('g(x)');
title(sprintf('Mean Value Theorem on [0, 1]: g''(c) = [g(1)-g(0)]/1 = %.4f', sec_slope));
legend('g(x)', 'Secant chord on [0, 1]', 'Parallel tangent at x = c', 'Endpoints', 'MVT point c', ...
    'Location', 'northwest');

%% Task 2: Definite Integration
fprintf('--- TASK 2: DEFINITE INTEGRATION ---\n');

G = int(g, x);
I_exact = int(g, x, 0, 1);
I_ftc2  = simplify(subs(G, x, 1) - subs(G, x, 0));

fprintf('Antiderivative G(x)    = %s + C\n', char(G));
fprintf('FTC Part 2: G(1)-G(0)  = %s = %.15f\n', char(I_ftc2), double(I_ftc2));

% Verify FTC Part 1
A_acc = int(subs(g, x, t), t, 0, x);
fprintf('FTC Part 1: d/dx A(x)  = %s  (diff from g(x): %s)\n', ...
    char(diff(A_acc, x)), char(simplify(diff(A_acc, x) - g)));

% Numerical checks
I_val  = double(I_exact);
I_quad = integral(g_fn, 0, 1, 'AbsTol', 1e-13, 'RelTol', 1e-13);

n = 1000;
xq = linspace(0, 1, n + 1);
I_trap = trapz(xq, g_fn(xq));

h_step = 1 / n;
w = ones(1, n + 1);
w(2:2:n) = 4;
w(3:2:n-1) = 2;
I_simp = (h_step / 3) * sum(w .* g_fn(xq));

% Four-subinterval Simpson calculation (matching hand derivation)
I_simp4 = sum([1 4 2 4 1] .* g_fn(0:0.25:1)) / 12;

fprintf('\nNumerical Comparison on [0, 1]:\n');
fprintf('  Exact (5/4 - cos(1))  : %.15f\n', I_val);
fprintf('  MATLAB integral()     : %.15f  (abs error = %.2e)\n', I_quad, abs(I_quad - I_val));
fprintf('  Simpson 1/3 (n=1000)  : %.15f  (abs error = %.2e)\n', I_simp, abs(I_simp - I_val));
fprintf('  Trapezoidal (n=1000)  : %.15f  (abs error = %.2e)\n', I_trap, abs(I_trap - I_val));
fprintf('  Simpson 1/3 (n=4)     : %.15f  (abs error = %.8e)\n\n', I_simp4, abs(I_simp4 - I_val));

% Figure 4: Shaded integral and convergence log-log plot
f4 = figure('Name', 'Task 2 - Integration & Convergence', 'Color', 'w', 'Position', [100 100 1040 430]);
if exist('theme', 'file') == 2, theme(f4, 'light'); end

subplot(1, 2, 1);
xa = linspace(0, 1, 400);
area(xa, g_fn(xa), 'FaceColor', [0 0.4470 0.7410], 'FaceAlpha', 0.28, 'EdgeColor', 'none'); hold on;
xp = linspace(-0.25, 1.25, 500);
plot(xp, g_fn(xp), 'Color', [0 0.4470 0.7410], 'LineWidth', 1.8);
yline(0, 'k-', 'LineWidth', 0.7); grid on;
% label kept below the x-axis so it does not cover the shaded area
text(0.78, -0.45, sprintf('\\int_0^1 g(x) dx = 5/4 - cos(1)\n= %.6f', I_val), ...
    'HorizontalAlignment', 'center', 'FontSize', 9.5, 'BackgroundColor', 'w', 'EdgeColor', [0.7 0.7 0.7]);
xlabel('x'); ylabel('g(x)');
title('Definite Integral: Shaded Area on [0, 1]');

subplot(1, 2, 2);
n_list = 2.^(1:10);
err_trap = zeros(size(n_list));
err_simp = zeros(size(n_list));
for j = 1:numel(n_list)
    nj = n_list(j);
    xj = linspace(0, 1, nj + 1);
    hj = 1 / nj;
    err_trap(j) = abs(trapz(xj, g_fn(xj)) - I_val);
    wj = ones(1, nj + 1);
    wj(2:2:nj) = 4;
    wj(3:2:nj-1) = 2;
    err_simp(j) = abs((hj / 3) * sum(wj .* g_fn(xj)) - I_val);
end
loglog(n_list, err_trap, 'o-', 'Color', [0.8500 0.3250 0.0980], 'LineWidth', 1.6); hold on; grid on;
loglog(n_list, max(err_simp, 1e-16), 's-', 'Color', [0.4660 0.6740 0.1880], 'LineWidth', 1.6);
xlabel('Number of subintervals n'); ylabel('Absolute Error');
title('Convergence of Numerical Quadrature');
legend('Trapezoidal rule (O(n^{-2}))', 'Simpson 1/3 rule (O(n^{-4}))', 'Location', 'southwest');

%% Task 3: Multivariable Calculus
fprintf('--- TASK 3: MULTIVARIABLE CALCULUS ---\n');
fprintf('f(x,y) = %s\n', char(f));

fx  = diff(f, x);  fy  = diff(f, y);
fxx = diff(fx, x); fyy = diff(fy, y);
fxy = diff(fx, y); fyx = diff(fy, x);

fprintf('\nPartial derivatives:\n');
fprintf('  f_x = %s,   f_y = %s\n', char(fx), char(fy));
fprintf('  f_xx = %s, f_yy = %s, f_xy = %s, f_yx = %s (Clairaut verified)\n', ...
    char(fxx), char(fyy), char(fxy), char(fyx));
fprintf('  df = (%s) dx + (%s) dy\n', char(fx), char(fy));

% Chain rule along x = cos(t), y = sin(t)
xt = cos(t); yt = sin(t);
dfdt_chain  = simplify(expand(subs(fx, [x, y], [xt, yt])*diff(xt, t) + subs(fy, [x, y], [xt, yt])*diff(yt, t)));
dfdt_direct = simplify(expand(diff(subs(f, [x, y], [xt, yt]), t)));
fprintf('\nTotal derivative along x=cos(t), y=sin(t):\n');
fprintf('  df/dt = %s\n', char(dfdt_chain));
fprintf('  Direct diff check: %s\n', char(simplify(dfdt_chain - dfdt_direct)));

% Critical point and Hessian
grad_vec = gradient(f, [x, y]);
H_mat    = hessian(f, [x, y]);
sol      = solve(grad_vec == 0, [x, y]);
x0 = double(sol.x);
y0 = double(sol.y);
fmin_sym = subs(f, [x, y], [sol.x, sol.y]);
det_H    = det(H_mat);
eigs_H   = eig(double(H_mat));

fprintf('\nOptimization:\n');
fprintf('  Critical point: (%s, %s) = (%.8f, %.8f)\n', char(sol.x), char(sol.y), x0, y0);
fprintf('  Hessian H = [%d %d; %d %d], det(H) = %d, f_xx = %d\n', ...
    double(H_mat(1,1)), double(H_mat(1,2)), double(H_mat(2,1)), double(H_mat(2,2)), ...
    double(det_H), double(fxx));
fprintf('  Eigenvalues: %.6f, %.6f (both > 0 -> global min)\n', eigs_H(1), eigs_H(2));
fprintf('  Minimum value: f(x0,y0) = %s = %.8f\n', char(fmin_sym), double(fmin_sym));

p_num = fminsearch(@(p) f_fn(p(1), p(2)), [0, 0], optimset('TolX', 1e-12, 'TolFun', 1e-12));
fprintf('  fminsearch check: (%.8f, %.8f), f = %.8f\n', p_num(1), p_num(2), f_fn(p_num(1), p_num(2)));

% Second-order Taylor expansion at (0,0) and Jacobian
T2 = expand(taylor(f, [x, y], [0, 0], 'Order', 3));
fprintf('\nTaylor approximation about (0,0):\n');
fprintf('  T2(x,y) = %s\n', char(T2));
fprintf('  Remainder (f - T2) = %s\n', char(simplify(f - T2)));

x_uv = u + v; y_uv = u - v;
J    = jacobian([x_uv; y_uv], [u, v]);
f_uv = expand(subs(f, [x, y], [x_uv, y_uv]));
fprintf('\nJacobian for x = u+v, y = u-v:\n');
fprintf('  J = [%d %d; %d %d], det(J) = %d, |det(J)| = %d\n', ...
    double(J(1,1)), double(J(1,2)), double(J(2,1)), double(J(2,2)), ...
    double(det(J)), abs(double(det(J))));
fprintf('  f(u+v, u-v) = %s\n', char(f_uv));
fprintf('  f_u = %s,  f_v = %s\n\n', char(diff(f_uv, u)), char(diff(f_uv, v)));

[X, Y] = meshgrid(linspace(-4, 3, 60), linspace(-3.5, 3.5, 60));
Z = f_fn(X, Y);

% Figure 5: 3D Surface
f5 = figure('Name', 'Task 3 - 3D Surface', 'Color', 'w', 'Position', [90 90 860 580]);
if exist('theme', 'file') == 2, theme(f5, 'light'); end

surf(X, Y, Z, 'EdgeColor', 'none', 'FaceAlpha', 0.55); hold on;
colormap(parula); colorbar;
contour3(X, Y, Z, 18, 'k', 'LineWidth', 0.35);
plot3(x0, y0, double(fmin_sym), 'rp', 'MarkerSize', 16, 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'k');
plot3([x0 x0], [y0 y0], [double(fmin_sym), 102], 'r-', 'LineWidth', 1.6);
text(x0, y0, 106, sprintf('Global Min (%.4f, %.4f, %.4f)', x0, y0, double(fmin_sym)), ...
    'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'Color', [0.7 0 0], 'BackgroundColor', 'w');
xlabel('x'); ylabel('y'); zlabel('f(x, y)');
title('3D Surface: f(x,y) = 3x^2 + 2y^2 + xy + 4x + y + 50');
zlim([45 140]); view(-35, 32); grid on;

% Figure 6: Contour plot and Gradient field
f6 = figure('Name', 'Task 3 - Contours & Gradient', 'Color', 'w', 'Position', [110 110 1040 450]);
if exist('theme', 'file') == 2, theme(f6, 'light'); end

subplot(1, 2, 1);
[cc, hc] = contour(X, Y, Z, [50 52 55 60 68 78 90], 'LineWidth', 1.2);
clabel(cc, hc, 'FontSize', 8); hold on; colormap(parula);
plot(x0, y0, 'rp', 'MarkerSize', 14, 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'k');
axis equal; xlim([-4 3]); ylim([-3.5 3.5]); grid on;
xlabel('x'); ylabel('y');
title('Contour Plot & Minimum (-15/23, -2/23)');

subplot(1, 2, 2);
[Xg, Yg] = meshgrid(linspace(-4, 3, 15), linspace(-3.5, 3.5, 15));
fx_fn = matlabFunction(fx, 'Vars', [x, y]);
fy_fn = matlabFunction(fy, 'Vars', [x, y]);
Gx = fx_fn(Xg, Yg); Gy = fy_fn(Xg, Yg);
Gn = sqrt(Gx.^2 + Gy.^2) + eps;
contour(X, Y, Z, 14, 'LineWidth', 0.8); hold on;
quiver(Xg, Yg, Gx./Gn, Gy./Gn, 0.5, 'Color', [0.8500 0.3250 0.0980], 'LineWidth', 1.1);
plot(x0, y0, 'rp', 'MarkerSize', 14, 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'k');
axis equal; xlim([-4 3]); ylim([-3.5 3.5]); grid on;
xlabel('x'); ylabel('y');
title('Gradient Vectors Normal to Level Curves');

% Figure 7: Jacobian Area Mapping
f7 = figure('Name', 'Task 3 - Jacobian Map', 'Color', 'w', 'Position', [130 130 980 430]);
if exist('theme', 'file') == 2, theme(f7, 'light'); end

u_sq = [0 1 1 0 0]; v_sq = [0 0 1 1 0];
subplot(1, 2, 1);
fill(u_sq, v_sq, [0 0.4470 0.7410], 'FaceAlpha', 0.30, 'EdgeColor', [0 0.4470 0.7410], 'LineWidth', 1.8);
axis equal; axis([-0.4 1.4 -0.4 1.4]); grid on;
xlabel('u'); ylabel('v');
title('Unit Square in uv-plane (Area = 1)');

subplot(1, 2, 2);
x_tr = u_sq + v_sq; y_tr = u_sq - v_sq;
fill(x_tr, y_tr, [0.8500 0.3250 0.0980], 'FaceAlpha', 0.30, 'EdgeColor', [0.8500 0.3250 0.0980], 'LineWidth', 1.8);
axis equal; axis([-0.4 2.4 -1.4 1.4]); grid on;
xlabel('x'); ylabel('y');
title('Transformed Region in xy-plane (Area = |J| = 2)');

%% Task 4: Vector Calculus & Green's Theorem
fprintf('--- TASK 4: VECTOR CALCULUS & GREEN''S THEOREM ---\n');
fprintf('Vector field: F(x,y) = (%s) i + (%s) j\n', char(P), char(Q));

grad_f = gradient(f, [x, y]);
grad_P = gradient(P, [x, y]);
grad_Q = gradient(Q, [x, y]);
divF   = divergence([P; Q], [x, y]);
curlF  = curl([P; Q; 0], [x, y, z]);

fprintf('\ngrad(f) from Task 3 = [%s, %s]\n', char(grad_f(1)), char(grad_f(2)));
fprintf('grad(P) = [%s, %s],   grad(Q) = [%s, %s]\n', ...
    char(grad_P(1)), char(grad_P(2)), char(grad_Q(1)), char(grad_Q(2)));
fprintf('div(F)  = dP/dx + dQ/dy = %s\n', char(divF));
fprintf('curl(F) = [%s, %s, %s]\n', char(curlF(1)), char(curlF(2)), char(curlF(3)));

Py = diff(P, y); Qx = diff(Q, x);
if isequal(Py, Qx)
    fprintf('dP/dy == dQ/dx => F is conservative.\n');
else
    fprintf('dP/dy = %s ~= dQ/dx = %s => F is NOT conservative.\n', char(Py), char(Qx));
end

p_fn = matlabFunction(P, 'Vars', [x, y]);
q_fn = matlabFunction(Q, 'Vars', [x, y]);

% Line integral along the 4 edges of [0,1]x[0,1] counterclockwise
L1_sym = int(subs(P, [x, y], [t, 0]), t, 0, 1);
L2_sym = int(subs(Q, [x, y], [1, t]), t, 0, 1);
L3_sym = int(-subs(P, [x, y], [1 - t, 1]), t, 0, 1);
L4_sym = int(-subs(Q, [x, y], [0, 1 - t]), t, 0, 1);
L_sym  = L1_sym + L2_sym + L3_sym + L4_sym;

L1 = integral(@(tv) p_fn(tv, 0), 0, 1);
L2 = integral(@(tv) q_fn(1, tv), 0, 1);
L3 = integral(@(tv) -p_fn(1 - tv, 1), 0, 1);
L4 = integral(@(tv) -q_fn(0, 1 - tv), 0, 1);
L_num = L1 + L2 + L3 + L4;

fprintf('\nLine integral around [0,1]x[0,1] (counter-clockwise):\n');
fprintf('  C1 (0,0)->(1,0): exact = %-4s  numerical = %.8f\n', char(L1_sym), L1);
fprintf('  C2 (1,0)->(1,1): exact = %-4s  numerical = %.8f\n', char(L2_sym), L2);
fprintf('  C3 (1,1)->(0,1): exact = %-4s  numerical = %.8f\n', char(L3_sym), L3);
fprintf('  C4 (0,1)->(0,0): exact = %-4s  numerical = %.8f\n', char(L4_sym), L4);
fprintf('  Total circulation: exact = %s,  numerical = %.10f\n', char(L_sym), L_num);

% Path dependence check from (0,0) to (1,1)
path_br   = L1 + L2;
path_lt   = -L4 - L3;
path_diag = integral(@(tv) p_fn(tv, tv) + q_fn(tv, tv), 0, 1);
fprintf('\nPath dependence from (0,0) to (1,1):\n');
fprintf('  Bottom+Right = %.4f,  Left+Top = %.4f,  Diagonal y=x = %.4f\n', ...
    path_br, path_lt, path_diag);

% Green's Theorem check
D_sym = int(int(Qx - Py, x, 0, 1), y, 0, 1);
D_num = integral2(@(xv, yv) double(Qx - Py) + 0*xv, 0, 1, 0, 1);
fprintf('\nGreen''s Theorem check:\n');
fprintf('  LHS (Line integral)   = %s (%.10f)\n', char(L_sym), L_num);
fprintf('  RHS (Double integral) = %s (%.10f)\n', char(D_sym), D_num);
fprintf('  |LHS - RHS| = %.2e\n', abs(L_num - D_num));

% Figure 8: Vector field and streamlines
f8 = figure('Name', 'Task 4 - Vector Field & Streamlines', 'Color', 'w', 'Position', [90 90 1040 450]);
if exist('theme', 'file') == 2, theme(f8, 'light'); end

subplot(1, 2, 1);
[Xv, Yv] = meshgrid(linspace(-0.4, 1.4, 14));
quiver(Xv, Yv, p_fn(Xv, Yv), q_fn(Xv, Yv), 1.15, 'Color', [0 0.4470 0.7410]); hold on;
fill([0 1 1 0], [0 0 1 1], [0.9290 0.6940 0.1250], 'FaceAlpha', 0.15, 'EdgeColor', 'none');
plot([0 1 1 0 0], [0 0 1 1 0], 'Color', [0.6350 0.0780 0.1840], 'LineWidth', 2.0);
quiver([0.35 1 0.65 0], [0 0.35 1 0.65], [0.28 0 -0.28 0], [0 0.28 0 -0.28], 0, ...
    'Color', [0.6350 0.0780 0.1840], 'LineWidth', 2.0, 'MaxHeadSize', 1.4);
text(0.5, -0.11, 'C_1', 'Color', [0.6350 0.0780 0.1840], 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
text(1.07, 0.5, 'C_2', 'Color', [0.6350 0.0780 0.1840], 'FontWeight', 'bold');
text(0.5, 1.10, 'C_3', 'Color', [0.6350 0.0780 0.1840], 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
text(-0.15, 0.5, 'C_4', 'Color', [0.6350 0.0780 0.1840], 'FontWeight', 'bold');
text(0.5, 0.5, 'R', 'FontSize', 14, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
axis equal; axis([-0.5 1.5 -0.5 1.5]); grid on;
xlabel('x'); ylabel('y');
title('F = (x - 3y)i + (4x + 4y)j & Unit Square R');

subplot(1, 2, 2);
[Xs, Ys] = meshgrid(linspace(-2, 2, 50));
hs = streamslice(Xs, Ys, p_fn(Xs, Ys), q_fn(Xs, Ys), 1.4);
set(hs, 'Color', [0 0.4470 0.7410], 'LineWidth', 1.0); hold on;
plot([0 1 1 0 0], [0 0 1 1 0], 'Color', [0.6350 0.0780 0.1840], 'LineWidth', 2.0);
plot(0, 0, 'ko', 'MarkerFaceColor', 'k');
axis equal; axis([-2 2 -2 2]); grid on;
xlabel('x'); ylabel('y');
title('Streamlines: Outward Spiral (div=5, curl=7)');

% Figure 9: Green's Theorem bar comparison
f9 = figure('Name', 'Task 4 - Green''s Theorem Verification', 'Color', 'w', 'Position', [120 120 840 450]);
if exist('theme', 'file') == 2, theme(f9, 'light'); end

vals = [L1, L2, L3, L4, L_num, D_num];
bh = bar(vals, 0.58, 'FaceColor', 'flat');
bh.CData = [repmat([0 0.4470 0.7410], 4, 1); [0.8500 0.3250 0.0980]; [0.4660 0.6740 0.1880]];
set(gca, 'XTickLabel', {'C_1', 'C_2', 'C_3', 'C_4', 'Line Integral', 'Double Integral'});
for idx = 1:numel(vals)
    text(idx, vals(idx) + sign(vals(idx))*0.3, sprintf('%.2g', vals(idx)), ...
        'HorizontalAlignment', 'center', 'FontWeight', 'bold');
end
yline(0, 'k-'); ylim([-3 8.3]); grid on;
ylabel('Integral Value');
title('Green''s Theorem Verification: 0.5 + 6 + 2.5 - 2 = 7 = \int\int_R 7 dA');

%% Save Figures
figs = [f1 f2 f3 f4 f5 f6 f7 f8 f9];
fig_names = { ...
    'Figure_01_Curve.png', ...
    'Figure_02_Derivatives.png', ...
    'Figure_03_Mean_Value_Theorem.png', ...
    'Figure_04_Integration.png', ...
    'Figure_05_Surface.png', ...
    'Figure_06_Contours_and_Gradient.png', ...
    'Figure_07_Jacobian.png', ...
    'Figure_08_Vector_Field.png', ...
    'Figure_09_Greens_Theorem.png' };

if save_plots
    base_dir = fileparts(mfilename('fullpath'));
    if isempty(base_dir), base_dir = pwd; end
    out_dir = fullfile(base_dir, 'Graphs');
    if ~isfolder(out_dir), mkdir(out_dir); end
    for idx = 1:numel(figs)
        exportgraphics(figs(idx), fullfile(out_dir, fig_names{idx}), ...
            'Resolution', 180, 'BackgroundColor', 'white');
    end
    fprintf('\nSaved %d figures to %s\n', numel(figs), out_dir);
end
