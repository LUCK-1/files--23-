function [Q_SEI, Q_Li, Q_total] = calculate_aging(n, T, C, SOC_avg, DOD, NP)
    SOC_avg = max(SOC_avg, 0.01);
    DOD = max(DOD, 0.01);
    
    a_t = 0.00171 * exp(0.1031 * T) + 0.0547 * exp(0.0226 * T);
    b_t = -7.367e-6 * T^2.548 + 0.8188;
    
    a_C = 0.04 * exp(0.9838 * C);
    b_C = -0.0306 * C^2.4712 + 0.8338;
    
    a_SOC = 0.1023 * exp(1.564 * SOC_avg - 0.7167 * DOD);
    b_SOC = 0.407 * (SOC_avg^0.107 + DOD^0.228);
    
    a_NP = 0.0166 * exp(1.8146 * NP);
    b_NP = -2.2116 * NP^0.0724 - 3.0178;
    
    a_SEI_base = 0.1142;
    k_t = a_t / 0.1142;
    k_C = a_C / 0.1089;
    k_SOC = a_SOC / 0.1023;
    k_NP = a_NP / 0.1142;
    
    a_SEI = 0.025 * k_t * k_C * k_SOC * k_NP;
    b_SEI = b_t;
    
    Q_SEI = a_SEI * n.^b_SEI;
    Q_SEI(Q_SEI < 0) = 0;
    Q_SEI = min(Q_SEI, 50);
    
    if T <= 5
        a_Li_T = 0.001;
        b_Li_T = 3.5;
    elseif T <= 15
        a_Li_T = 0.0005;
        b_Li_T = 3.2;
    elseif T <= 25
        a_Li_T = 0.0003;
        b_Li_T = 3.0;
    elseif T <= 35
        a_Li_T = 0.0008;
        b_Li_T = 2.8;
    else
        a_Li_T = 0.002;
        b_Li_T = 2.5;
    end
    
    k_C_Li = 1 + 2.0 * (C - 1);
    k_C_Li = max(k_C_Li, 0.5);
    
    if SOC_avg >= 0.9
        k_SOC_Li = 3.0;
    elseif SOC_avg >= 0.7
        k_SOC_Li = 2.0;
    elseif SOC_avg >= 0.5
        k_SOC_Li = 1.0;
    elseif SOC_avg >= 0.3
        k_SOC_Li = 0.5;
    else
        k_SOC_Li = 0.2;
    end
    
    k_DOD_Li = 0.5 + DOD;
    
    k_NP_Li = exp(-5.0 * (NP - 1.060));
    
    a_Li = a_Li_T * k_C_Li * k_SOC_Li * k_DOD_Li * k_NP_Li;
    b_Li = b_Li_T;
    
    n_norm = n / 1000;
    Q_Li = a_Li * n_norm.^b_Li * 100;
    Q_Li(Q_Li < 0) = 0;
    Q_Li = min(Q_Li, 50);
    
    Q_total = Q_SEI + Q_Li;
    Q_total = min(Q_total, 100);
end