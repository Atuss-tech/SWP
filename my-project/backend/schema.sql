/*
  ApartmentManagement SQL Server setup script.

  How to use:
  1. Open this file in SQL Server Management Studio.
  2. Run the full script with an admin SQL Server account.
  3. Start the web app and login with:
     - admin@apartment.com / Admin@123
     - manager@example.com / Admin@123
     - resident@apartment.com / Admin@123

  Default app connection in ConnectionUtil.java:
  jdbc:sqlserver://localhost:1433;databaseName=ApartmentManagement;encrypt=true;trustServerCertificate=true
  user: apartment
  pass: Apartment@123!
*/

USE [master];
GO

IF DB_ID(N'ApartmentManagement') IS NULL
BEGIN
    CREATE DATABASE [ApartmentManagement];
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = N'apartment')
BEGIN
    CREATE LOGIN [apartment]
        WITH PASSWORD = N'Apartment@123!',
        CHECK_POLICY = OFF,
        CHECK_EXPIRATION = OFF;
END
GO

USE [ApartmentManagement];
GO

IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'apartment')
BEGIN
    CREATE USER [apartment] FOR LOGIN [apartment];
END
GO

IF IS_ROLEMEMBER(N'db_owner', N'apartment') = 0
BEGIN
    ALTER ROLE [db_owner] ADD MEMBER [apartment];
END
GO

IF OBJECT_ID(N'dbo.users', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.users (
        id UNIQUEIDENTIFIER NOT NULL CONSTRAINT PK_users PRIMARY KEY,
        email NVARCHAR(255) NOT NULL,
        phone NVARCHAR(30) NULL,
        password_hash NVARCHAR(100) NOT NULL,
        first_name NVARCHAR(100) NOT NULL,
        last_name NVARCHAR(100) NOT NULL,
        role NVARCHAR(30) NOT NULL,
        status NVARCHAR(30) NOT NULL CONSTRAINT DF_users_status DEFAULT N'ACTIVE',
        two_factor_secret NVARCHAR(255) NULL,
        two_factor_enabled BIT NOT NULL CONSTRAINT DF_users_two_factor DEFAULT 0,
        last_login_at DATETIME2(0) NULL,
        last_login_ip NVARCHAR(45) NULL,
        failed_login_attempts INT NOT NULL CONSTRAINT DF_users_failed_attempts DEFAULT 0,
        account_locked_until DATETIME2(0) NULL,
        password_changed_at DATETIME2(0) NULL,
        force_logout_at DATETIME2(0) NULL,
        assigned_buildings NVARCHAR(MAX) NULL,
        created_at DATETIME2(0) NOT NULL CONSTRAINT DF_users_created_at DEFAULT SYSUTCDATETIME(),
        created_by UNIQUEIDENTIFIER NULL,
        updated_at DATETIME2(0) NULL,
        updated_by UNIQUEIDENTIFIER NULL,
        deleted_at DATETIME2(0) NULL,
        CONSTRAINT CK_users_role CHECK (role IN (N'ADMIN', N'MANAGEMENT', N'FINANCE', N'TECHNICIAN', N'GUARD', N'RESIDENT')),
        CONSTRAINT CK_users_status CHECK (status IN (N'ACTIVE', N'INACTIVE'))
    );
END
GO

IF OBJECT_ID(N'dbo.buildings', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.buildings (
        id UNIQUEIDENTIFIER NOT NULL CONSTRAINT PK_buildings PRIMARY KEY,
        code NVARCHAR(50) NOT NULL,
        name NVARCHAR(255) NOT NULL,
        address NVARCHAR(500) NULL,
        status NVARCHAR(30) NOT NULL CONSTRAINT DF_buildings_status DEFAULT N'ACTIVE',
        created_at DATETIME2(0) NOT NULL CONSTRAINT DF_buildings_created_at DEFAULT SYSUTCDATETIME(),
        created_by UNIQUEIDENTIFIER NULL,
        updated_at DATETIME2(0) NULL,
        updated_by UNIQUEIDENTIFIER NULL,
        deleted_at DATETIME2(0) NULL,
        CONSTRAINT CK_buildings_status CHECK (status IN (N'ACTIVE', N'INACTIVE'))
    );
END
GO

IF OBJECT_ID(N'dbo.floors', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.floors (
        id UNIQUEIDENTIFIER NOT NULL CONSTRAINT PK_floors PRIMARY KEY,
        building_id UNIQUEIDENTIFIER NOT NULL,
        number INT NOT NULL,
        name NVARCHAR(255) NOT NULL,
        status NVARCHAR(30) NOT NULL CONSTRAINT DF_floors_status DEFAULT N'ACTIVE',
        created_at DATETIME2(0) NOT NULL CONSTRAINT DF_floors_created_at DEFAULT SYSUTCDATETIME(),
        created_by UNIQUEIDENTIFIER NULL,
        updated_at DATETIME2(0) NULL,
        updated_by UNIQUEIDENTIFIER NULL,
        deleted_at DATETIME2(0) NULL,
        CONSTRAINT CK_floors_status CHECK (status IN (N'ACTIVE', N'INACTIVE'))
    );
END
GO

IF OBJECT_ID(N'dbo.rooms', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.rooms (
        id UNIQUEIDENTIFIER NOT NULL CONSTRAINT PK_rooms PRIMARY KEY,
        floor_id UNIQUEIDENTIFIER NOT NULL,
        code NVARCHAR(50) NOT NULL,
        name NVARCHAR(255) NOT NULL,
        area DECIMAL(10, 2) NULL,
        room_type NVARCHAR(50) NULL,
        status NVARCHAR(30) NOT NULL CONSTRAINT DF_rooms_status DEFAULT N'ACTIVE',
        created_at DATETIME2(0) NOT NULL CONSTRAINT DF_rooms_created_at DEFAULT SYSUTCDATETIME(),
        created_by UNIQUEIDENTIFIER NULL,
        updated_at DATETIME2(0) NULL,
        updated_by UNIQUEIDENTIFIER NULL,
        deleted_at DATETIME2(0) NULL,
        CONSTRAINT CK_rooms_status CHECK (status IN (N'ACTIVE', N'INACTIVE'))
    );
END
GO

IF OBJECT_ID(N'dbo.reset_tokens', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.reset_tokens (
        id UNIQUEIDENTIFIER NOT NULL CONSTRAINT PK_reset_tokens PRIMARY KEY,
        user_id UNIQUEIDENTIFIER NOT NULL,
        token_hash NVARCHAR(255) NOT NULL,
        channel NVARCHAR(20) NOT NULL,
        destination_hash NVARCHAR(255) NULL,
        expires_at DATETIME2(0) NOT NULL,
        used_at DATETIME2(0) NULL,
        revoked_at DATETIME2(0) NULL,
        request_ip NVARCHAR(45) NULL,
        user_agent NVARCHAR(500) NULL,
        created_at DATETIME2(0) NOT NULL CONSTRAINT DF_reset_tokens_created_at DEFAULT SYSUTCDATETIME()
    );
END
GO

IF OBJECT_ID(N'dbo.otp_tokens', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.otp_tokens (
        id UNIQUEIDENTIFIER NOT NULL CONSTRAINT PK_otp_tokens PRIMARY KEY,
        user_id UNIQUEIDENTIFIER NOT NULL,
        otp_hash NVARCHAR(255) NOT NULL,
        channel NVARCHAR(20) NOT NULL,
        destination_hash NVARCHAR(255) NULL,
        expires_at DATETIME2(0) NOT NULL,
        used_at DATETIME2(0) NULL,
        revoked_at DATETIME2(0) NULL,
        attempt_count INT NOT NULL CONSTRAINT DF_otp_tokens_attempt_count DEFAULT 0,
        last_attempt_at DATETIME2(0) NULL,
        request_ip NVARCHAR(45) NULL,
        created_at DATETIME2(0) NOT NULL CONSTRAINT DF_otp_tokens_created_at DEFAULT SYSUTCDATETIME()
    );
END
GO

IF OBJECT_ID(N'dbo.audit_logs', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.audit_logs (
        id UNIQUEIDENTIFIER NOT NULL CONSTRAINT PK_audit_logs PRIMARY KEY,
        entity_type NVARCHAR(50) NOT NULL,
        entity_id UNIQUEIDENTIFIER NULL,
        action NVARCHAR(50) NOT NULL,
        old_values NVARCHAR(MAX) NULL,
        new_values NVARCHAR(MAX) NULL,
        actor_id UNIQUEIDENTIFIER NULL,
        ip_address NVARCHAR(45) NULL,
        user_agent NVARCHAR(500) NULL,
        created_at DATETIME2(0) NOT NULL CONSTRAINT DF_audit_logs_created_at DEFAULT SYSUTCDATETIME()
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_floors_buildings')
    ALTER TABLE dbo.floors ADD CONSTRAINT FK_floors_buildings FOREIGN KEY (building_id) REFERENCES dbo.buildings(id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_rooms_floors')
    ALTER TABLE dbo.rooms ADD CONSTRAINT FK_rooms_floors FOREIGN KEY (floor_id) REFERENCES dbo.floors(id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_reset_tokens_users')
    ALTER TABLE dbo.reset_tokens ADD CONSTRAINT FK_reset_tokens_users FOREIGN KEY (user_id) REFERENCES dbo.users(id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_otp_tokens_users')
    ALTER TABLE dbo.otp_tokens ADD CONSTRAINT FK_otp_tokens_users FOREIGN KEY (user_id) REFERENCES dbo.users(id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_users_email_active' AND object_id = OBJECT_ID(N'dbo.users'))
    CREATE UNIQUE INDEX UX_users_email_active ON dbo.users(email) WHERE deleted_at IS NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_users_phone_active' AND object_id = OBJECT_ID(N'dbo.users'))
    CREATE UNIQUE INDEX UX_users_phone_active ON dbo.users(phone) WHERE phone IS NOT NULL AND deleted_at IS NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_buildings_code_active' AND object_id = OBJECT_ID(N'dbo.buildings'))
    CREATE UNIQUE INDEX UX_buildings_code_active ON dbo.buildings(code) WHERE deleted_at IS NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_floors_building_number_active' AND object_id = OBJECT_ID(N'dbo.floors'))
    CREATE UNIQUE INDEX UX_floors_building_number_active ON dbo.floors(building_id, number) WHERE deleted_at IS NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_rooms_code_active' AND object_id = OBJECT_ID(N'dbo.rooms'))
    CREATE UNIQUE INDEX UX_rooms_code_active ON dbo.rooms(code) WHERE deleted_at IS NULL;
GO

DECLARE @AdminId UNIQUEIDENTIFIER = '11111111-1111-1111-1111-111111111111';
DECLARE @ManagerId UNIQUEIDENTIFIER = '22222222-2222-2222-2222-222222222222';
DECLARE @ResidentId UNIQUEIDENTIFIER = '33333333-3333-3333-3333-333333333333';
DECLARE @PasswordHash NVARCHAR(100) = N'$2a$12$R/UCzT5Lo.fz.VJINYktkuwHNDBAcOOKxZf7W3j4vC03VSrgk9k9G';

IF NOT EXISTS (SELECT 1 FROM dbo.users WHERE email = N'admin@apartment.com')
BEGIN
    INSERT INTO dbo.users (
        id, email, phone, password_hash, first_name, last_name, role, status,
        two_factor_enabled, failed_login_attempts, password_changed_at,
        assigned_buildings, created_at
    )
    VALUES (
        @AdminId, N'admin@apartment.com', N'0900000001', @PasswordHash,
        N'Admin', N'System', N'ADMIN', N'ACTIVE',
        0, 0, SYSUTCDATETIME(), N'["A","B"]', SYSUTCDATETIME()
    );
END

IF NOT EXISTS (SELECT 1 FROM dbo.users WHERE email = N'manager@example.com')
BEGIN
    INSERT INTO dbo.users (
        id, email, phone, password_hash, first_name, last_name, role, status,
        two_factor_enabled, failed_login_attempts, password_changed_at,
        assigned_buildings, created_at, created_by
    )
    VALUES (
        @ManagerId, N'manager@example.com', N'0900000002', @PasswordHash,
        N'Building', N'Manager', N'MANAGEMENT', N'ACTIVE',
        0, 0, SYSUTCDATETIME(), N'["A"]', SYSUTCDATETIME(), @AdminId
    );
END

IF NOT EXISTS (SELECT 1 FROM dbo.users WHERE email = N'resident@apartment.com')
BEGIN
    INSERT INTO dbo.users (
        id, email, phone, password_hash, first_name, last_name, role, status,
        two_factor_enabled, failed_login_attempts, password_changed_at,
        assigned_buildings, created_at, created_by
    )
    VALUES (
        @ResidentId, N'resident@apartment.com', N'0900000003', @PasswordHash,
        N'Demo', N'Resident', N'RESIDENT', N'ACTIVE',
        0, 0, SYSUTCDATETIME(), N'["A"]', SYSUTCDATETIME(), @AdminId
    );
END

DECLARE @BuildingA UNIQUEIDENTIFIER = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
DECLARE @BuildingB UNIQUEIDENTIFIER = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb';
DECLARE @FloorA1 UNIQUEIDENTIFIER = 'aaaaaaaa-1111-1111-1111-aaaaaaaaaaaa';
DECLARE @FloorA2 UNIQUEIDENTIFIER = 'aaaaaaaa-2222-2222-2222-aaaaaaaaaaaa';
DECLARE @FloorB1 UNIQUEIDENTIFIER = 'bbbbbbbb-1111-1111-1111-bbbbbbbbbbbb';

IF NOT EXISTS (SELECT 1 FROM dbo.buildings WHERE code = N'A')
BEGIN
    INSERT INTO dbo.buildings (id, code, name, address, status, created_by, created_at)
    VALUES (@BuildingA, N'A', N'Building A', N'123 Nguyen Trai, District 1, Ho Chi Minh City', N'ACTIVE', @AdminId, SYSUTCDATETIME());
END

IF NOT EXISTS (SELECT 1 FROM dbo.buildings WHERE code = N'B')
BEGIN
    INSERT INTO dbo.buildings (id, code, name, address, status, created_by, created_at)
    VALUES (@BuildingB, N'B', N'Building B', N'456 Le Loi, District 1, Ho Chi Minh City', N'ACTIVE', @AdminId, SYSUTCDATETIME());
END

IF NOT EXISTS (SELECT 1 FROM dbo.floors WHERE building_id = @BuildingA AND number = 1)
BEGIN
    INSERT INTO dbo.floors (id, building_id, number, name, status, created_by, created_at)
    VALUES (@FloorA1, @BuildingA, 1, N'Floor 1', N'ACTIVE', @AdminId, SYSUTCDATETIME());
END

IF NOT EXISTS (SELECT 1 FROM dbo.floors WHERE building_id = @BuildingA AND number = 2)
BEGIN
    INSERT INTO dbo.floors (id, building_id, number, name, status, created_by, created_at)
    VALUES (@FloorA2, @BuildingA, 2, N'Floor 2', N'ACTIVE', @AdminId, SYSUTCDATETIME());
END

IF NOT EXISTS (SELECT 1 FROM dbo.floors WHERE building_id = @BuildingB AND number = 1)
BEGIN
    INSERT INTO dbo.floors (id, building_id, number, name, status, created_by, created_at)
    VALUES (@FloorB1, @BuildingB, 1, N'Floor 1', N'ACTIVE', @AdminId, SYSUTCDATETIME());
END

IF NOT EXISTS (SELECT 1 FROM dbo.rooms WHERE code = N'A-101')
BEGIN
    INSERT INTO dbo.rooms (id, floor_id, code, name, area, room_type, status, created_by, created_at)
    VALUES ('aaaaaaaa-0101-0101-0101-aaaaaaaaaaaa', @FloorA1, N'A-101', N'Apartment A-101', 65.50, N'APARTMENT', N'ACTIVE', @AdminId, SYSUTCDATETIME());
END

IF NOT EXISTS (SELECT 1 FROM dbo.rooms WHERE code = N'A-102')
BEGIN
    INSERT INTO dbo.rooms (id, floor_id, code, name, area, room_type, status, created_by, created_at)
    VALUES ('aaaaaaaa-0102-0102-0102-aaaaaaaaaaaa', @FloorA1, N'A-102', N'Apartment A-102', 72.00, N'APARTMENT', N'ACTIVE', @AdminId, SYSUTCDATETIME());
END

IF NOT EXISTS (SELECT 1 FROM dbo.rooms WHERE code = N'A-201')
BEGIN
    INSERT INTO dbo.rooms (id, floor_id, code, name, area, room_type, status, created_by, created_at)
    VALUES ('aaaaaaaa-0201-0201-0201-aaaaaaaaaaaa', @FloorA2, N'A-201', N'Apartment A-201', 80.25, N'APARTMENT', N'ACTIVE', @AdminId, SYSUTCDATETIME());
END

IF NOT EXISTS (SELECT 1 FROM dbo.rooms WHERE code = N'B-101')
BEGIN
    INSERT INTO dbo.rooms (id, floor_id, code, name, area, room_type, status, created_by, created_at)
    VALUES ('bbbbbbbb-0101-0101-0101-bbbbbbbbbbbb', @FloorB1, N'B-101', N'Apartment B-101', 68.75, N'APARTMENT', N'ACTIVE', @AdminId, SYSUTCDATETIME());
END

IF NOT EXISTS (SELECT 1 FROM dbo.audit_logs WHERE id = '99999999-9999-9999-9999-999999999999')
BEGIN
    INSERT INTO dbo.audit_logs (id, entity_type, entity_id, action, new_values, actor_id, ip_address, created_at)
    VALUES (
        '99999999-9999-9999-9999-999999999999',
        N'SYSTEM',
        NULL,
        N'SEED',
        N'{"message":"Initial sample data created"}',
        @AdminId,
        N'127.0.0.1',
        SYSUTCDATETIME()
    );
END
GO

SELECT email, phone, role, status FROM dbo.users ORDER BY role;
SELECT code, name, address, status FROM dbo.buildings ORDER BY code;
SELECT r.code, r.name, r.area, r.room_type, f.name AS floor_name, b.code AS building_code
FROM dbo.rooms r
JOIN dbo.floors f ON r.floor_id = f.id
JOIN dbo.buildings b ON f.building_id = b.id
ORDER BY r.code;
GO
