%% 锂电池老化模型 - 带Knee Point耦合机制
% 
% 1. SEI生长: Arrhenius温度依赖 + 平方根时间规律
% 2. Li plating: 低温显著促进, 与N/P余量耦合
% 3. Knee point: 当锂损失接近N/P余量时触发加速衰减



clc; clear; close all;

%% 参数设置
T_list = [0, 5, 10, 15, 25, 35, 45];    % 温度 (°C)
C_list = [0.5, 1, 1.5, 2, 2.5];          % C率
NP_list = [1.02, 1.04, 1.06, 1.08, 1.10, 1.15];  % N/P比
SOC_ranges = [0, 100; 0, 20; 20, 40; 40, 60; 60, 80; 80, 100; 10, 90; 25, 75];

n_max = 3000;
n = 1:n_max;
data_result = data1(); 
if data_result ~= 1 
    disp(data_result); 
    return; 
end
%% 主图: 各工况效应
figure('Position', [50, 50, 1600, 1000], 'Color', 'w');

% 图1: 温度效应
subplot(2, 3, 1);
hold on;
colors_T = jet(length(T_list));
for i = 1:length(T_list)
    T = T_list(i);
    [~, ~, Q_total] = calculate_aging_improved(n, T, 1, 0.5, 1.0, 1.060);
    plot(n, Q_total, 'LineWidth', 1.8, 'Color', colors_T(i,:));
end
xlabel('Cycle Number', 'FontSize', 11);
ylabel('Capacity Fade (%)', 'FontSize', 11);
title('Temperature Effect (C=1, N/P=1.06)', 'FontSize', 12);
legend(arrayfun(@(x) sprintf('%d°C', x), T_list, 'UniformOutput', false), ...
    'Location', 'northwest');
grid on; box on;

% 图2: C率效应
subplot(2, 3, 2);
hold on;
T = 25; SOC_avg = 0.5; DOD = 1.0; NP = 1.060;
for i = 1:length(C_list)
    C = C_list(i);
    [~, ~, Q_total] = calculate_aging_improved(n, T, C, SOC_avg, DOD, NP);
    plot(n, Q_total, 'LineWidth', 1.8);
end
xlabel('Cycle Number', 'FontSize', 11);
ylabel('Capacity Fade (%)', 'FontSize', 11);
title('C-rate Effect (T=25°C, N/P=1.06)', 'FontSize', 12);
legend(arrayfun(@(x) sprintf('C=%.1f', x), C_list, 'UniformOutput', false), ...
    'Location', 'northwest');
grid on; box on;

% 图3: N/P比效应
subplot(2, 3, 3);
hold on;
T = 25; C = 1; SOC_avg = 0.5; DOD = 1.0;
for i = 1:length(NP_list)
    NP = NP_list(i);
    [~, ~, Q_total] = calculate_aging_improved(n, T, C, SOC_avg, DOD, NP);
    plot(n, Q_total, 'LineWidth', 1.8);
end
xlabel('Cycle Number', 'FontSize', 11);
ylabel('Capacity Fade (%)', 'FontSize', 11);
title('N/P Ratio Effect (T=25°C, C=1)', 'FontSize', 12);
legend(arrayfun(@(x) sprintf('%.2f', x), NP_list, 'UniformOutput', false), ...
    'Location', 'northwest');
grid on; box on;

% 图4: SOC范围效应
subplot(2, 3, 4);
hold on;
T = 25; C = 1; NP = 1.060;
legend_str = cell(size(SOC_ranges, 1), 1);
for i = 1:size(SOC_ranges, 1)
    SOC_min = SOC_ranges(i, 1) / 100;
    SOC_max = SOC_ranges(i, 2) / 100;
    SOC_avg = (SOC_min + SOC_max) / 2;
    DOD = SOC_max - SOC_min;
    [~, ~, Q_total] = calculate_aging_improved(n, T, C, SOC_avg, DOD, NP);
    plot(n, Q_total, 'LineWidth', 1.8);
    legend_str{i} = sprintf('%d-%d%%', SOC_ranges(i,1), SOC_ranges(i,2));
end
xlabel('Cycle Number', 'FontSize', 11);
ylabel('Capacity Fade (%)', 'FontSize', 11);
title('SOC Range Effect (T=25°C, C=1)', 'FontSize', 12);
legend(legend_str, 'Location', 'northwest', 'FontSize', 8);
grid on; box on;

% 图5: 衰减组分分解
subplot(2, 3, 5);
T = 25; C = 1; SOC_avg = 0.5; DOD = 1.0; NP = 1.060;
[Q_SEI, Q_Li, Q_total] = calculate_aging_improved(n, T, C, SOC_avg, DOD, NP);
knee_point = find_knee_point_improved(n, Q_total);

hold on;
plot(n, Q_SEI, 'b-', 'LineWidth', 2);
plot(n, Q_Li, 'r-', 'LineWidth', 2);
plot(n, Q_total, 'k-', 'LineWidth', 2.5);
xline(knee_point, 'm--', 'LineWidth', 1.5);
xlabel('Cycle Number', 'FontSize', 11);
ylabel('Capacity Fade (%)', 'FontSize', 11);
title('Capacity Fade Components (T=25°C, C=1)', 'FontSize', 12);
legend('SEI Growth', 'Li Plating', 'Total', sprintf('Knee=%d', knee_point), ...
    'Location', 'northwest');
grid on; box on;

% 图6: 剩余容量
subplot(2, 3, 6);
remaining_capacity = 100 - Q_total;
plot(n, remaining_capacity, 'b-', 'LineWidth', 2);
hold on;
xline(knee_point, 'm--', 'LineWidth', 1.5);
yline(80, 'r--', 'LineWidth', 1.5);
eol_idx = find(remaining_capacity <= 80, 1);
if ~isempty(eol_idx)
    plot(eol_idx, 80, 'ro', 'MarkerSize', 10, 'MarkerFaceColor', 'r');
end
xlabel('Cycle Number', 'FontSize', 11);
ylabel('Remaining Capacity (%)', 'FontSize', 11);
title('Remaining Capacity', 'FontSize', 12);
if ~isempty(eol_idx)
    legend('Capacity', sprintf('Knee=%d', knee_point), '80% EOL', ...
        sprintf('EOL=%d', eol_idx), 'Location', 'southwest');
else
    legend('Capacity', sprintf('Knee=%d', knee_point), '80% EOL', ...
        'Location', 'southwest');
end
ylim([70, 102]);
grid on; box on;

sgtitle('Battery Aging Model with Knee Point Coupling', 'FontSize', 14, 'FontWeight', 'bold');
saveas(gcf, 'battery_aging_improved.png');

%% 打印结果汇总
fprintf('\n');
fprintf('═══════════════════════════════════════════════════════════════════\n');
fprintf('                    版电池老化模型结果汇总                      \n');
fprintf('═══════════════════════════════════════════════════════════════════\n');

fprintf('\n【标准条件】 (T=25°C, C=1, SOC=50%%, DOD=100%%, N/P=1.060)\n');
fprintf('───────────────────────────────────────────────────────────────────\n');
fprintf('  Knee Point: Cycle %d\n', knee_point);
if ~isempty(eol_idx)
    fprintf('  EOL (80%%): Cycle %d\n', eol_idx);
else
    fprintf('  EOL (80%%): > %d cycles\n', n_max);
end
fprintf('  Fade @ 500 cycles:  %.2f%%\n', Q_total(500));
fprintf('  Fade @ 1000 cycles: %.2f%%\n', Q_total(1000));
fprintf('  Fade @ 2000 cycles: %.2f%%\n', Q_total(2000));
fprintf('  Fade @ 3000 cycles: %.2f%%\n', Q_total(3000));

fprintf('\n【温度效应】 (C=1, N/P=1.060)\n');
fprintf('───────────────────────────────────────────────────────────────────\n');
fprintf('%6s %8s %8s %10s %10s %10s\n', 'T(°C)', 'Knee', 'EOL', 'Fade@500', 'Fade@1000', 'Fade@3000');
fprintf('───────────────────────── ──────────────────────────────────────────\n');
for T = T_list
    [~, ~, Qt] = calculate_aging_improved(n, T, 1, 0.5, 1.0, 1.060);
    knee = find_knee_point_improved(n, Qt);
    rem_cap = 100 - Qt;
    eol = find(rem_cap <= 80, 1);
    if isempty(eol)
        eol_str = sprintf('>%d', n_max);
    else
        eol_str = sprintf('%d', eol);
    end
    fprintf('%6d %8d %8s %10.2f %10.2f %10.2f\n', T, knee, eol_str, Qt(500), Qt(1000), Qt(3000));
end

fprintf('\n【C率效应】 (T=25°C, N/P=1.060)\n');
fprintf('───────────────────────────────────────────────────────────────────\n');
fprintf('%6s %8s %8s %10s %10s %10s\n', 'C-rate', 'Knee', 'EOL', 'Fade@500', 'Fade@1000', 'Fade@3000');
fprintf('───────────────────────────────────────────────────────────────────\n');
for C = C_list
    [~, ~, Qt] = calculate_aging_improved(n, 25, C, 0.5, 1.0, 1.060);
    knee = find_knee_point_improved(n, Qt);
    rem_cap = 100 - Qt;
    eol = find(rem_cap <= 80, 1);
    if isempty(eol)
        eol_str = sprintf('>%d', n_max);
    else
        eol_str = sprintf('%d', eol);
    end
    fprintf('%6.1f %8d %8s %10.2f %10.2f %10.2f\n', C, knee, eol_str, Qt(500), Qt(1000), Qt(3000));
end

fprintf('\n【N/P比效应】 (T=25°C, C=1)\n');
fprintf('───────────────────────────────────────────────────────────────────\n');
fprintf('%6s %8s %8s %10s %10s %10s\n', 'N/P', 'Knee', 'EOL', 'Fade@500', 'Fade@1000', 'Fade@3000');
fprintf('───────────────────────────────────────────────────────────────────\n');
for NP = NP_list
    [~, ~, Qt] = calculate_aging_improved(n, 25, 1, 0.5, 1.0, NP);
    knee = find_knee_point_improved(n, Qt);
    rem_cap = 100 - Qt;
    eol = find(rem_cap <= 80, 1);
    if isempty(eol)
        eol_str = sprintf('>%d', n_max);
    else
        eol_str = sprintf('%d', eol);
    end
    fprintf('%6.3f %8d %8s %10.2f %10.2f %10.2f\n', NP, knee, eol_str, Qt(500), Qt(1000), Qt(3000));
end

fprintf('\n═══════════════════════════════════════════════════════════════════\n');

%% ========== ==========

function [Q_SEI, Q_Li, Q_total] = calculate_aging_improved(n, T, C, SOC_avg, DOD, NP)
%CALCULATE_AGING_IMPROVED 的电池老化模型
%
% 输入:
%   n       - 循环次数向量
%   T       - 温度 (°C)
%   C       - C率
%   SOC_avg - 平均SOC (0-1)
%   DOD     - 放电深度 (0-1)
%   NP      - N/P比
%
% 输出:
%   Q_SEI   - SEI生长导致的容量衰减 (%)
%   Q_Li    - 锂沉积导致的容量衰减 (%)
%   Q_total - 总容量衰减 (%)

    SOC_avg = max(SOC_avg, 0.01);
    DOD = max(DOD, 0.01);
    
    Q_SEI = zeros(size(n));
    Q_Li = zeros(size(n));
    
    %% ============ SEI 生长模型 ============
    % Arrhenius温度依赖
    T_K = T + 273.15;
    T_ref = 298.15;  % 25°C
    Ea_SEI = 50000;  % J/mol (活化能)
    R = 8.314;       % 气体常数
    
    % 温度因子 (Arrhenius)
    k_T_SEI = exp(-Ea_SEI/R * (1/T_K - 1/T_ref));
    
    % C率因子 (高C率加速SEI)
    k_C_SEI = 1 + 0.5 * (C - 1);
    
    % SOC因子 (高SOC加速SEI)
    k_SOC_SEI = exp(0.8 * (SOC_avg - 0.5));
    
    % DOD因子
    k_DOD_SEI = DOD^0.6;
    
    % SEI系数
    a_SEI = 0.28 * k_T_SEI * k_C_SEI * k_SOC_SEI * k_DOD_SEI;
    
    % SEI生长遵循平方根规律 (扩散控制)
    Q_SEI = a_SEI * sqrt(n);
    
    %% ============ Li Plating 模型 ============
    % 低温显著促进析锂
    if T <= 0
        k_T_Li = 50.0;
        b_Li = 1.8;
    elseif T <= 10
        k_T_Li = 20.0 * exp(0.15 * (10 - T));
        b_Li = 1.5;
    elseif T <= 20
        k_T_Li = 5.0;
        b_Li = 1.3;
    elseif T <= 30
        k_T_Li = 1.0;
        b_Li = 1.2;
    else
        k_T_Li = 2.0 * exp(0.03 * (T - 30));
        b_Li = 1.3;
    end
    
    % C率因子 (高C率促进析锂)
    k_C_Li = 1 + 3.0 * max(0, C - 0.5)^1.5;
    
    % SOC因子 (高SOC促进析锂)
    k_SOC_Li = 1 + 2.0 * max(0, SOC_avg - 0.5);
    
    % DOD因子
    k_DOD_Li = DOD^0.8;
    
    % N/P余量 (%)
    NP_excess = (NP - 1.0) * 100;
    
    % 基础Li plating系数
    a_Li_base = 0.002 * k_T_Li * k_C_Li * k_SOC_Li * k_DOD_Li;
    
    %% ============ 关键: N/P耦合机制 ============
    for i = 1:length(n)
        cycle = n(i);
        
        % 当前已损失的锂 (主要来自SEI)
        Li_consumed = Q_SEI(i);
        
        % 剩余N/P余量
        remaining_margin = NP_excess - Li_consumed;
        
        % 基础Li plating
        n_norm = cycle / 1000;
        base_Li = a_Li_base * n_norm^b_Li;
        
        if remaining_margin > 3
            % 余量充足: Li plating较小
            Q_Li(i) = base_Li;
        elseif remaining_margin > 0
            % 余量减少: Li plating加速
            acceleration = 1 + 8 * ((3 - remaining_margin) / 3)^2;
            Q_Li(i) = base_Li * acceleration;
        else
            % 余量耗尽: Li plating大幅加速 (正反馈)
            acceleration = 15 + 10 * abs(remaining_margin);
            Q_Li(i) = base_Li * acceleration * (1 + 0.002 * cycle);
        end
    end
    
    % 限幅
    Q_SEI = min(max(Q_SEI, 0), 50);
    Q_Li = min(max(Q_Li, 0), 50);
    Q_total = min(Q_SEI + Q_Li, 100);
end

function knee_point = find_knee_point_improved(n, Q_total)
%FIND_KNEE_POINT_IMPROVED 使用曲率法找Knee Point
%
% 输入:
%   n       - 循环次数向量
%   Q_total - 总容量衰减向量
%
% 输出:
%   knee_point - Knee Point对应的循环次数

    % 计算一阶导数
    d1 = gradient(Q_total, n);
    
    % 计算二阶导数
    d2 = gradient(d1, n);
    
    % 曲率: k = |d2| / (1 + d1^2)^1.5
    curvature = abs(d2) ./ (1 + d1.^2).^1.5;
    
    % 跳过初始噪声，在有效范围内找最大曲率
    start_idx = 100;
    [~, max_idx] = max(curvature(start_idx:end));
    knee_idx = start_idx + max_idx - 1;
    
    knee_point = n(knee_idx);
end