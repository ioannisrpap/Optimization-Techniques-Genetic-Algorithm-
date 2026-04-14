% maximum traffic
c = [54.13, 21.56, 34.08, 49.19, 33.05, 21.84, 29.96, 24.87, ...
     47.24, 33.97, 26.89, 32.76, 39.98, 37.12, 53.83, 61.65, 59.73];

a = [ones(1,5) * 1.25, ones(1,5) * 1.5, ones(1,7)];  

t = ones(1, 17) * 5;

num_solutions = 200;  % number of population
population = create_initial_population(num_solutions, c);  % initial population

% fitness calculation
fitness = calculate_fitness(population, a, t, c);


num_generations = 50; % generaation number

for generation = 1:num_generations
    num_parents = num_solutions / 2;  
    parents = roulette_wheel_selection(fitness, num_parents, population);
    
    % crossover
    offspring = crossover(parents, c);
    
    
    population(1:num_parents, :) = parents;  % put half old parents
    population(num_parents+1:end, :) = offspring;  % replace the other half with paidia
    
    fitness = calculate_fitness(population, a, t, c);
    
    % printing best fitness vlaue
    [best_fitness, best_idx] = min(fitness);  
    disp(['Generation ', num2str(generation), ' - Best Fitness: ', num2str(best_fitness)]);
end

% creating initial calculation to be valid
function population = create_initial_population(num_solutions, c)
    population = zeros(num_solutions, 17); 
    valid_count = 0;  % counting it if it is feasible
    
    while valid_count < num_solutions
        x0 = rand(1, 17) .* c;  
        
        % fmincon was found as the best way to solve given the many
        % constraints
        [x_opt, fval] = fmincon(@objective, x0, [], [], [], [], zeros(1, 17), c, @constraints, optimset('Display', 'off'));
        
        if fval < 1e-3
            valid_count = valid_count + 1;
            population(valid_count, :) = x_opt;  
        end
    end
end

% calculating fitness
function fitness = calculate_fitness(population, a, t, c)
    T = t + (a .* population) ./ (1 - (population ./ c));  % calculate T_i
    fitness = sum(T .* population, 2);  % xalculate the fitness function
end

% Roulette Wheel 
function parents = roulette_wheel_selection(fitness, num_parents, population)
    total_fitness = sum(fitness);
    prob = fitness / total_fitness;
    cumulative_prob = cumsum(prob);
    parents = zeros(num_parents, size(population, 2)); 
    
    for i = 1:num_parents
        r = rand;  
        parent_idx = find(cumulative_prob >= r, 1, 'first');  
        parents(i, :) = population(parent_idx, :);
    end
end

% Single point crossover
function offspring = crossover(parents, c)
    num_parents = size(parents, 1);
    num_variables = size(parents, 2);
    offspring = zeros(num_parents, num_variables); 
    
    for i = 1:2:num_parents-1  
        crossover_point = randi([1, num_variables-1]); 
        
        offspring(i, :) = [parents(i, 1:crossover_point), parents(i+1, crossover_point+1:end)];
        offspring(i+1, :) = [parents(i+1, 1:crossover_point), parents(i, crossover_point+1:end)];
        
        offspring(i, :) = project_solution(offspring(i, :), c);
        offspring(i+1, :) = project_solution(offspring(i+1, :), c);
        %i project them to keep them inside boundaries
    end
end

function x_projected = project_solution(x, c)
    x_projected = min(max(x, zeros(1, length(x))), c); 
end


function f = objective(x)
    x1 = x(5) + x(6);
    x2 = x(7) + x(8);
    x3 = x(11) + x(12) + x(13) - x(8) - x(9);
    x4 = x(9) + x(10);
    
     f = (x1 + x2 + x3 + x4 - 100)^2; %to make sure traffic in first node are valid
end

function [c, ceq] = constraints(x)
    c = []; %constraints got put in the above code
    ceq = [ 
        x(1) - (x(5) + x(6));    
        x(2) - (x(7) + x(8));   
        x(4) - (x(9) + x(10));   
        x(5) - (x(16) - x(14));  
        x(6) - (x(14) + x(15) - x(7) - x(13));  
        x(3) - (x(11) + x(12) + x(13) - x(8) - x(9));  
        x(10) - (x(17) - x(11)); 
        x(17) - (100 - (x(12) + x(15) + x(16)));  % all the equality constraints 
    ];  
end
