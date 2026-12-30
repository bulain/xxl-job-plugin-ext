#
# XXL-JOB
# Copyright (c) 2015-present, xuxueli.
#
# xxl-job 3.4.2 升级至 3.5.0，适用于已按 tables_xxl_job.mysql.sql 初始化的数据库
#
#use `xxl_job`;

## —————————————————————— 结构变更 ——————————————————

# 执行器名称字段 title 调整为 name
ALTER TABLE `xxl_job_group`
    CHANGE COLUMN `title` `name` varchar(64) NOT NULL COMMENT '执行器名称';

# 新增执行器 AccessToken 字段
ALTER TABLE `xxl_job_group`
    ADD COLUMN `access_token` varchar(255) DEFAULT NULL COMMENT '执行器AccessToken' AFTER `address_list`;

# 执行器 AppName 唯一约束（执行前确认 app_name 无重复数据）
ALTER TABLE `xxl_job_group`
    ADD UNIQUE INDEX `i_app_name` (`app_name`) USING BTREE;

# 任务名称字段 job_desc 调整为 name
ALTER TABLE `xxl_job_info`
    CHANGE COLUMN `job_desc` `name` varchar(255) NOT NULL COMMENT '任务名称';

# 调度日志 alarm_status 索引
ALTER TABLE `xxl_job_log`
    ADD INDEX `i_alarm_status` (`alarm_status`);

# 告警状态注释调整
ALTER TABLE `xxl_job_log`
    MODIFY COLUMN `alarm_status` tinyint(4) NOT NULL DEFAULT '0' COMMENT '告警状态：0-默认、-1=锁定状态、1-无需告警、2-告警成功、3-告警失败';

## —————————————————————— 数据调整（可按需跳过） ——————————————————

# 为已有执行器补充默认 AccessToken，需与执行器 xxl.job.executor.accessToken 配置保持一致
UPDATE `xxl_job_group`
SET `access_token` = 'default_token'
WHERE `access_token` IS NULL;

commit;
