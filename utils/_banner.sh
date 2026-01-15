#!/bin/bash
#
# Print banner art.

#######################################
# Print a board. 
# Globals:
#   BG_BROWN
#   NC
#   WHITE
#   CYAN_LIGHT
#   RED
#   GREEN
#   YELLOW
# Arguments:
#   None
#######################################
print_banner() {
  clear


printf "${GREEN}";
printf "######   ######   ######       ######   ######   ##  ##   ##  ##   ######   ######    #####   ######\n";
printf "##  ##   ##  ##   ##  ##       ##       ##  ##   ### ##   ##  ##   ##       ##  ##   ##       ##    \n";
printf "##  ##   ##  ##   ######       ##       ##  ##   ######   ##  ##   ####     ######    #####   ####  \n";
printf "######   ######   ##           ##       ##  ##   ## ###    ####    ##       ##  ##       ##   ##    \n";
printf "##  ##   ##  ##   ##           ##       ##  ##   ##  ##    ##      ##       ##  ##       ##   ##    \n";
printf "##  ##   ##  ##   ##           ######   ######   ##  ##    ##      ######   ##  ##   #####    ######\n";

printf "\n"

printf "Suporte: contato@zapconverse.com\n"
printf "Website: https://zapconverse.com\n"
printf "2025 @ ZapConverse - Todos os direitos reservados\n"



  printf "${NC}";

  printf "\n"
}
