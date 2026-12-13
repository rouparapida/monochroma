
function fish_prompt
    set -l last_status $status
    set -l dir (prompt_pwd)
    set -l branch ""
    set -l user "$USER"

    # get git branch
    if command git rev-parse --is-inside-work-tree >/dev/null 2>&1
        set branch (command git branch --show-current 2>/dev/null)
    end

    # user segment
    set_color --background=brblack brwhite
    printf ' %s ' $user

    # directory separator
    set_color --background=white brblack
    printf ''

    # directory segment
    set_color --background=white black
    printf ' %s ' $dir

    if test -n "$branch"
        # git separator
        set_color --background=black white
        printf ''

        # git segment
        set_color --background=black brwhite
        printf '  %s ' $branch

        # end separator
        set_color --background=normal black
        printf ''
    else
        # end separator
        set_color --background=normal white
        printf ''
    end

    set_color --reset

    # show error code
    if test $last_status -ne 0
        set_color --bold brwhite
        printf ' [%s]' $last_status
        set_color --reset
    end

    # command line
    printf '\n'
    set_color --bold brwhite
    printf '❯ '
    set_color --reset
end
