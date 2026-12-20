function [Best_pos, Best_score, Convergence_curve] = MPA_DE_CHCS(function_name,N,T)

disp('MPA-DE is optimizing your problem');

[D,fobj,ub,lb] = Select_Functions(function_name);

% DE requires at least four individuals
if N < 4
    error('Population size must be at least 4.');
end

% Initialization
X = initializationMPA(N,D,ub,lb);
fitness = zeros(N,1);

for i = 1:N
    fitness(i) = fobj(X(i,:));
end

[Best_score,idx] = min(fitness);
Best_pos = X(idx,:);

Convergence_curve = zeros(1,T);

% Parameters
F_min = 0.4; F_max = 0.9;
CR_min = 0.7; CR_max = 0.95;
beta = 1.5;
s0 = 0.05;
alpha = 0.1;
k = max(1,floor(alpha*N));

for t = 1:T
    theta = t/T;
    P_DE = theta;

    % Adaptive DE parameters
    F = F_min + (F_max-F_min)*(1-theta);
    CR = CR_min + (CR_max-CR_min)*theta;

    % Sort population and select elite individuals
    [fitness,sortIdx] = sort(fitness);
    X = X(sortIdx,:);

    Elite = X(1:k,:);
    for i = 1:N
        Xi = X(i,:);
        fi_old = fitness(i);
        %% ================= MPA UPDATE =================
        if theta < 1/3
            % Levy flight (Exploration)
            step = levyFlightMPADE(D,beta);
            S = s0*randn();
            X_mpa = Xi + S.*step.*(Best_pos-Xi);
        elseif theta < 2/3
            % Brownian motion (Transition)
            B = randn(1,D);
            X_mpa = Best_pos + B.*(Best_pos-Xi);
        else
            % Exploitation
            CF = (1-theta)^(2*theta);
            X_mpa = Best_pos + CF.*(Best_pos-Xi);
        end
        % Boundary repair of MPA candidate
        X_mpa = min(max(X_mpa,lb),ub);

        %% ================= ADAPTIVE DE =================
        if rand < P_DE
            % Select three distinct individuals excluding i
            idxs = randperm(N,3);

            while any(idxs == i)
                idxs = randperm(N,3);
            end
            Xr1 = X(idxs(1),:);
            Xr2 = X(idxs(2),:);
            Xr3 = X(idxs(3),:);

            % DE mutation
            V = Xr1 + F*(Xr2-Xr3);
            % Binomial crossover
            U = Xi;
            j_rand = randi(D);

            for j = 1:D
                if rand <= CR || j == j_rand
                    U(j) = V(j);
                end
            end
            % Boundary repair of DE candidate
            U = min(max(U,lb),ub);
            %% ===== COMPETITIVE HYBRID CANDIDATE SELECTION =====
            % Evaluate MPA and DE candidates
            fM = fobj(X_mpa);
            fU = fobj(U);
            % Select the candidate with superior fitness
            if fU < fM
                X_new = U;
            else
                X_new = X_mpa;
            end
        else
            % Use MPA candidate when DE is inactive
            X_new = X_mpa;
        end
        %% ================= ELITE LEARNING =================
        X_elite = Elite(randi(k),:);
        r = rand;
        X_new = X_new + theta*r.*(X_elite-X_new);
        %% ================= BOUNDARY CHECK =================
        X_new = min(max(X_new,lb),ub);
        %% ================= GREEDY SELECTION =================
        new_fit = fobj(X_new);
        if new_fit < fi_old
            X(i,:) = X_new;
            fitness(i) = new_fit;
        end
        % Update global best
        if fitness(i) < Best_score
            Best_score = fitness(i);
            Best_pos = X(i,:);
        end
    end
    Convergence_curve(t) = Best_score;
end
end