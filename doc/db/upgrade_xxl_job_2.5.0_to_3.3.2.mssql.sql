--
-- XXL-JOB
-- Copyright (c) 2015-present, xuxueli.
--
-- xxl-job 2.5.0 升级至 3.3.2，适用于已按 2.5.0 版本 tables_xxl_job.mssql.sql 初始化的数据库
-- SQL Server 2012+
--

-- USE xxl_job;
GO

BEGIN TRANSACTION;
GO

-- —————————————————————— 结构变更 ——————————————————

-- 告警状态调整为有符号类型（锁定状态使用 -1，SQL Server TINYINT 无符号）
ALTER TABLE xxl_job_log
    ALTER COLUMN alarm_status SMALLINT NOT NULL;
GO

-- 用户表：密码字段加长，新增登录token
ALTER TABLE xxl_job_user
    ALTER COLUMN password NVARCHAR(100) NOT NULL;
GO

ALTER TABLE xxl_job_user
    ADD token NVARCHAR(100) DEFAULT NULL;
GO

EXEC sys.sp_addextendedproperty
    @level0type = N'schema', @level0name = N'dbo',
    @level1type = N'table',  @level1name = N'xxl_job_user',
    @level2type = N'column', @level2name = N'token',
    @name = N'ms_description', @value = N'登录token'
    ;
GO

-- —————————————————————— 用户密码 ——————————————————

-- 3.3.2 起密码由 MD5 改为 SHA-256 存储，旧密码无法换算，只能重置。
-- 仍使用默认密码 123456 的账号，在此转换为新的默认密码（仍为 123456），登录后请及时修改。
UPDATE xxl_job_user
SET password = '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92'
WHERE password = 'e10adc3949ba59abbe56e057f20f883e';
GO

-- 使用过自定义密码的账号升级后无法登录，需按账号逐个重置为默认密码 123456，登录后请及时修改。示例如下，使用时去掉注释：
-- UPDATE xxl_job_user SET password = '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92' WHERE username = N'admin';
-- GO

-- —————————————————————— 示例数据（可按需跳过） ——————————————————

SET IDENTITY_INSERT xxl_job_group ON;

IF NOT EXISTS (SELECT 1 FROM xxl_job_group WHERE id = 2)
    INSERT INTO xxl_job_group (id, app_name, title, address_type, address_list, update_time)
    VALUES (2, N'xxl-job-executor-sample-ai', N'AI执行器Sample', 0, NULL, GETDATE());

SET IDENTITY_INSERT xxl_job_group OFF;
GO

SET IDENTITY_INSERT xxl_job_info ON;

IF NOT EXISTS (SELECT 1 FROM xxl_job_info WHERE id = 2)
    INSERT INTO xxl_job_info (id, job_group, job_desc, add_time, update_time, author, alarm_email,
                               schedule_type, schedule_conf, misfire_strategy, executor_route_strategy,
                               executor_handler, executor_param, executor_block_strategy, executor_timeout,
                               executor_fail_retry_count, glue_type, glue_source, glue_remark, glue_updatetime,
                               child_jobid)
    VALUES (2, 2, N'Ollama示例任务01', GETDATE(), GETDATE(), N'XXL', N'', N'NONE', N'',
            N'DO_NOTHING', N'FIRST', N'ollamaJobHandler', N'{
    "input": "慢SQL问题分析思路",
    "prompt": "你是一个研发工程师，擅长解决技术类问题。",
    "model": "qwen3:0.6b"
}', N'SERIAL_EXECUTION', 0, 0, N'BEAN', N'', N'GLUE代码初始化', GETDATE(), N'');

IF NOT EXISTS (SELECT 1 FROM xxl_job_info WHERE id = 3)
    INSERT INTO xxl_job_info (id, job_group, job_desc, add_time, update_time, author, alarm_email,
                               schedule_type, schedule_conf, misfire_strategy, executor_route_strategy,
                               executor_handler, executor_param, executor_block_strategy, executor_timeout,
                               executor_fail_retry_count, glue_type, glue_source, glue_remark, glue_updatetime,
                               child_jobid)
    VALUES (3, 2, N'Dify示例任务', GETDATE(), GETDATE(), N'XXL', N'', N'NONE', N'',
            N'DO_NOTHING', N'FIRST', N'difyWorkflowJobHandler', N'{
    "inputs":{
        "input":"查询班级各学科前三名"
    },
    "user": "xxl-job",
    "baseUrl": "http://localhost/v1",
    "apiKey": "app-OUVgNUOQRIMokfmuJvBJoUTN"
}', N'SERIAL_EXECUTION', 0, 0, N'BEAN', N'', N'GLUE代码初始化', GETDATE(), N'');

SET IDENTITY_INSERT xxl_job_info OFF;
GO

COMMIT;
GO
