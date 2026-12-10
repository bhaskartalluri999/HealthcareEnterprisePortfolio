# SQL performance lab

1. In SSMS enable **Include Actual Execution Plan** (Ctrl+M).
2. Run the baseline query in `03-performance-and-indexes.sql`.
3. Record logical reads and CPU/elapsed time from the Messages tab.
4. Create the indexes and run the optimized query.
5. Compare operator choices (scan/seek, key lookup, sort), estimated vs actual rows,
   logical reads, CPU, and elapsed time.
6. Repeat with representative test volume; the four seed rows are for functional validation,
   not meaningful benchmarking.

Do not claim a specific percentage improvement without measurements from your own environment.
For larger test data, generate synthetic rows in a separate disposable database and avoid
production/member information.
