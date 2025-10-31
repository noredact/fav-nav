#!/usr/bin/env fish

function fav -d "Navigate to or set favorite directories"
    set -l fav_file ~/.config/fish/favorite_dirs

    # Create config directory if it doesn't exist
    mkdir -p (dirname $fav_file)

    # Load existing favorites
    set -l favorites
    if test -f $fav_file
        while read -l line
            set -a favorites "$line"
        end < $fav_file
    end

    # List all favorites
    if test (count $argv) -eq 1 -a "$argv[1]" = "ls"
        if test (count $favorites) -eq 0
            echo "No favorite directories set."
            return 0
        end
        
        for i in (seq (count $favorites))
            set -l dir $favorites[$i]
            if test -n "$dir"
                echo "$i: $dir"
            end
        end
        return 0
    end

    # Clear all favorites
    if test (count $argv) -eq 1 -a "$argv[1]" = "clear"
        rm -f $fav_file
        echo "All favorite directories cleared."
        return 0
    end

    # Remove a specific favorite
    if test (count $argv) -eq 2 -a "$argv[1]" = "rm"
        set -l index $argv[2]
        if not string match -qr '^[0-9]+$' $index
            echo "Error: Index must be a number" >&2
            return 1
        end
        
        if test $index -le 0 -o $index -gt (count $favorites) -o -z "$favorites[$index]"
            echo "Error: No favorite with index $index" >&2
            return 1
        end
        
        # Remove the favorite
        set -e favorites[$index]
        
        # Save updated favorites
        set -l temp_file (mktemp)
        for fav in $favorites
            if test -n "$fav"
                echo "$fav" >> $temp_file
            end
        end
        mv $temp_file $fav_file
        
        echo "Removed favorite directory #$index"
        return 0
    end

    # If two arguments are provided, check if first is a number
    if test (count $argv) -eq 2
        set -l first_arg $argv[1]
        set -l second_arg $argv[2]
        
        # Check if first argument is a number (for setting specific index)
        if string match -qr '^[0-9]+$' $first_arg
            set -l index $first_arg
            
            set -l new_dir (realpath $second_arg 2>/dev/null)
            
            # Check if the directory exists
            if not test -d "$new_dir"
                echo "Error: Directory '$second_arg' does not exist" >&2
                return 1
            end
            
            # Add or update the favorite at the specified index
            while test (count $favorites) -lt $index
                set -a favorites ""
            end
            
            set favorites[$index] "$new_dir"
            
            # Save to file
            set -l temp_file (mktemp)
            for fav in $favorites
                if test -n "$fav"
                    echo "$fav" >> $temp_file
                end
            end
            mv $temp_file $fav_file
            
            echo "Set favorite directory #$index: $new_dir"
            cd $new_dir
            return 0
        end
    end

    # If one argument is provided
    if test (count $argv) -eq 1
        set -l first_arg $argv[1]
        
        # Check if it's a number (for navigation)
        if string match -qr '^[0-9]+$' $first_arg
            set -l index $first_arg
            
            # Navigate to existing favorite
            if test $index -le 0 -o $index -gt (count $favorites) -o -z "$favorites[$index]"
                echo "Error: No favorite with index $index" >&2
                echo "Use 'fav ls' to list all favorites" >&2
                return 1
            end
            
            set -l fav_dir $favorites[$index]
            cd $fav_dir
            echo "Changed to favorite directory #$index: $fav_dir"
            return 0
        else if test "$first_arg" = "ls" -o "$first_arg" = "clear" -o "$first_arg" = "rm"
            # These commands were already handled above
            return 0
        else
            # Not a number or command, assume it's a path
            set -l new_dir (realpath $first_arg 2>/dev/null)
            
            # Check if the directory exists
            if not test -d "$new_dir"
                echo "Error: Directory '$first_arg' does not exist" >&2
                return 1
            end
            
            # Add to favorites with auto-index
            set -a favorites "$new_dir"
            printf "%s\n" $new_dir >> $fav_file
            set -l index (count $favorites)
            echo "Added favorite directory #$index: $new_dir"
            cd $new_dir
            return 0
        end
    end

    # No arguments provided - show usage or interactively select
    if test (count $favorites) -eq 0
        echo "No favorite directories set."
        echo -n "Enter a directory path to set as favorite: "
        read -l user_input

        # Handle empty input
        if test -z "$user_input"
            echo "No directory specified."
            return 1
        end

        # Expand ~ and get absolute path
        set -l expanded_dir (eval echo $user_input)
        set -l abs_dir (realpath $expanded_dir 2>/dev/null)

        # Check if the directory exists
        if not test -d "$abs_dir"
            echo "Error: Directory '$user_input' does not exist" >&2
            return 1
        end

        # Save and navigate to the new favorite
        set -a favorites "$abs_dir"
        echo "$abs_dir" >> $fav_file
        echo "Added favorite directory #1: $abs_dir"
        cd $abs_dir
        return 0
    else
        echo "Favorite directories:"
        for i in (seq (count $favorites))
            set -l dir $favorites[$i]
            if test -n "$dir"
                echo "$i: $dir"
            end
        end
        echo ""
        echo "Usage:"
        echo "  fav <index>                 - Navigate to favorite at index"
        echo "  fav <index> <directory>     - Set favorite at index"
        echo "  fav <directory>             - Add new favorite (auto-index)"
        echo "  fav ls                      - List all favorites"
        echo "  fav rm <index>              - Remove favorite at index"
        echo "  fav clear                   - Remove all favorites"
        return 0
    end
end
