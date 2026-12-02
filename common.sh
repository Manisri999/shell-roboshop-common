#!/bin/bash

USERID=$(id -u)
LOGS_FOLDER="/var/log/shell-roboshop"
LOGS_FILE="$LOGS_FOLDER/$0.log"
R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"
SCRIPT_DIR=$(pwd)
START_TIME=$(date "+%s")
MONGODB_HOST=mongodb.manisrilabs.online
MYSQL_HOST=mysql.manisrilabs.online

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

nodejs_setup(){
    dnf module disable nodejs -y &>>$LOGS_FILE
    VALIDATE $? "Disabling nodejs module"

    dnf module enable nodejs:20 -y &>>$LOGS_FILE
    VALIDATE $? "Enabling nodejs:20 module"

    dnf install nodejs -y &>>$LOGS_FILE
    VALIDATE $? "Installing nodejs"

    npm install &>>$LOGS_FILE
    VALIDATE $? "Installing nodejs dependencies"
}

java_setup(){
    dnf install maven -y &>>$LOGS_FILE
    VALIDATE $? "Installing maven"

    cd /app 
    mvn clean package &>>$LOGS_FILE
    VALIDATE $? "Building ${app_name} service"

    mv target/${app_name}-1.0.jar ${app_name}.jar 
    VALIDATE $? "Renaming ${app_name} jar file"

}

python_setup(){
    dnf install python3 gcc python3-devel -y &>>$LOGS_FILE
    VALIDATE $? "Installing Python3 and dependencies"

    cd /app 
    pip3 install -r requirements.txt &>>$LOGS_FILE
    VALIDATE $? "Installing python dependencies"

}

app_setup(){

    id roboshop &>>$LOGS_FILE
    if [ $? -ne 0 ]; then
        echo "roboshop user does not exist. Creating roboshop user..."
        useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>>$LOGS_FILE
        VALIDATE $? "Creating roboshop user"
    else
        echo -e "roboshop user already exists. Skipping user creation... $Y SKIPPING $N"
    fi


    mkdir -p /app 
    VALIDATE $? "Creating /app directory"

    curl -o /tmp/$app_name.zip https://roboshop-artifacts.s3.amazonaws.com/$app_name-v3.zip &>>$LOGS_FILE
    VALIDATE $? "Downloading $app_name zip file"

    cd /app 
    VALIDATE $? "Changing directory to /app"

    rm -rf /app/* &>>$LOGS_FILE
    VALIDATE $? "Removing existing files in /app"

    unzip /tmp/$app_name.zip &>>$LOGS_FILE
    VALIDATE $? "Unzipping $app_name zip file"
}

systemd_setup() {
    cp $SCRIPT_DIR/$app_name.service /etc/systemd/system/$app_name.service
    VALIDATE $? "Copying $app_name.service file"

    systemctl daemon-reload
    systemctl enable $app_name  &>>$LOGS_FILE
    systemctl start $app_name
    VALIDATE $? "Starting AND enabling $app_name service"

}


app_restart() {
    systemctl restart $app_name
    VALIDATE $? "Restarting $app_name service"
}
print_total_time(){
    
    END_TIME=$(date "+%s")
    TOTAL_TIME=$((END_TIME-START_TIME))
    echo -e "$(date "+%Y-%m-%d %H:%M:%S")| Total time taken to execute the script is $TOTAL_TIME seconds." | tee -a $LOGS_FILE
}