--
-- XXL-JOB
-- Copyright (c) 2015-present, xuxueli.
--
-- xxl-job 2.5.0 升级至 3.3.2，适用于已按 2.5.0 版本 tables_xxl_job.dmsql.sql 初始化的数据库
-- 达梦 DM8
--

-- —————————————————————— 结构变更 ——————————————————

-- 用户表：密码字段加长，新增登录token
ALTER TABLE xxl_job_user
    MODIFY password VARCHAR(100) NOT NULL;

ALTER TABLE xxl_job_user
    ADD COLUMN token VARCHAR(100) DEFAULT NULL;

COMMENT ON COLUMN xxl_job_user.password IS '密码加密信息';
COMMENT ON COLUMN xxl_job_user.token IS '登录token';

-- —————————————————————— 用户密码 ——————————————————

-- 3.3.2 起密码由 MD5 改为 SHA-256 存储，旧密码无法换算，只能重置。
-- 仍使用默认密码 123456 的账号，在此转换为新的默认密码（仍为 123456），登录后请及时修改。
UPDATE xxl_job_user
SET password = '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92'
WHERE password = 'e10adc3949ba59abbe56e057f20f883e';

-- 使用过自定义密码的账号升级后无法登录，需按账号逐个重置为默认密码 123456，登录后请及时修改。示例如下，使用时去掉注释：
-- UPDATE xxl_job_user SET password = '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92' WHERE username = 'admin';

-- —————————————————————— 示例数据（可按需跳过） ——————————————————

SET IDENTITY_INSERT xxl_job_group ON;
INSERT INTO xxl_job_group (id, app_name, title, address_type, address_list, update_time)
SELECT 2, 'xxl-job-executor-sample-ai', 'AI执行器Sample', 0, NULL, SYSDATE
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM xxl_job_group WHERE id = 2);
SET IDENTITY_INSERT xxl_job_group OFF;

SET IDENTITY_INSERT xxl_job_info ON;
INSERT INTO xxl_job_info (id, job_group, job_desc, add_time, update_time, author, alarm_email,
                         schedule_type, schedule_conf, misfire_strategy, executor_route_strategy,
                         executor_handler, executor_param, executor_block_strategy, executor_timeout,
                         executor_fail_retry_count, glue_type, glue_source, glue_remark, glue_updatetime,
                         child_jobid)
SELECT 2, 2, 'Ollama示例任务01', SYSDATE, SYSDATE, 'XXL', '', 'NONE', '',
       'DO_NOTHING', 'FIRST', 'ollamaJobHandler', '{
    "input": "慢SQL问题分析思路",
    "prompt": "你是一个研发工程师，擅长解决技术类问题。",
    "model": "qwen3:0.6b"
}', 'SERIAL_EXECUTION', 0, 0, 'BEAN', '', 'GLUE代码初始化', SYSDATE, ''
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM xxl_job_info WHERE id = 2);
INSERT INTO xxl_job_info (id, job_group, job_desc, add_time, update_time, author, alarm_email,
                         schedule_type, schedule_conf, misfire_strategy, executor_route_strategy,
                         executor_handler, executor_param, executor_block_strategy, executor_timeout,
                         executor_fail_retry_count, glue_type, glue_source, glue_remark, glue_updatetime,
                         child_jobid)
SELECT 3, 2, 'Dify示例任务', SYSDATE, SYSDATE, 'XXL', '', 'NONE', '',
       'DO_NOTHING', 'FIRST', 'difyWorkflowJobHandler', '{
    "inputs":{
        "input":"查询班级各学科前三名"
    },
    "user": "xxl-job",
    "baseUrl": "http://localhost/v1",
    "apiKey": "app-OUVgNUOQRIMokfmuJvBJoUTN"
}', 'SERIAL_EXECUTION', 0, 0, 'BEAN', '', 'GLUE代码初始化', SYSDATE, ''
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM xxl_job_info WHERE id = 3);
SET IDENTITY_INSERT xxl_job_info OFF;

COMMIT;
