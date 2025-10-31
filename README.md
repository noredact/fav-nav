# fav - Favorite Directory Navigator

A simple command-line utility to quickly navigate to your favorite directories.

This repository contains implementations for both `bash` and `fish` shells.

## Features

- Set favorite directories with an index.
- Quickly navigate to a favorite directory by its index.
- List all your favorite directories.
- Remove a specific favorite directory by its index.
- Clear all favorite directories.
- Add a new favorite directory with auto-indexing.

## Installation

### Bash

1.  Open your `.bashrc` or `.bash_profile` file in your home directory.
    ```bash
    nano ~/.bashrc
    ```
2.  Add the following line to the file:
    ```bash
    source /path/to/your/fav-command/fav.sh
    ```
    *Replace `/path/to/your/fav-command/` with the actual path to the `fav.sh` script.*
3.  Save the file and reload your shell configuration:
    ```bash
    source ~/.bashrc
    ```

### Fish

1.  Create a function file for `fav`:
    ```fish
    mkdir -p ~/.config/fish/functions
    cp /path/to/your/fav-command/fav.fish ~/.config/fish/functions/fav.fish
    ```
    *Replace `/path/to/your/fav-command/` with the actual path to the `fav.fish` script.*
2.  Your shell will automatically load the function.

## Usage

-   `fav`: Interactively select a favorite directory to navigate to, or if none are set, you will be prompted to add one.
-   `fav <index>`: Navigate to the favorite directory at the given index.
-   `fav <index> <directory>`: Set a new favorite directory at a specific index.
-   `fav <directory>`: Add a new favorite directory with auto-indexing.
-   `fav .`: Add the current working directory with auto-indexing.
-   `fav ls`: List all your favorite directories.
-   `fav rm <index>`: Remove a favorite directory by its index.
-   `fav clear`: Clear all favorite directories.