

T_list = [0, 5, 15, 25, 35, 45];
C_list = [1, 1.5, 2, 2.5];
SOC_ranges = [0, 100; 0, 20; 20, 40; 40, 60; 60, 80; 80, 100; 10, 90; 25, 75; 45, 55];
NP_list = [1.028, 1.060, 1.092, 1.124, 1.155];

n_max = 3000;
n = 1:n_max;

figure('Position', [100, 100, 1400, 1000]);

subplot(2, 2, 1);
hold on;
T = 25; SOC_avg = 0.5; DOD = 1.0; NP = 1.060;
for i = 1:length(C_list)
    C = C_list(i);
    [Q_SEI, Q_Li, Q_total] = calculate_aging(n, T, C, SOC_avg, DOD, NP);
    knee_point = find_knee_point(n, T, C, SOC_avg, DOD, NP);
    plot(n, Q_total, 'LineWidth', 1.5);
end
xlabel('Cycle Number');
ylabel('Capacity Fade (%)');
title('Different C-rates (T=25C)');
legend('C=1', 'C=1.5', 'C=2', 'C=2.5', 'Location', 'northwest');
grid on;

subplot(2, 2, 2);
hold on;
C = 1; SOC_avg = 0.5; DOD = 1.0; NP = 1.060;
for i = 1:length(T_list)
    T = T_list(i);
    [Q_SEI, Q_Li, Q_total] = calculate_aging(n, T, C, SOC_avg, DOD, NP);
    plot(n, Q_total, 'LineWidth', 1.5);
end
xlabel('Cycle Number');
ylabel('Capacity Fade (%)');
title('Different Temperatures (C=1)');
legend('0C', '5C', '15C', '25C', '35C', '45C', 'Location', 'northwest');
grid on;

subplot(2, 2, 3);
hold on;
T = 25; C = 1; NP = 1.060;
for i = 1:size(SOC_ranges, 1)
    SOC_min = SOC_ranges(i, 1) / 100;
    SOC_max = SOC_ranges(i, 2) / 100;
    SOC_avg = (SOC_min + SOC_max) / 2;
    DOD = SOC_max - SOC_min;
    [Q_SEI, Q_Li, Q_total] = calculate_aging(n, T, C, SOC_avg, DOD, NP);
    plot(n, Q_total, 'LineWidth', 1.5);
end
xlabel('Cycle Number');
ylabel('Capacity Fade (%)');
title('Different SOC Ranges (T=25C, C=1)');
legend('0-100%', '0-20%', '20-40%', '40-60%', '60-80%', '80-100%', '10-90%', '25-75%', '45-55%', 'Location', 'northwest');
grid on;

subplot(2, 2, 4);
hold on;
T = 25; C = 1; SOC_avg = 0.5; DOD = 1.0;
for i = 1:length(NP_list)
    NP = NP_list(i);
    [Q_SEI, Q_Li, Q_total] = calculate_aging(n, T, C, SOC_avg, DOD, NP);
    plot(n, Q_total, 'LineWidth', 1.5);
end
xlabel('Cycle Number');
ylabel('Capacity Fade (%)');
title('Different N/P Ratios (T=25C, C=1)');
legend('1.028', '1.060', '1.092', '1.124', '1.155', 'Location', 'northwest');
grid on;

saveas(gcf, 'battery_aging_results.png');

figure('Position', [100, 100, 1200, 500]);
T = 25; C = 1; SOC_avg = 0.5; DOD = 1.0; NP = 1.060;
[Q_SEI, Q_Li, Q_total] = calculate_aging(n, T, C, SOC_avg, DOD, NP);
knee_point = find_knee_point(n, T, C, SOC_avg, DOD, NP);

subplot(1, 2, 1);
hold on;
plot(n, Q_SEI, 'b-', 'LineWidth', 2);
plot(n, Q_Li, 'r-', 'LineWidth', 2);
plot(n, Q_total, 'k-', 'LineWidth', 2);
kp = knee_point(1);
ymax1 = max(Q_total(:));
xl = [kp kp]; yl = [0 ymax1];
plot(xl, yl, 'm--', 'LineWidth', 1.5);
xlabel('Cycle Number');
ylabel('Capacity Fade (%)');
title('Capacity Fade Components (T=25C, C=1, SOC 0-100%)');
legend('SEI Growth', 'Li Plating', 'Total', 'Knee Point', 'Location', 'northwest');
grid on;

subplot(1, 2, 2);
remaining_capacity = 100 - Q_total;
plot(n, remaining_capacity, 'b-', 'LineWidth', 2);
hold on;
ymin2 = min(remaining_capacity(:));
xl2 = [kp kp]; yl2 = [ymin2 100];
plot(xl2, yl2, 'm--', 'LineWidth', 1.5);
xl3 = [1 n_max]; yl3 = [80 80];
plot(xl3, yl3, 'r--', 'LineWidth', 1.5);
eol_idx = find(remaining_capacity <= 80, 1);
if ~isempty(eol_idx)
    plot(eol_idx, 80, 'ro', 'MarkerSize', 10, 'MarkerFaceColor', 'r');
end
xlabel('Cycle Number');
ylabel('Remaining Capacity (%)');
title('Remaining Capacity');
legend('Remaining Capacity', 'Knee Point', '80% EOL', 'Location', 'southwest');
grid on;

saveas(gcf, 'battery_aging_components.png');

fprintf('===== Battery Aging Analysis Results =====\n\n');
fprintf('Standard Condition (T=25C, C=1, SOC 0-100%%, N/P=1.060):\n');
fprintf('  Knee Point: Cycle %d\n', knee_point);
if ~isempty(eol_idx)
    fprintf('  End of Life (80%%): Cycle %d\n', eol_idx);
end
fprintf('  Capacity Fade at cycle 1000: %.2f%%\n', Q_total(1000));
fprintf('  Capacity Fade at cycle 2000: %.2f%%\n', Q_total(2000));

fprintf('\n----- Effect of Temperature -----\n');
C = 1; SOC_avg = 0.5; DOD = 1.0; NP = 1.060;
for T = T_list
    knee = find_knee_point(n, T, C, SOC_avg, DOD, NP);
    [~, ~, Qt] = calculate_aging(n, T, C, SOC_avg, DOD, NP);
    rem_cap = 100 - Qt;
    eol = find(rem_cap <= 80, 1);
    if isempty(eol)
        eol = NaN;
    end
    fprintf('  T=%2dC: Knee=%4d, EOL=%4d, Fade@1000=%.2f%%\n', T, knee, eol, Qt(1000));
end

fprintf('\n----- Effect of C-rate -----\n');
T = 25; SOC_avg = 0.5; DOD = 1.0; NP = 1.060;
for C = C_list
    knee = find_knee_point(n, T, C, SOC_avg, DOD, NP);
    [~, ~, Qt] = calculate_aging(n, T, C, SOC_avg, DOD, NP);
    rem_cap = 100 - Qt;
    eol = find(rem_cap <= 80, 1);
    if isempty(eol)
        eol = NaN;
    end
    fprintf('  C=%.1f: Knee=%4d, EOL=%4d, Fade@1000=%.2f%%\n', C, knee, eol, Qt(1000));
end

fprintf('\n----- Effect of N/P Ratio -----\n');
T = 25; C = 1; SOC_avg = 0.5; DOD = 1.0;
for NP = NP_list
    knee = find_knee_point(n, T, C, SOC_avg, DOD, NP);
    [~, ~, Qt] = calculate_aging(n, T, C, SOC_avg, DOD, NP);
    rem_cap = 100 - Qt;
    eol = find(rem_cap <= 80, 1);
    if isempty(eol)
        eol = NaN;
    end
    fprintf('  N/P=%.3f: Knee=%4d, EOL=%4d, Fade@1000=%.2f%%\n', NP, knee, eol, Qt(1000));
end