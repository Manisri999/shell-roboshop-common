#!/bin/bash

source ./common.sh

app_name=redis

check_root

dnf module disable redis -y &>>$LOGS_FILE
dnf module enable redis:7 -y &>>$LOGS_FILE
VALIDATE $? "Enabling redis module"

dnf install redis -y &>>$LOGS_FILE
VALIDATE $? "Installed redis"


sed -i -e 's/127.0.0.1/0.0.0.0/g' -e '/protected-mode/ c protected-mode no' /etc/redis/redis.conf &>>$LOGS_FILE
VALIDATE $? "Allowing remote connections to redis-server"

systemctl enable redis &>>$LOGS_FILE
systemctl start redis
VALIDATE $? "enable and started redis service"

print_total_time