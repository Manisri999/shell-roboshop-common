#!/bin/bash

source ./common.sh

app_name=mysql
check_root

dnf install mysql-server -y &>>$LOGS_FILE
VALIDATE $? "Installing mysql-server"

systemctl enable mysqld &>>$LOGS_FILE
systemctl start mysqld  
VALIDATE $? "enable and started mysql service"

#GET PSWD FROM USER
mysql_secure_installation --set-root-pass RoboShop@1
VALIDATE $? "Setting mysql root password"

print_total_time