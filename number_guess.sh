#!/bin/bash

# --Database helper--
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# --Get or create user--
echo "Enter your username:"
read USERNAME

# --Look for user in database--
USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")

# --If user doesn't exist--
if [[ -z $USER_ID ]]
then
  # --Insert new user (no RETURNING, just a plain insert)--
  $PSQL "INSERT INTO users(username) VALUES('$USERNAME')" > /dev/null

  # --Get the new user's id--
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")

  echo "Welcome, $USERNAME! It looks like this is your first time here."
else
  # --Get games played and best game--
  GAMES_PLAYED=$($PSQL "SELECT COUNT(*) FROM games WHERE user_id=$USER_ID")
  BEST_GAME=$($PSQL "SELECT MIN(guesses) FROM games WHERE user_id=$USER_ID")

  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# --Generate secret number between 1 and 1000--
SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))

# --Start game--
echo "Guess the secret number between 1 and 1000:"

NUMBER_OF_GUESSES=0

while true
do
  read GUESS

  # --Validate integer--
  if ! [[ $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
    continue
  fi

  # --Count the guess--
  (( NUMBER_OF_GUESSES++ ))

  # --Compare guess to secret number--
  if [[ $GUESS -lt $SECRET_NUMBER ]]
  then
    echo "It's higher than that, guess again:"
  elif [[ $GUESS -gt $SECRET_NUMBER ]]
  then
    echo "It's lower than that, guess again:"
  else
    # --Correct guess: save game and congrats--
    $PSQL "INSERT INTO games(user_id, guesses, secret_number) VALUES($USER_ID, $NUMBER_OF_GUESSES, $SECRET_NUMBER)" > /dev/null
    echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"
    break
  fi
done
 
