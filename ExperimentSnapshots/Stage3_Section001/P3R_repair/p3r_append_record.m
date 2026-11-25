function records = p3r_append_record(records, rec)
expected = fieldnames(p3r_empty_records());
if ~isstruct(records) || ~isequal(fieldnames(records), expected)
    error('P3R:InvalidRecordArray', 'Record array does not match the fixed P-3R schema.');
end
if ~isstruct(rec) || ~isscalar(rec) || ~isequal(fieldnames(rec), expected)
    error('P3R:InvalidRecord', 'Record does not match the fixed P-3R schema.');
end
records(end + 1, 1) = rec;
end