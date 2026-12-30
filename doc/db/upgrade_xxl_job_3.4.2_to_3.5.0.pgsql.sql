--
-- XXL-JOB
-- Copyright (c) 2015-present, xuxueli.
--
-- xxl-job 3.4.2 升级至 3.5.0，适用于已按 tables_xxl_job.pgsql.sql 初始化的数据库
-- PostgreSQL、金仓Kingbase（PostgreSQL兼容模式）
--
-- CREATE DATABASE xxl_job;
-- \c xxl_job;

-- —————————————————————— 结构变更 ——————————————————

-- 执行器名称字段 title 调整为 name
ALTER TABLE xxl_job_group
    RENAME COLUMN title TO name;

-- 新增执行器 AccessToken 字段
ALTER TABLE xxl_job_group
    ADD COLUMN access_token varchar(255);

COMMENT ON COLUMN xxl_job_group.name IS '执行器名称';
COMMENT ON COLUMN xxl_job_group.access_token IS '执行器AccessToken';

-- 执行器 AppName 唯一约束（执行前确认 app_name 无重复数据）
ALTER TABLE xxl_job_group
    ADD CONSTRAINT i_app_name UNIQUE (app_name);

-- 任务名称字段 job_desc 调整为 name
ALTER TABLE xxl_job_info
    RENAME COLUMN job_desc TO name;

COMMENT ON COLUMN xxl_job_info.name IS '任务名称';

-- 调度日志 alarm_status 索引
CREATE INDEX i_alarm_status ON xxl_job_log (alarm_status);

-- 告警状态注释调整
COMMENT ON COLUMN xxl_job_log.alarm_status IS '告警状态：0-默认、-1=锁定状态、1-无需告警、2-告警成功、3-告警失败';

-- —————————————————————— 数据调整（可按需跳过） ——————————————————

-- 为已有执行器补充默认 AccessToken，需与执行器 xxl.job.executor.accessToken 配置保持一致
UPDATE xxl_job_group
SET access_token = 'default_token'
WHERE access_token IS NULL;

COMMIT;
