function out = run_shocks(m, h, rngF, sh, ranges)
% Simulate from the filtered history h over rngF: all future shocks 0, then the shocks in
% struct sh (name -> size per quarter) in every quarter of each range in the cell ranges.
% Shocks are unanticipated: agents learn about the blockade quarter by quarter.
inp = h;
z = zerodb(m, rngF);
for n = fieldnames(z)'
    if startsWith(n{1}, 'res_'), inp.(n{1})(rngF) = 0; end
end
for r = ranges
    for n = fieldnames(sh)'
        inp.(n{1})(r{1}) = sh.(n{1});
    end
end
s = simulate(m, inp, rngF, 'anticipate', false);
out = dbextend(h, s);
end
