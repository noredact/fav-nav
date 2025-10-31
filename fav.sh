#!/bin/bash

function fav {
  local fav_file="$HOME/.config/fav/favorite_dirs"

  # Create config directory if it doesn't exist
  mkdir -p "$(dirname "$fav_file")"

  # Load existing favorites
  local favorites=()
  if [[ -f "$fav_file" ]]; then
    mapfile -t favorites <"$fav_file"
  fi

  # List all favorites
  if [[ $# -eq 1 && "$1" == "ls" ]]; then
    if [[ ${#favorites[@]} -eq 0 ]]; then
      echo "No favorite directories set."
      return 0
    fi

    for i in "${!favorites[@]}"; do
      local idx=$((i + 1))
      local dir="${favorites[$i]}"
      if [[ -n "$dir" ]]; then
        echo "$idx: $dir"
      fi
    done
    return 0
  fi

  # Clear all favorites
  if [[ $# -eq 1 && "$1" == "clear" ]]; then
    rm -f "$fav_file"
    echo "All favorite directories cleared."
    return 0
  fi

  # Remove a specific favorite
  if [[ $# -eq 2 && "$1" == "rm" ]]; then
    local index="$2"
    if ! [[ "$index" =~ ^[0-9]+$ ]]; then
      echo "Error: Index must be a number" >&2
      return 1
    fi

    if [[ $index -le 0 || $index -gt ${#favorites[@]} || -z "${favorites[$((index - 1))]}" ]]; then
      echo "Error: No favorite with index $index" >&2
      return 1
    fi

    # Remove the favorite
    unset "favorites[$((index - 1))]"

    # Save updated favorites
    printf "%s\n" "${favorites[@]}" >"$fav_file"
    echo "Removed favorite directory #$index"
    return 0
  fi

  # If two arguments are provided, check if first is a number
  if [[ $# -eq 2 ]]; then
    local first_arg="$1"
    local second_arg="$2"

    # Check if first argument is a number (for setting specific index)
    if [[ "$first_arg" =~ ^[0-9]+$ ]]; then
      local index="$first_arg"

      local new_dir
      new_dir="$(realpath "$second_arg" 2>/dev/null)"

      # Check if the directory exists
      if [[ ! -d "$new_dir" ]]; then
        echo "Error: Directory '$second_arg' does not exist" >&2
        return 1
      fi

      # Add or update the favorite at the specified index
      while [[ ${#favorites[@]} -lt $index ]]; do
        favorites+=("")
      done

      favorites[$((index - 1))]="$new_dir"

      # Save to file
      printf "%s\n" "${favorites[@]}" >"$fav_file"

      echo "Set favorite directory #$index: $new_dir"
      cd "$new_dir" || return 1
      return 0
    fi
  fi

  # If one argument is provided
  if [[ $# -eq 1 ]]; then
    local first_arg="$1"

    # Check if it's a number (for navigation)
    if [[ "$first_arg" =~ ^[0-9]+$ ]]; then
      local index="$first_arg"

      # Navigate to existing favorite
      if [[ $index -le 0 || $index -gt ${#favorites[@]} || -z "${favorites[$((index - 1))]}" ]]; then
        echo "Error: No favorite with index $index" >&2
        echo "Use 'fav ls' to list all favorites" >&2
        return 1
      fi

      local fav_dir="${favorites[$((index - 1))]}"
      cd "$fav_dir" || return 1
      echo "Changed to favorite directory #$index: $fav_dir"
      return 0
    elif [[ "$first_arg" == "ls" || "$first_arg" == "clear" || "$first_arg" == "rm" ]]; then
      # These commands were already handled above
      return 0
    else
      # Not a number or command, assume it's a path
      local new_dir
      new_dir="$(realpath "$first_arg" 2>/dev/null)"

      # Check if the directory exists
      if [[ ! -d "$new_dir" ]]; then
        echo "Error: Directory '$first_arg' does not exist" >&2
        return 1
      fi

      # Add to favorites with auto-index
      favorites+=("$new_dir")
      printf "%s\n" "$new_dir" >>"$fav_file"
      local index=${#favorites[@]}
      echo "Added favorite directory #$index: $new_dir"
      cd "$new_dir" || return 1
      return 0
    fi
  fi

  # No arguments provided - show usage or interactively select
  if [[ ${#favorites[@]} -eq 0 ]]; then
    echo "No favorite directories set."
    read -r -p "Enter a directory path to set as favorite: " user_input

    # Handle empty input
    if [[ -z "$user_input" ]]; then
      echo "No directory specified."
      return 1
    fi

    # Expand ~ and get absolute path
    local expanded_dir
    expanded_dir=$(eval echo "$user_input")
    local abs_dir
    abs_dir="$(realpath "$expanded_dir" 2>/dev/null)"

    # Check if the directory exists
    if [[ ! -d "$abs_dir" ]]; then
      echo "Error: Directory '$user_input' does not exist" >&2
      return 1
    fi

    # Save and navigate to the new favorite
    echo "$abs_dir" >>"$fav_file"
    echo "Added favorite directory #1: $abs_dir"
    cd "$abs_dir" || return 1
    return 0
  else
    echo "Favorite directories:"
    for i in "${!favorites[@]}"; do
      local idx=$((i + 1))
      local dir="${favorites[$i]}"
      if [[ -n "$dir" ]]; then
        echo "$idx: $dir"
      fi
    done
    echo ""
    echo "Usage:"
    echo "  fav <index>                 - Navigate to favorite at index"
    echo "  fav <index> <directory>     - Set favorite at index"
    echo "  fav <directory>             - Add new favorite (auto-index)"
    echo "  fav ls                      - List all favorites"
    echo "  fav rm <index>              - Remove favorite at index"
    echo "  fav clear                   - Remove all favorites"
    return 0
  fi
}
