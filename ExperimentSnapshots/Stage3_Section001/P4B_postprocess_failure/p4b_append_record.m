function records = p4b_append_record(records, rec)
expected = fieldnames(p4b_empty_records());
if ~isstruct(records) || ~isequal(fieldnames(records), expected)
    error('P4B:InvalidRecordArray', 'P-4B records do not match the fixed schema.');
end
if ~isstruct(rec) || ~isscalar(rec) || ~isequal(fieldnames(rec), expected)
    error('P4B:InvalidRecord', 'P-4B record does not match the fixed schema.');
end
records(end + 1, 1) = rec;
end