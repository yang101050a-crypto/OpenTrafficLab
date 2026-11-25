function p4a_assert_budget(callsAlreadyMade, maxCalls)
validateattributes(callsAlreadyMade, {'numeric'}, {'scalar', 'integer', 'nonnegative', 'finite'});
validateattributes(maxCalls, {'numeric'}, {'scalar', 'integer', 'positive', 'finite'});
if callsAlreadyMade >= maxCalls
    error('P4A:SectionCallBudgetReached', ...
        'Call budget reached; evaluator was blocked before invocation.');
end
end