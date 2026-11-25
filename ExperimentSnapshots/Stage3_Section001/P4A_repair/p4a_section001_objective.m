function [cost, effectiveX] = p4a_section001_objective(rawX, lb, ub, evaluatorFcn, callsAlreadyMade, maxCalls)
% P-4A fixture adapter. It only calls the evaluator handle supplied by its caller.
validateattributes(rawX, {'numeric'}, {'vector', 'numel', 4, 'real', 'finite'});
validateattributes(lb, {'numeric'}, {'vector', 'numel', 4, 'real', 'finite'});
validateattributes(ub, {'numeric'}, {'vector', 'numel', 4, 'real', 'finite'});
rawX = double(rawX(:)');
lb = double(lb(:)');
ub = double(ub(:)');
assert(all(rawX >= lb & rawX <= ub), 'P4A:RawOutOfBounds', 'PSO rawX is outside the approved bounds.');
effectiveX = round(rawX);
assert(all(effectiveX == round(effectiveX) & effectiveX >= lb & effectiveX <= ub), ...
    'P4A:EffectiveOutOfBounds', 'Rounded effectiveX is not a legal integer vector.');
p4a_assert_budget(callsAlreadyMade, maxCalls);
assert(isa(evaluatorFcn, 'function_handle'), 'P4A:InvalidEvaluator', ...
    'P-4A requires an explicit fixture evaluator function handle.');
cost = evaluatorFcn(effectiveX);
validateattributes(cost, {'numeric'}, {'scalar', 'real', 'finite', 'nonnegative'});
cost = double(cost);
end