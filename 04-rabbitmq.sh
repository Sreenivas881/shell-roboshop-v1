
#!/bin/bash

user_id=$(id -u)

logs_folder="/var/log/roboshop"
logs_file="${logs_folder}/$(basename "$0").log"

R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"

if [ "$user_id" -ne 0 ]; then
    echo "Please run this script with sudo access."
    exit 1
fi

mkdir -p "$logs_folder"

timestamp() {
    date "+%F %T"
}

validate() {
    if [ "$1" -ne 0 ]; then
        echo -e "$(timestamp) [ERROR] $2 .. ${R}FAILED${N}" | tee -a "$logs_file"
        exit 1
    else
        echo -e "$(timestamp) [INFO] $2 .. ${G}SUCCESS${N}" | tee -a "$logs_file"
    fi
}

echo "$(timestamp) [INFO] ==== Script started Execution ====" | tee -a "$logs_file"

# Install prerequisites and RabbitMQ
dnf install -y logrotate &>> "$logs_file"
validate $? "Installing logrotate"

dnf install -y erlang rabbitmq-server &>> "$logs_file"
validate $? "Installing Erlang and RabbitMQ"

# Enable and start RabbitMQ
systemctl enable --now rabbitmq-server &>> "$logs_file"
validate $? "Starting and Enabling RabbitMQ Server"

# Create or update RoboShop RabbitMQ user
# Replace the placeholder with your own private password.
if rabbitmqctl list_users | grep -q '^roboshop[[:space:]]'; then
    rabbitmqctl change_password roboshop 'CHANGE_THIS_TO_A_PRIVATE_PASSWORD' &>> "$logs_file"
else
    rabbitmqctl add_user roboshop 'CHANGE_THIS_TO_A_PRIVATE_PASSWORD' &>> "$logs_file"
fi
validate $? "Creating or updating RabbitMQ user"

# Set permissions
rabbitmqctl set_permissions -p / roboshop ".*" ".*" ".*" &>> "$logs_file"
validate $? "Setting RabbitMQ permissions"

# RabbitMQ health check
rabbitmq-diagnostics ping &>> "$logs_file"
validate $? "RabbitMQ health check"

echo "$(timestamp) [INFO] Time taken $SECONDS seconds" | tee -a "$logs_file"
echo "$(timestamp) [INFO] ==== Script completed Execution ====" | tee -a "$logs_file"

