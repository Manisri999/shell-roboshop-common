#!/bin/bash

source ./common.sh

check_root


cp mongo.repo /etc/yum.repos.d/mongo.repo
VALIDATE $? "Copying mongo.repo file"

dnf install mongodb-org -y &>>$LOGS_FILE
VALIDATE $? "Installing mongodb-server"

systemctl enable mongod &>>$LOGS_FILE
VALIDATE $? "Enabling mongodb-server"

systemctl start mongod &>>$LOGS_FILE
VALIDATE $? "Starting mongodb-server"

sed -i 's/127.0.0.1/0.0.0.0/g' /etc/mongod.conf
VALIDATE $? "Allowing remote connections to mongodb-server"

systemctl restart mongod 
VALIDATE $? "Restarting mongodb-server"

print_total_time()
