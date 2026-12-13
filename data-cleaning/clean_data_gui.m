function clean_data_gui
% Continuity Based Data Cleaning - simple interface
% How to run: keep this file in MATLAB's current folder and type  clean_data_gui
% Move the slider to change the limit L. The graph updates as you move it.

x     = 1:50;
data0 = 25 + 2*sin(0.2*x);           % smooth data
data0(10) = 40;                      % 3 wrong points
data0(25) = 5;
data0(40) = 45;

% ---------- window, graph, slider, text ----------
fig = uifigure('Name', 'Continuity Based Data Cleaning', 'Position', [100 100 800 520]);
ax  = uiaxes(fig, 'Position', [20 110 760 390]);
uilabel(fig, 'Text', 'Limit L', 'Position', [20 60 60 22]);
sld = uislider(fig, 'Position', [90 70 600 3], 'Limits', [0 20], 'Value', 3, ...
               'ValueChangingFcn', @(src, event) update(event.Value), ...
               'ValueChangedFcn',  @(src, event) update(event.Value));
msg = uilabel(fig, 'Position', [20 15 760 30], 'Text', '');

update(3);                           % first run with L = 3

    % ---------- the algorithm (same as clean_data.m) ----------
    function update(L)
        data = data0;
        cleaned = data;
        bad = [];
        for i = 2:numel(data)-1
            jump1 = abs(data(i) - data(i-1));     % jump from previous point
            jump2 = abs(data(i) - data(i+1));     % jump from next point
            if jump1 > L && jump2 > L             % both jumps are big
                bad = [bad i];                    % save the wrong point
                cleaned(i) = (data(i-1) + data(i+1)) / 2;   % replace with average
            end
        end

        % graph
        cla(ax);
        hold(ax, 'on');
        plot(ax, x, data, 'r-o');
        plot(ax, x, cleaned, 'b', 'LineWidth', 2);
        plot(ax, bad, data(bad), 'ks', 'MarkerSize', 10);
        hold(ax, 'off');
        grid(ax, 'on');
        legend(ax, 'Original', 'Cleaned', 'Wrong points', 'Location', 'southwest');
        xlabel(ax, 'Point number');
        ylabel(ax, 'Value');
        title(ax, 'Continuity Based Data Cleaning');

        % text below the graph
        if isempty(bad)
            s = 'none';
        else
            s = num2str(bad);
        end
        msg.Text = sprintf('L = %.2f   |   Wrong points (%d): %s', L, numel(bad), s);
    end

end
