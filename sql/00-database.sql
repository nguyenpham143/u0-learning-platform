-- Serves: Assignment 2, section 1, drops and recreates database U0Learning (spec 3).
-- Author: role A, task B03 (name filled in after B01).
-- Run: python3 tools/chay_btl2.py dung
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
USE master;
GO
IF DB_ID(N'U0Learning') IS NOT NULL
BEGIN
    -- Close connections left open by the app server or an editor, otherwise DROP fails.
    ALTER DATABASE U0Learning SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE U0Learning;
END;
GO
-- The collation is fixed here so every machine compares text the same way.
CREATE DATABASE U0Learning COLLATE SQL_Latin1_General_CP1_CI_AS;
GO
-- Default value, stated because spec 8.3 relies on it.
ALTER DATABASE U0Learning SET RECURSIVE_TRIGGERS OFF;
GO
