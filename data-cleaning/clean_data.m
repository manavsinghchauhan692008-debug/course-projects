% Continuity Based Data Cleaning

clc; clear; close all;

% Step 1: data (smooth data with 3 wrong points)
x = 1:50;
data = 25 + 2*sin(0.2*x);
data(10) = 40;
data(25) = 5;
data(40) = 45;

% Step 2: maximum jump allowed
limit = 3;

% Step 3: find wrong points and clean them
cleaned = data;
bad = [];
for i = 2:49
    jump1 = abs(data(i) - data(i-1));    % jump from previous point
    jump2 = abs(data(i) - data(i+1));    % jump from next point
    if jump1 > limit && jump2 > limit    % both jumps are big
        bad = [bad i];                   % save the wrong point
        cleaned(i) = (data(i-1) + data(i+1)) / 2;   % replace with average
    end
end

% Step 4: show result
disp('Wrong points:');
disp(bad);

% Step 5: plot graph
plot(x, data, 'r-o');
hold on;
plot(x, cleaned, 'b', 'LineWidth', 2);
plot(bad, data(bad), 'ks', 'MarkerSize', 10);
legend('Original', 'Cleaned', 'Wrong points', 'Location', 'southwest');
xlabel('Point number');
ylabel('Value');
title('Continuity Based Data Cleaning');
grid on;
