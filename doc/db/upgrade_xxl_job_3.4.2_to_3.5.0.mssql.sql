--
-- XXL-JOB
-- Copyright (c) 2015-present, xuxueli.
--
-- xxl-job 3.4.2 升级至 3.5.0，适用于已按 tables_xxl_job.mssql.sql 初始化的数据库
-- SQL Server 2012+
--

-- USE xxl_job;
GO

BEGIN TRANSACTION;
GO

-- —————————————————————— 结构变更 ——————————————————

-- 执行器名称字段 title 调整为 name
EXEC sp_rename N'xxl_job_group.title', N'name', N'COLUMN';
GO

-- 新增执行器 AccessToken 字段
ALTER TABLE xxl_job_group
    ADD access_token NVARCHAR(255) NULL;
GO

-- 执行器 AppName 唯一约束（执行前确认 app_name 无重复数据）
ALTER TABLE xxl_job_group
    ADD CONSTRAINT i_app_name UNIQUE (app_name);
GO

-- 任务名称字段 job_desc 调整为 name
EXEC sp_rename N'xxl_job_info.job_desc', N'name', N'COLUMN';
GO

-- 调度日志 alarm_status 调整为有符号类型（3.5.0 锁定状态使用 -1，SQL Server TINYINT 无符号）
ALTER TABLE xxl_job_log
    ALTER COLUMN alarm_status SMALLINT NOT NULL;
GO

-- 调度日志 alarm_status 索引
CREATE INDEX i_alarm_status ON xxl_job_log (alarm_status);
GO

-- —————————————————————— 数据调整（可按需跳过） ——————————————————

-- 为已有执行器补充默认 AccessToken，需与执行器 xxl.job.executor.accessToken 配置保持一致
UPDATE xxl_job_group
SET access_token = N'default_token'
WHERE access_token IS NULL;
GO

COMMIT;
GO
