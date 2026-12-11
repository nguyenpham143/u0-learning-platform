-- Serves: Assignment 2, testing, self test of test.ExpectError and test.ExpectOk (plan B03 step 4).
-- Author: role A, task B03 (name filled in after B01).
-- Run: python3 tools/chay_btl2.py test test-00-selftest.sql
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
EXEC test.ExpectError
    @Case = N'Selftest 1: THROW 50001 is caught',
    @Sql = N'THROW 50001, ''x'', 1;',
    @ErrorNumber = 50001;
GO
EXEC test.ExpectOk
    @Case = N'Selftest 2: SELECT 1 raises no error',
    @Sql = N'SELECT 1 AS One;';
GO
-- A temporary procedure written like spec 5.5: it opens its own transaction,
-- fails, rolls back in CATCH and rethrows. The harness must still see 51001.
CREATE PROCEDURE #SelftestProc
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        THROW 51001, N'Selftest procedure error.', 1;
        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH;
END;
GO
EXEC test.ExpectError
    @Case = N'Selftest 3: procedure with its own transaction rethrows 51001',
    @Sql = N'EXEC #SelftestProc;',
    @ErrorNumber = 51001;
GO
-- Case 4 (ExpectError waiting for 50001 while running SELECT 1) printed FAIL and made
-- the test mode exit 1 on 4/11/2026; it was removed afterwards as plan B03 step 5 says.
-- Case 4 now checks @MessageContains (added 27/11/2026 for B06). A one-off probe outside this file
-- passed the right number 547 with a wrong constraint name and printed FAIL, so a mismatch is caught.
EXEC test.ExpectError
    @Case = N'Selftest 4: the error message names the expected constraint',
    @Sql = N'THROW 50001, ''R01: raised by CK_SELFTEST_Name.'', 1;',
    @ErrorNumber = 50001,
    @MessageContains = N'CK_SELFTEST_Name';
GO
