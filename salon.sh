#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=salon --no-align --tuples-only -c"


################### NECESSARY FUNCTIONS ##########################################

DISPLAY_SERVICES () {
  if [[ $1 ]]; then
    echo "$1"
  fi
  echo "Here are our services:"
  echo "$($PSQL "SELECT * FROM services")" | sed 's/|/) /g'
  echo -e "\nWhich one would you like?"
  read SERVICE_ID_SELECTED
  if [[ ! $SERVICE_ID_SELECTED =~ ^[0-9]+$ ]]; then
    DISPLAY_SERVICES "Please enter a valid service number!"
  else
    SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")
    if [[ -z $SERVICE_NAME ]]; then
      DISPLAY_SERVICES "That is not a valid service code"
    else
      echo "What is your phone number?"
      read CUSTOMER_PHONE
      CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")
      if [[ -z $CUSTOMER_ID ]]; then
        echo "Looks like you are a new customer here. What is your name?"
        read CUSTOMER_NAME
        INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers (phone, name) VALUES ('$CUSTOMER_PHONE', '$CUSTOMER_NAME')")
        CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")
        echo "$CUSTOMER_NAME, welcome to the Lonelise's!"
      else
        CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'")
        echo "$CUSTOMER_NAME, welcome back to the Lonelise's!"
      fi
      echo "$CUSTOMER_NAME, you selected for \"$SERVICE_NAME\"."
      echo "What time would you want to have an appointment with us?"
      read SERVICE_TIME
      INSERT_APPOINTMENT_RESULT=$($PSQL "INSERT INTO appointments (customer_id, service_id, time) VALUES ($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")
      if [[ $INSERT_APPOINTMENT_RESULT = "INSERT 0 1" ]]; then
        echo "I have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
      else
        echo "I am so sorry, something went wrong in the appointment making process. Please try again later!"
      fi
    fi
  fi
}



############################## SCRIPT STARTS HERE ################################
echo -e "\n~~~ Welcome to the Lonelise's salon ~~~\n"
DISPLAY_SERVICES



