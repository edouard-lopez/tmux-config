# Run with fishtape: fishtape tests/reload.test.fish
# Uses its own tmux server and a throwaway home directory.
set root (path resolve (status dirname)/..)
set home (mktemp --directory)
set server reload-test-$fish_pid
ln -s $root/.tmux $home/.tmux

env --unset=TMUX HOME=$home tmux -L $server -f /dev/null new-session -d
# The plugins are absent here, so ignore what sourcing them prints.
env --unset=TMUX HOME=$home tmux -L $server source-file $root/.tmux.conf >/dev/null 2>&1
set binding (tmux -L $server list-keys -T prefix | string match --regex '.*prefix\s+R\s.*')
tmux -L $server kill-server
command rm -rf $home /tmp/tmux-(id -u)/$server

@test "prefix + R reloads the main configuration" (string match --quiet '*source-file*.tmux.conf*' -- "$binding") $status -eq 0
@test "prefix + R does not run the dotfiles installer" (string match --quiet '*install.sh*' -- "$binding") $status -eq 1
@test "prefix + R runs no shell command" (string match --quiet '*run-shell*' -- "$binding") $status -eq 1
for file in $root/.tmux/*.tmux
    set name (path basename $file)
    @test "prefix + R reloads $name" (string match --quiet "*/.tmux/$name*" -- "$binding") $status -eq 0
end
