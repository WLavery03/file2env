#!/bin/bash

#-------------------------------------------# 
#--------------- Usage Scrawl --------------#
#-------------------------------------------# 
usage()
{
	cat << EOF
usage: $0 [-e|--env ENVIRONMENT VARIABLE] [-r|--read FILENAME] [-w|--write FILENAME] [-b|--break] [-h|--help]

This script is designed to store information read from a file in an environment variable, and write information from an environment variable into a file.

OPTIONS:
  FLAG    Parameter
  -e|--env    ENVIRONMENT VARIABLE The name of the environment variable to use (If read/write options are not specified, the script will attempt to export the environment variable)

  OPTIONAL    Parameter
  -r|--read   FILE NAME The name of the file to read into the environment variable
  -w|--write  FILE NAME The name of the file the environment variable into
  -s|--save   Add the environment variable to .bashrc
  -f|--force  Automatically overwrite files and environment variables

  OTHER
  -h|--help	Show this message
EOF
}



#-------------------------------------------# 
#------------- Error Functions -------------#
#-------------------------------------------# 
missingENV()
{
	echo "WARNING: Must set environment vaiable flag!"
	usage
	exit
}

unknownArg()
{
  echo "WARNING: Unknown argument '$1'!"
  usage
  exit
}

missingArg()
{
  echo "WARNING: The flag '$1' requires an argument!"
  usage
  exit
}

multiArg()
{
  echo "WARNING: The flag '$1' has been used multiple times!"
  usage
  exit
}

fileMissing()
{
  echo "WARNING: Cannot locate file '$1'!"
  exit
}

envVarMissing()
{
  echo "WARNING: No environment variable named '$1'!"
  exit
}

envVarExists()
{
  read -p "WARNING: The environment variable '$1' already exists! Would you like to overwrite it? (y/N) " -r
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
      exit
    fi
}

fileExists()
{  
  read -p "WARNING: The file '$1' already exists! Would you like to overwrite it? (y/N) " -r
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
      exit
    fi
}

#-------------------------------------------# 
#------------- Local Variables -------------#
#-------------------------------------------# 
ENV=''
IFILE=''
OFILE=''
SAVE=0
FORCE=0

CURRENTARG=''

ENVDATA=''

#-------------------------------------------# 
#------------- Argument Parsing ------------#
#-------------------------------------------# 
for args in "$@"; do
  if [ "$CURRENTARG" ]; then
    if [[ $args == -* ]]; then missingArg "$CURRENTARG"; fi
    case "$CURRENTARG" in 
			-e | --env)
				ENV="$args"
				;;
			-r | --read)
				IFILE="$args"
				;;
			-w | --write)
				OFILE="$args"
				;;
    esac
		CURRENTARG=''
	else
		case "$args" in
			-e | --env)
        if [ "$ENV" ]; then multiArg "-e | --env"; fi
				CURRENTARG="$args"
				;;
			-r | --read)
        if [ "$IFILE" ]; then multiArg "-r | --read"; fi
				CURRENTARG="$args"
				;;
			-w | --write)
        if [ "$OFILE" ]; then multiArg "-w | --write"; fi
				CURRENTARG="$args"
				;;
      -s | --save)
        if [ "$SAVE" -eq 1 ]; then multiArg "-s | --save"; fi
        SAVE=1
        ;;
			-f | --force)
        if [ "$FORCE" -eq 1 ]; then multiArg "-f | --force"; fi
				FORCE=1
			  ;;
      -h | --help)
				usage
				exit
				;;
			*)
        unknownArg "$args"
				usage
				exit
				;;
		esac
	fi
done

if [ ! "$ENV" ]; then missingENV; fi
if [ "$CURRENTARG" ]; then missingArg "$CURRENTARG"; fi


#-------------------------------------------# 
#------------ File Save Function -----------#
#-------------------------------------------# 
fileSave()
{
  LINENUM=0
  if grep -wq "export $1" ~/.bashrc; then
    sed -i "/export $1=*/d" ~/.bashrc
  fi
  echo "export $1='$2'" >> ~/.bashrc
  echo "Remember to run source ~/.bashrc"
}


#-------------------------------------------# 
#---------- Read into Environment ----------#
#-------------------------------------------# 
if [ "$IFILE" ]; then
  if [ ! -f $IFILE ]; then fileMissing "$IFILE"; fi
  if printenv "$ENV" > /dev/null && [ $FORCE -eq 0 ]; then envVarExists "$ENV"; fi
  ENVDATA=$(cat "$IFILE" | sed ':a;N;$!ba;s/\n/@@NL@@/g' )
  if [ $SAVE -eq 0 ]; then echo "$ENV=$ENVDATA"
  elif [ $SAVE -eq 1 ]; then fileSave "$ENV" "$ENVDATA";
  else unknownArg "$SAVE";
  fi
else
  if ! printenv "$ENV" > /dev/null; then envVarMissing "$ENV"; fi
  ENVDATA="$(printenv "$ENV")"
fi


#-------------------------------------------# 
#--------- Write out of Environment --------#
#-------------------------------------------#
if [ "$OFILE" ]; then
  if [ -f $OFILE ] && [ $FORCE -eq 0 ]; then fileExists "$OFILE"; fi
  if ! printenv "$ENV" > /dev/null; then envVarMissing "$ENV"; fi
  printf "%s" "${!ENV}" | sed 's/@@NL@@/\n/g' >| "$OFILE"
fi

if [ ! "$IFILE" ] && [ ! "$OFILE" ]; then
  printenv "$ENV"
fi
