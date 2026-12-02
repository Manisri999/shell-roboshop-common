#!/bin/bash

USERID=$(id -u)
LOGS_FOLDER="/var/log/shell-roboshop"
LOGS_FILE="$LOGS_FOLDER/$0.log"
R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"
START_TIME=$(date "+%s")

mkdir -p $LOGS_FOLDER

echo "$(date "+%Y-%m-%d %H:%M:%S")| Script started executing at $(date)" | tee -a $LOGS_FILE

check_root() {
    if [ $USERID -ne 0 ]; then
        echo -e "$R You must be root to run this script."
        exit 1
    fi
}

VALIDATE() {

    if [ $1 -ne 0 ]; then
        echo -e "$(date "+%Y-%m-%d %H:%M:%S")| $2 installation $R failed." | tee -a $LOGS_FILE
        exit 1
    else
        echo -e "$(date "+%Y-%m-%d %H:%M:%S")| $2 installed $G successfully." | tee -a $LOGS_FILE
    fi
}

print_total_time(){
    
    END_TIME=$(date "+%s")
    TOTAL_TIME=$((END_TIME-START_TIME))
    echo -e "$(date "+%Y-%m-%d %H:%M:%S")| Total time taken to execute the script is $TOTAL_TIME seconds." | tee -a $LOGS_FILE
}