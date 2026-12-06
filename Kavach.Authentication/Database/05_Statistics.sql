-- ============================================================================
-- Kavach Authentication - Database Statistics and Maintenance
-- SQL Server
-- ============================================================================
-- This script provides database statistics, index information, and maintenance.
-- ============================================================================

PRINT '========================================';
PRINT 'Kavach Authentication - Database Statistics';
PRINT '========================================';
PRINT '';

-- ============================================================================
-- Display Database Size Information
-- ============================================================================
PRINT 'DATABASE SIZE INFORMATION:';
PRINT '========================================';

SELECT 
	'Total Size' as 'Information',
	CAST(SUM(size) * 8.0 / 1024 as DECIMAL(15, 2)) + ' MB' as 'Size'
FROM sys.database_files;

PRINT '';

-- ============================================================================
-- Display Table Row Counts
-- ============================================================================
PRINT 'TABLE STATISTICS:';
PRINT '========================================';

DECLARE @TableName NVARCHAR(128);
DECLARE @RowCount INT;

DECLARE TableCursor CURSOR FOR
SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES 
WHERE TABLE_SCHEMA = 'dbo' AND TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;

OPEN TableCursor;
FETCH NEXT FROM TableCursor INTO @TableName;

WHILE @@FETCH_STATUS = 0
BEGIN
	SELECT @RowCount = COUNT(*) FROM INFORMATION_SCHEMA.TABLES t 
	INNER JOIN sys.objects o ON t.TABLE_NAME = o.[name]
	WHERE t.TABLE_SCHEMA = 'dbo' AND t.TABLE_NAME = @TableName;

	-- Actual row count
	DECLARE @SQL NVARCHAR(MAX) = 'SELECT @RowCount = COUNT(*) FROM [' + @TableName + ']';
	EXEC sp_executesql @SQL, N'@RowCount INT OUTPUT', @RowCount OUTPUT;

	PRINT @TableName + ': ' + CAST(@RowCount as NVARCHAR(10)) + ' rows';

	FETCH NEXT FROM TableCursor INTO @TableName;
END

CLOSE TableCursor;
DEALLOCATE TableCursor;

PRINT '';

-- ============================================================================
-- Display Index Information
-- ============================================================================
PRINT 'INDEX INFORMATION:';
PRINT '========================================';

SELECT 
	t.name as 'Table Name',
	i.name as 'Index Name',
	i.type_desc as 'Index Type'
FROM sys.indexes i
INNER JOIN sys.tables t ON i.object_id = t.object_id
WHERE t.schema_id = SCHEMA_ID('dbo')
AND i.name IS NOT NULL
ORDER BY t.name, i.name;

PRINT '';

-- ============================================================================
-- Display Foreign Key Relationships
-- ============================================================================
PRINT 'FOREIGN KEY RELATIONSHIPS:';
PRINT '========================================';

SELECT 
	'From: ' + OBJECT_NAME(fk.parent_object_id) + '.' + COL_NAME(fk.parent_object_id, fkc.parent_column_id) +
	' -> To: ' + OBJECT_NAME(fk.referenced_object_id) + '.' + COL_NAME(fk.referenced_object_id, fkc.referenced_column_id) as 'Relationship'
FROM sys.foreign_keys fk
INNER JOIN sys.foreign_key_columns fkc ON fk.object_id = fkc.constraint_object_id
ORDER BY OBJECT_NAME(fk.parent_object_id), OBJECT_NAME(fk.referenced_object_id);

PRINT '';

-- ============================================================================
-- Display Unique Constraints
-- ============================================================================
PRINT 'UNIQUE CONSTRAINTS:';
PRINT '========================================';

SELECT 
	t.name as 'Table Name',
	i.name as 'Constraint Name',
	COL_NAME(ic.object_id, ic.column_id) as 'Column Name'
FROM sys.indexes i
INNER JOIN sys.tables t ON i.object_id = t.object_id
INNER JOIN sys.index_columns ic ON i.object_id = ic.object_id AND i.index_id = ic.index_id
WHERE t.schema_id = SCHEMA_ID('dbo')
AND i.is_unique = 1
AND i.is_primary_key = 0
ORDER BY t.name, i.name;

PRINT '';

-- ============================================================================
-- Update Statistics (Maintenance)
-- ============================================================================
PRINT 'UPDATING STATISTICS...';
PRINT '========================================';

EXEC sp_MSForEachTable 'UPDATE STATISTICS ? WITH FULLSCAN;';

PRINT 'Statistics updated successfully!';
PRINT '';

-- ============================================================================
-- Display Execution Summary
-- ============================================================================
PRINT '========================================';
PRINT 'Statistics Collection Complete!';
PRINT '========================================';
PRINT '';
PRINT 'This report includes:';
PRINT '  - Database size information';
PRINT '  - Row counts for each table';
PRINT '  - Index details';
PRINT '  - Foreign key relationships';
PRINT '  - Unique constraints';
PRINT '';
