--
-- XXL-JOB
-- Copyright (c) 2015-present, xuxueli.
--
-- xxl-job 3.3.2 升级至 3.4.2，适用于已按 tables_xxl_job.mssql.sql 初始化的数据库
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

-- 执行器名称长度 12 调整为 64
ALTER TABLE xxl_job_group
    ALTER COLUMN title NVARCHAR(64) NOT NULL;
GO

-- 注册表主键调整为 bigint；主键列改类型前须先删除主键约束，约束名为系统生成，因此动态获取
DECLARE @pk_name NVARCHAR(128);
SELECT @pk_name = name
FROM sys.key_constraints
WHERE parent_object_id = OBJECT_ID(N'xxl_job_registry')
  AND type = 'PK';
EXEC(N'ALTER TABLE xxl_job_registry DROP CONSTRAINT ' + @pk_name);

ALTER TABLE xxl_job_registry
    ALTER COLUMN id BIGINT NOT NULL;

ALTER TABLE xxl_job_registry
    ADD CONSTRAINT pk_xxl_job_registry PRIMARY KEY (id);
GO

-- 任务参数调整为 NVARCHAR(MAX)
ALTER TABLE xxl_job_info
    ALTER COLUMN executor_param NVARCHAR(MAX) NULL;
GO

ALTER TABLE xxl_job_log
    ALTER COLUMN executor_param NVARCHAR(MAX) NULL;
GO

-- 调度日志索引调整
DROP INDEX I_jobid_jobgroup ON xxl_job_log;
DROP INDEX I_job_id ON xxl_job_log;
CREATE INDEX I_jobgroup ON xxl_job_log (job_group);
CREATE INDEX I_jobid ON xxl_job_log (job_id);
GO

-- —————————————————————— 示例数据（可按需跳过） ——————————————————

-- 仅当任务 2 仍为内置的 Ollama 示例任务时更新
UPDATE xxl_job_info
SET job_desc       = N'Ollama示例任务',
    executor_param = N'{
    "input": "Java实现二叉树层序遍历",
    "prompt": "你是一个研发工程师，擅长解决技术类问题。",
    "model": "qwen3.5:0.8b"
}'
WHERE id = 2
  AND executor_handler = N'ollamaJobHandler';
GO

-- 新增 OpenClaw 示例任务
SET IDENTITY_INSERT xxl_job_info ON;

IF NOT EXISTS (SELECT 1 FROM xxl_job_info WHERE id = 4)
    INSERT INTO xxl_job_info (id, job_group, job_desc, add_time, update_time, author, alarm_email,
                               schedule_type, schedule_conf, misfire_strategy, executor_route_strategy,
                               executor_handler, executor_param, executor_block_strategy, executor_timeout,
                               executor_fail_retry_count, glue_type, glue_source, glue_remark, glue_updatetime,
                               child_jobid)
    VALUES (4, 2, N'OpenClaw示例任务', GETDATE(), GETDATE(), N'XXL', N'', N'NONE', N'',
           N'DO_NOTHING', N'FIRST', N'openClawJobHandler', N'{
    "input": "查看下上海今天得天气，给出出游建议",
    "prompt": "你是一个出游助手，擅长做旅游规划"
}', N'SERIAL_EXECUTION', 0, 0, N'BEAN', N'', N'GLUE代码初始化', GETDATE(), N'');

SET IDENTITY_INSERT xxl_job_info OFF;
GO

COMMIT;
GO
