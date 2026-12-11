IF DB_ID(N'FitLifeHub') IS NULL CREATE DATABASE [FitLifeHub];
GO
IF SUSER_ID(N'fitlife_app') IS NULL
BEGIN
  DECLARE @password nvarchar(128) = CONVERT(nvarchar(128), 0x$(PasswordHex));
  DECLARE @statement nvarchar(512) = N'CREATE LOGIN [fitlife_app] WITH PASSWORD = ' + QUOTENAME(@password, '''');
  EXEC (@statement);
END;
GO
USE [FitLifeHub];
IF USER_ID(N'fitlife_app') IS NULL CREATE USER [fitlife_app] FOR LOGIN [fitlife_app];
-- The application runs granted procedures. Older local installs granted broad table roles.
IF IS_ROLEMEMBER('db_datareader', 'fitlife_app') = 1 ALTER ROLE db_datareader DROP MEMBER [fitlife_app];
IF IS_ROLEMEMBER('db_datawriter', 'fitlife_app') = 1 ALTER ROLE db_datawriter DROP MEMBER [fitlife_app];
GO
