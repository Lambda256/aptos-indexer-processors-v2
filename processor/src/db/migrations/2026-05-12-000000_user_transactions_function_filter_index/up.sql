-- Upstream: replace the existing (contract_address, version) index with a composite
-- that covers all three function-filter query patterns the explorer uses:
--   1. WHERE contract_address = ?                          ORDER BY version DESC
--   2. WHERE contract_address = ? AND module_name = ?      ORDER BY version DESC
--   3. WHERE contract_address = ? AND module_name = ? AND function_name = ?
--                                                          ORDER BY version DESC
--
-- [Lambda] The CREATE INDEX for user_transactions_function_filter_index is removed.
-- Our mainnet DB does not serve these explorer queries and already runs without
-- any entry_function_contract_address index. Its user_transactions is partitioned
-- (~3.3TB), so building the index at processor startup would block writes for
-- hours, and CREATE INDEX CONCURRENTLY is not supported on a partitioned parent.
-- If the index is ever needed, build it by hand per partition
-- (CREATE INDEX ... ON ONLY, CREATE INDEX CONCURRENTLY on each partition, then
-- ALTER INDEX ... ATTACH PARTITION).

DROP INDEX IF EXISTS user_transactions_contract_info_index;
