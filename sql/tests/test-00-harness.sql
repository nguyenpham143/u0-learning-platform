-- Serves: Assignment 2, testing, schema test with test.ExpectError and test.ExpectOk (spec 10).
-- Author: role A, task B03 (name filled in after B01).
-- Run: loaded by python3 tools/chay_btl2.py test before each test file
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
IF SCHEMA_ID(N'test') IS NULL EXEC (N'CREATE SCHEMA test');
GO
-- Runs @Sql inside a transaction, catches the error, rolls everything back,
-- then prints PASS when the error number is @ErrorNumber and FAIL otherwise.
-- @MessageContains is optional. When given, the error message must also contain it, usually a
-- constraint name, because every CHECK and FOREIGN KEY raises the same number 547.
CREATE OR ALTER PROCEDURE test.ExpectError
    @Case NVARCHAR(200),
    @Sql NVARCHAR(MAX),
    @ErrorNumber INT,
    @MessageContains NVARCHAR(400) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Got INT = NULL, @Message NVARCHAR(4000) = NULL;
    BEGIN TRANSACTION;
    BEGIN TRY
        EXEC sys.sp_executesql @Sql;
    END TRY
    BEGIN CATCH
        SELECT @Got = ERROR_NUMBER(), @Message = ERROR_MESSAGE();
    END CATCH;
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

    DECLARE @Expected NVARCHAR(500) = CONCAT(@ErrorNumber,
        CASE WHEN @MessageContains IS NULL THEN N'' ELSE CONCAT(N' naming ', @MessageContains) END);
    IF @Got = @ErrorNumber AND (@MessageContains IS NULL OR CHARINDEX(@MessageContains, @Message) > 0)
        PRINT CONCAT(N'PASS: ', @Case);
    ELSE IF @Got IS NULL
        PRINT CONCAT(N'FAIL: ', @Case, N' (expected ', @Expected, N', got no error)');
    ELSE
        PRINT CONCAT(N'FAIL: ', @Case, N' (expected ', @Expected, N', got ', @Got, N': ', @Message, N')');
END;
GO
-- Same as test.ExpectError, but PASS means @Sql ran without any error.
CREATE OR ALTER PROCEDURE test.ExpectOk
    @Case NVARCHAR(200),
    @Sql NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Got INT = NULL, @Message NVARCHAR(4000) = NULL;
    BEGIN TRANSACTION;
    BEGIN TRY
        EXEC sys.sp_executesql @Sql;
    END TRY
    BEGIN CATCH
        SELECT @Got = ERROR_NUMBER(), @Message = ERROR_MESSAGE();
    END CATCH;
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

    IF @Got IS NULL
        PRINT CONCAT(N'PASS: ', @Case);
    ELSE
        PRINT CONCAT(N'FAIL: ', @Case, N' (expected no error, got ', @Got, N': ', @Message, N')');
END;
GO
