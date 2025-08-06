%% Randomize runs order

% Participants completed six experimental runs (two of each condition - 
% error commission, feedback processing, error observation). 
% The order of the runs was pseudo-randomized to ensure that all conditions 
% were conducted within the first three runs, helping to account for learning 
% effects.

%% 
participants_number = 10;
runs_order = [];
for p=1:participants_number

    stop = 0;
    
    while stop ~= 1
        
        rand = [Shuffle([1,2,3]) Shuffle([1,2,3])];
        
        if length(runs_order)>0
            if sum(diff(rand) == 0) == 0
                if ~ismember(rand, runs_order, 'rows')
                    stop = 1;
                end
            end
        else
            stop=1;
        end
    end
    runs_order = [runs_order; rand];

end

%% Define rectangle/diamond order

% It defines the order of the schematics presented at the beginning of each run.

rect_diam_order_all = [];
for p=1:participants_number

    runs_order_p = runs_order(p,:);
    rect_diam_order = randi([1,2]);
    
    if rect_diam_order == 1
        rect_diam_order = [1,2,1];
    else
        rect_diam_order = [2,1,2];
    end

    for r = 4:6
        if rect_diam_order(find(runs_order_p==runs_order_p(r),1)) == 1
            rect_diam_order = [rect_diam_order, 2];
        else
            rect_diam_order = [rect_diam_order, 1];
        end
    end
    
    rect_diam_order_all = [rect_diam_order_all; rect_diam_order];
    
end

%% 
save("runsOrder.mat", "runs_order");
save("rect_diam_order.mat", "rect_diam_order_all");