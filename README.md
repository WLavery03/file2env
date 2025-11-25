# file2env
A small bash script designed to store files in environment variables, as well as turning environment variables into files.

## Installation
file2env utilizes the linux bash console, and as such currently only works on linux systems.

To install, run:

```
$   git clone https://github.com/WLavery03/file2env.git
```

From there, you can run the file in the local directory:

```
$   ./file2env.sh
```
...or you can add the file to your system's PATH environment variable.

## Usage

The usage page for file2env may also be found by running:

```
$   ./file2env.sh [-h | --help]
```

### Command Arguments:
#### Environment Variable

To use file2env, you must provide the name of an environment variable that you wish to read/write to using the "env" flag:

```
$   ./file2env.sh [-e | --env ENVIRONMENT_VARIABLE]
```

If the environment variable does not exist, a new one will be made.

When you run this command without any additional flags, the script will attempt to print the value of the environment variable to the terminal, and if the environment variable doesn't exist, it will print nothing. For example, running:

```
$   ./file2env.sh -e PWD 
```

will print your present working directory. On the other hand, running:

```
$   ./file2env.sh -e TOTALLY_REAL_ENVIRONMENT_VARIABLE
```
will print nothing (unless you do have an environment variable named such for whatever reason).

#### Read

The read flag is used to read the contents of a specified file and save it inside of the environment variable:

```
$   ./file2env.sh [-r | --read FILENAME]
```

If the file is not in your current working directory, use the file directory in place of the file name.

If you run file2env with the read flag, by default the script will simply print a string to the screen in the format of an environment variable. If you wish to automatically add the environment variable to your ".bashrc" file, you will need to use the [save](#save) flag

#### Write

The write flag is used to write the value of an environment variable to a designated file:

```
$   ./file2env [-w | --write FILENAME]
```

*Note: If FILENAME already exists, you will be prompted to overwrite it.*

Once again, if the file you want to save to is not in the current working directory, use the file directory instead of the file name.

#### Save

The save flag can be used in addition to the [read](#read) flag to automatically save the environment variable in "~/.bashrc":

```
$   ./file2env [-s | --save]
```

By default, using the read flag will print the environment variable. This is useful if you want to export from a seperate source, or if you want to add the environment variable to the environment file so that the whole system can see it.

However, if you want to save the environment variable to .bashrc anyway, the save flag will do that. It will also remind you to run the source command on .bashrc, as if you don't the environment variable wont appear.

#### Force

Some operations (i.e. --env and --write) may try to overwrite existing data. It will prompt you with a warning message that requires a manual input. If you don't want to manually input yes or no, and you are fine with the script overwritting automatically, you can use the force flag:

```
$   ./file2env [-f | --force]
```

You should only use this flag if you are **absolutely sure** that nothing important is potentially being modified.

## Contributions
<a href="https://github.com/WLavery03">
    <img src="https://github.com/WLavery03.png" width=50 height=50 style="border-radius: 50%">
</a>

---

[![License](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)
