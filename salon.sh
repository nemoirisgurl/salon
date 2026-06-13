#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=salon -t -A -c "

# list all services
SERVICE_MENU() {
  echo -e "$1"
  # list all services
  $PSQL  "SELECT * FROM services" | while IFS=" | " read ID SERVICE
  do
    echo $ID\) $SERVICE
  done
  SELECT_SERVICE
}

# select service
SELECT_SERVICE() {
  # select service
  read SERVICE_ID_SELECTED
  SELECT_SERVICE_RESULT=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")
  # if not found
  if [[ -z "$SELECT_SERVICE_RESULT" ]]
  then 
    # back to menu
    SERVICE_MENU "\nI could not find that service. What would you like today?"
  else
    # go to get info
    GET_CUSTOMER_INFO "$SELECT_SERVICE_RESULT"
  fi  
}

GET_CUSTOMER_INFO() {
  # ask for phone
  echo -e "\nWhat's your phone number?"
  read CUSTOMER_PHONE
  SELECT_CUSTOMER_PHONE_RESULT=$($PSQL "SELECT phone FROM customers WHERE phone = '$CUSTOMER_PHONE'")
  if [[ -z "$SELECT_CUSTOMER_PHONE_RESULT" ]]
  then
    echo -e "\nI don't have a record for that phone number, what's your name?"
    read CUSTOMER_NAME
    INSERT_NAME_RESULT=$($PSQL "INSERT INTO customers(phone, name) VALUES ('$CUSTOMER_PHONE','$CUSTOMER_NAME')")
  else
    CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'")
  fi
  echo -e "\nWhat time would you like your $1, $CUSTOMER_NAME?"
  read SERVICE_TIME
  APPOINT "$1" "$CUSTOMER_NAME" "$SERVICE_TIME"
}

APPOINT() {
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE name = '$2'")
  SERVICE_ID=$($PSQL "SELECT service_id FROM services WHERE name = '$1'")
  INSERT_APPOINTMENT_RESULT=$($PSQL "INSERT INTO appointments(customer_id,service_id,time) VALUES ($CUSTOMER_ID,$SERVICE_ID,'$3')")
  if [[ $INSERT_APPOINTMENT_RESULT == "INSERT 0 1" ]]
  then
    echo "I have put you down for a $1 at $3, $2."
  fi
}

echo -e "\n~~~~~ MY SALON ~~~~~\n"

SERVICE_MENU "Welcome to My Salon, how can I help you?\n"
