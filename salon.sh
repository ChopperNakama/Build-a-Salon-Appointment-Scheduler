#!/bin/bash
#Salon sevicios y clientes
PSQL="psql --username=freecodecamp --dbname=salon -A -t -c"

MAIN_MENU() {
  if [[ $1 ]]
  then 
    echo  -e "\n$1" 
  fi

  GET_SERVICES
  APPOINTMENT
}

GET_SERVICES() {
  GET_SERVICES=$($PSQL "SELECT * FROM services")
    echo "$GET_SERVICES" | while IFS='|' read SERVICE_ID SERVICE
    do
      echo "$SERVICE_ID) $SERVICE"
    done
}
APPOINTMENT() {
  read SERVICE_ID_SELECTED
  GET_SERVICE_ID=$($PSQL "SELECT service_id FROM services WHERE service_id=$SERVICE_ID_SELECTED")
  if [[ -z $GET_SERVICE_ID ]]
  then
    MAIN_MENU "Elija un servicio disponible"
  else
    echo -e "\nTELEFONO:"
    read CUSTOMER_PHONE
    GET_CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
    if [[ -z $GET_CUSTOMER_ID ]]
    then
      echo -e "\nNOMBRE:"
      read CUSTOMER_NAME
      INSERT_CUSTOMER=$($PSQL "INSERT INTO customers(phone,name) VALUES('$CUSTOMER_PHONE','$CUSTOMER_NAME')")
      GET_CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
    fi
    echo -e "\nTIEMPO:"
    read SERVICE_TIME
    CREATE_APPOINTMENT=$($PSQL "INSERT INTO appointments(customer_id,service_id,time) VALUES($GET_CUSTOMER_ID,$GET_SERVICE_ID,'$SERVICE_TIME')") 
    #Obtener el nombre del servicio
    GET_SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$GET_SERVICE_ID")
    #Obtener el nombre del cliente
    GET_CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE customer_id=$GET_CUSTOMER_ID")
    #Mensaje de exito
    echo -e "\nI have put you down for a $GET_SERVICE_NAME at $SERVICE_TIME, $GET_CUSTOMER_NAME."
  fi
}

MAIN_MENU 

