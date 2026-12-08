using LinearAlgebra, Statistics, Random, Printf

# Reduced two-variable Wong & Wang (2006) decision circuit parameters
const A_GAIN = 270.0      # (VnC)^-1
const B_THRESH = 108.0    # Hz
const D_TIME = 0.154      # s
const GAMMA = 0.641       # kinetic factor
const TAU_S = 0.100       # NMDA decay time constant (s)
const TAU_AMPA = 0.002    # AMPA noise filter time constant (s)
const I0 = 0.3255         # background input (nA)
const MU0 = 30.0          # baseline motion input (Hz)
const JA_EXT = 0.00052    # external synaptic coupling (nA/Hz)

function transfer_f(x::Float64)
    num = A_GAIN * x - B_THRESH
    abs(num) < 1e-9 && return 1.0 / D_TIME
    return num / (1.0 - exp(-D_TIME * num))
end

function simulate_trial(coh::Float64, j_self::Float64, j_cross::Float64, sigma_noise::Float64, thresh_hz::Float64, rng::AbstractRNG)
    dt = 0.0005
    t_stim_on = 0.20
    t_max = 2.50
    n_steps = Int(round(t_max / dt))
    s1 = 0.10
    s2 = 0.10
    i_eta1 = 0.0
    i_eta2 = 0.0
    sqrt_dt_ratio = sqrt(dt / TAU_AMPA)

    for step in 1:n_steps
        t = step * dt
        stim_active = t >= t_stim_on ? 1.0 : 0.0
        i_stim1 = stim_active * JA_EXT * MU0 * (1.0 + coh)
        i_stim2 = stim_active * JA_EXT * MU0 * (1.0 - coh)

        i_eta1 += (-i_eta1 * dt / TAU_AMPA) + sigma_noise * sqrt_dt_ratio * randn(rng)
        i_eta2 += (-i_eta2 * dt / TAU_AMPA) + sigma_noise * sqrt_dt_ratio * randn(rng)

        x1 = j_self * s1 - j_cross * s2 + I0 + i_stim1 + i_eta1
        x2 = j_self * s2 - j_cross * s1 + I0 + i_stim2 + i_eta2

        r1 = transfer_f(x1)
        r2 = transfer_f(x2)

        ds1 = (-s1 / TAU_S + (1.0 - s1) * GAMMA * r1) * dt
        ds2 = (-s2 / TAU_S + (1.0 - s2) * GAMMA * r2) * dt
        s1 = clamp(s1 + ds1, 0.0, 1.0)
        s2 = clamp(s2 + ds2, 0.0, 1.0)

        if stim_active > 0.5 && (r1 >= thresh_hz || r2 >= thresh_hz)
            choice = r1 >= r2 ? 1 : 2
            rt = t - t_stim_on
            return choice, rt, abs(s1 - s2)
        end
    end
    choice = s1 >= s2 ? 1 : 2
    return choice, t_max - t_stim_on, abs(s1 - s2)
end

function run_psychometric(out_csv::String)
    coherences = [0.0, 0.032, 0.064, 0.128, 0.256, 0.512]
    seeds = [11, 22, 33, 44]
    n_trials_per_seed = 250
    j_self = 0.2609
    j_cross = 0.0497
    sigma_noise = 0.02
    thresh_hz = 15.0

    open(out_csv, "w") do io
        println(io, "coherence,accuracy,mean_rt_sec,correct_rt_sec,error_rt_sec,final_asym")
        for coh in coherences
            acc_sum = 0.0
            rt_sum = 0.0
            crt_sum = 0.0
            ert_sum = 0.0
            asym_sum = 0.0
            for s in seeds
                rng = MersenneTwister(s + Int(round(coh * 10000)))
                n_corr = 0
                rts = Float64[]
                crts = Float64[]
                erts = Float64[]
                asyms = Float64[]
                for _ in 1:n_trials_per_seed
                    ch, rt, asym = simulate_trial(coh, j_self, j_cross, sigma_noise, thresh_hz, rng)
                    push!(rts, rt)
                    push!(asyms, asym)
                    if ch == 1
                        n_corr += 1
                        push!(crts, rt)
                    else
                        push!(erts, rt)
                    end
                end
                acc_sum += n_corr / n_trials_per_seed
                rt_sum += mean(rts)
                crt_sum += isempty(crts) ? NaN : mean(crts)
                ert_sum += isempty(erts) ? mean(rts) : mean(erts)
                asym_sum += mean(asyms)
            end
            ns = Float64(length(seeds))
            @printf(io, "%.4f,%.6f,%.6f,%.6f,%.6f,%.6f\n", coh, acc_sum/ns, rt_sum/ns, crt_sum/ns, ert_sum/ns, asym_sum/ns)
        end
    end
end

function run_bifurcation_grid(out_csv::String)
    j_self_grid = collect(range(0.16, 0.34; length=10))
    j_cross_grid = collect(range(0.01, 0.11; length=10))
    seeds = [101, 202, 303]
    n_trials = 40
    open(out_csv, "w") do io
        println(io, "j_self,j_cross,steady_asymmetry,regime")
        for js in j_self_grid, jc in j_cross_grid
            asym_acc = 0.0
            for s in seeds
                rng = MersenneTwister(s)
                for _ in 1:n_trials
                    _, _, asym = simulate_trial(0.0, js, jc, 0.012, 500.0, rng)
                    asym_acc += asym
                end
            end
            mean_asym = asym_acc / (length(seeds) * n_trials)
            regime = mean_asym >= 0.25 ? "WinnerTakeAll" : "Symmetric_Indecisive"
            @printf(io, "%.4f,%.4f,%.6f,%s\n", js, jc, mean_asym, regime)
        end
    end
end

function main()
    length(ARGS) < 2 && error("Usage: julia wong_wang_attractor.jl <psych_csv> <bifurc_csv>")
    run_psychometric(ARGS[1])
    run_bifurcation_grid(ARGS[2])
end

main()
