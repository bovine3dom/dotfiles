function gh --description 'Run gh without ANSI color' --wraps=gh
    if test "$argv[1]" = dash
        command gh $argv
    else
        set -lx NO_COLOR 1
        command gh $argv
    end
end
