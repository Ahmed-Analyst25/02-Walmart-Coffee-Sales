USE WalmartDatabase;

GO
CREATE OR ALTER PROCEDURE bronze.load_bronze AS
BEGIN
DECLARE @start_time DATETIME, @end_time DATETIME;
	BEGIN TRY
		PRINT '=============================================================================================';
		PRINT 'Loading Bronze Layer';
		PRINT '=============================================================================================';

		PRINT '---------------------------------------------------------------------------------------------';
		PRINT 'Loading Data Tables';
		PRINT '---------------------------------------------------------------------------------------------';

		SET @start_time = GETDATE();
		TRUNCATE TABLE bronze.index_1;
			BULK INSERT bronze.index_1
			FROM 'D:\walmart\datasets\index_1.csv'
			WITH (
				FIRSTROW = 2,
				FIELDTERMINATOR = ',',
				ROWTERMINATOR = '\n',
				TABLOCK
			);
		SET @end_time = GETDATE();
		
		PRINT '>> Load Duration : ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';


		SET @start_time = GETDATE();
		TRUNCATE TABLE bronze.index_2;
			BULK INSERT bronze.index_2
			FROM 'D:\walmart\datasets\index_2.csv'
			WITH (
				FIRSTROW = 2,
				FIELDTERMINATOR = ',',
				ROWTERMINATOR = '\n',
				TABLOCK
			);
		SET @end_time = GETDATE();
		
		PRINT '>> Load Duration : ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';

	END TRY

BEGIN CATCH
PRINT '====================================================================================================================';
PRINT 'ERROR OCCURED LOADING BRONZE LAYER';
PRINT 'Error Message : ' + ERROR_MESSAGE();
PRINT '====================================================================================================================';
END CATCH

END;

EXEC bronze.load_bronze;
