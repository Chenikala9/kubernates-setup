#!/bin/bash

read -p "Enter hostname: " hostname

sudo hostnamectl set-hostname "$hostname"

echo "Hostname changed successfully to: $hostname"
