#!/bin/bash

ITEMS=(
	n8n
)

if [ "${CHECKOUT}" = 1 ]; then
	for item in "${ITEMS[@]}"; do
      echo "Checkout into master $item: ";
      git -C ../"$item" checkout --force
      git -C ../"$item" checkout master
      printf "\n"
  done
fi

for item in "${ITEMS[@]}"; do
  echo "Pulling $item: ";
  git -C ../"$item" pull || git clone git@github.com:n8n-io/"$item".git ../"$item"
  printf "\n"
done
