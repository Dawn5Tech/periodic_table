#!/bin/bash

# Set up psql variable
PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

# Check if no argument was provided
if [[ -z $1 ]]
then
  echo "Please provide an element as an argument."
  exit
fi

# Input argument
INPUT=$1

# Determine how to search (by number, symbol, or name)
if [[ $INPUT =~ ^[0-9]+$ ]]
then
  QUERY_CONDITION="atomic_number = $INPUT"
elif [[ $INPUT =~ ^[A-Z][a-z]?$ ]]
then
  QUERY_CONDITION="symbol = '$INPUT'"
else
  QUERY_CONDITION="name = '$INPUT'"
fi

# Get element info
ELEMENT_INFO=$($PSQL "SELECT atomic_number, name, symbol, type, atomic_mass, melting_point_celsius, boiling_point_celsius
FROM elements 
JOIN properties USING(atomic_number)
JOIN types USING(type_id)
WHERE $QUERY_CONDITION;")

# Check if element was found
if [[ -z $ELEMENT_INFO ]]
then
  echo "I could not find that element in the database."
  exit
fi

# Parse result
IFS="|" read ATOMIC_NUMBER NAME SYMBOL TYPE MASS MELT BOIL <<< "$ELEMENT_INFO"

# Output
echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELT celsius and a boiling point of $BOIL celsius."