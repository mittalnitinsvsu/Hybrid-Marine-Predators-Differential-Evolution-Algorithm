function L = levyFlight(D, beta)

sigma = (gamma(1+beta) * sin(pi*beta/2) / ...
    (gamma((1+beta)/2) * beta * 2^((beta-1)/2)))^(1/beta);

u = randn(1,D) * sigma;
v = randn(1,D);

L = u ./ abs(v).^(1/beta);

end