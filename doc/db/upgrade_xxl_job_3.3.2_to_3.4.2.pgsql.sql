--
-- XXL-JOB
-- Copyright (c) 2015-present, xuxueli.
--
-- xxl-job 3.3.2 升级至 3.4.2，适用于已按 tables_xxl_job.pgsql.sql 初始化的数据库
-- PostgreSQL、金仓Kingbase（PostgreSQL兼容模式）
--

-- CREATE DATABASE xxl_job;
-- \c xxl_job;

-- —————————————————————— 结构变更 ——————————————————

-- 执行器名称长度 12 调整为 64
ALTER TABLE xxl_job_group
    ALTER COLUMN title TYPE varchar(64);

-- 注册表主键调整为 bigint
ALTER TABLE xxl_job_registry
    ALTER COLUMN id TYPE bigint;

-- 任务参数调整为 text
ALTER TABLE xxl_job_info
    ALTER COLUMN executor_param TYPE text;

ALTER TABLE xxl_job_log
    ALTER COLUMN executor_param TYPE text;

-- 调度日志索引调整
DROP INDEX I_jobid_jobgroup;
DROP INDEX I_job_id;
CREATE INDEX I_jobgroup ON xxl_job_log (job_group);
CREATE INDEX I_jobid ON xxl_job_log (job_id);

-- —————————————————————— 示例数据（可按需跳过） ——————————————————

-- 仅当任务 2 仍为内置的 Ollama 示例任务时更新
UPDATE xxl_job_info
SET job_desc       = 'Ollama示例任务',
    executor_param = '{
    "input": "Java实现二叉树层序遍历",
    "prompt": "你是一个研发工程师，擅长解决技术类问题。",
    "model": "qwen3.5:0.8b"
}'
WHERE id = 2
  AND executor_handler = 'ollamaJobHandler';

-- 新增 OpenClaw 示例任务
INSERT INTO xxl_job_info (id, job_group, job_desc, add_time, update_time, author, alarm_email,
                          schedule_type, schedule_conf, misfire_strategy, executor_route_strategy,
                          executor_handler, executor_param, executor_block_strategy, executor_timeout,
                          executor_fail_retry_count, glue_type, glue_source, glue_remark, glue_updatetime,
                          child_jobid)
SELECT 4, 2, 'OpenClaw示例任务', now(), now(), 'XXL', '', 'NONE', '',
       'DO_NOTHING', 'FIRST', 'openClawJobHandler', '{
    "input": "查看下上海今天得天气，给出出游建议",
    "prompt": "你是一个出游助手，擅长做旅游规划"
}', 'SERIAL_EXECUTION', 0, 0, 'BEAN', '', 'GLUE代码初始化', now(), ''
WHERE NOT EXISTS (SELECT 1 FROM xxl_job_info WHERE id = 4);

COMMIT;
