function records = p4a_append_record(records, rec)
expected = fieldnames(p4a_empty_records());
if ~isstruct(records) || ~isequal(fieldnames(records), expected)
    error('P4A:InvalidRecordArray', 'P-4A record array does not match the fixed schema.');
end
if ~isstruct(rec) || ~isscalar(rec) || ~isequal(fieldnames(rec), expected)
    error('P4A:InvalidRecord', 'P-4A record does not match the fixed schema.');
end
records(end + 1, 1) = rec;
end