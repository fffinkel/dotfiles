
alias ls='ls -G'
alias s='tmux new-session -A -s main'
alias sls='tmux ls'
alias vi='vim -p'
alias woo='vim -p $(~/src/github.com/fffinkel/gerber/bin/gerber recent)'

alias jqq="jq -R '. as \$line | try (fromjson) catch \$line'"

# git!
alias b='git rev-parse --abbrev-ref HEAD'
alias ga='git add'
alias gb='git branch'
alias gci='git commit --verbose'
alias gcia='git commit --verbose --amend'
alias gciae='git commit --verbose --amend --no-edit'
alias gd='git diff'
alias gdc='git diff --cached'
alias gf='git fetch origin main'
alias gfr='git fetch origin main && git rebase origin/main'
alias grh='git reset HEAD'
alias gggg='git add . && git stash'
alias gst='git status'
alias wipush='git commit -am "wip" && git push'
alias bbbb='grb && gfr'
alias mlem='git diff $(git merge-base origin/main HEAD)..HEAD'
alias newnew='git fetch origin main && git checkout origin/main'

alias gl='git log --graph --pretty="format:%h %s"'
alias glo='git log --graph --stat'
alias glog='git log -p --graph'
alias bp='gl origin/main..'
alias bop='glo origin/main..'
alias boop='glog origin/main..'

function juicer() {
  input=$(fc -ln -1 | sed '1s/^[[:space:]]*//' | bash)
  #input=$(cat)
  echo "$input"
  if [ -z "$1" ]; then
    line_num=$(echo "$input" | wc -l)
  else
    line_num=$1
  fi
  first_column=$(echo "$input" | sed -n "${line_num}p" | awk '{print $1}')
  echo -e "\n\e[37mhere's the juice: $first_column\e[0m"
  echo -n "$first_column" > ~/.juice
}
alias juice='cat ~/.juice'

function git_rebase_branch() {
  head=$(git rev-parse --abbrev-ref HEAD)
  git pull --rebase origin $head
}
alias grb=git_rebase_branch

function git_rebase_i() {
  git rebase -i HEAD~$1
}
alias gri=git_rebase_i

function ack_in_vim() {
  vim +"Ack \"$1\" $2"
}
alias ack=ack_in_vim

function git_new_branch() {
  git fetch origin main
  git checkout -b $1 --no-track origin/main
  git push --set-upstream origin $1
}
alias gnb=git_new_branch

function git_regex_delete() {
  result=$(git branch | grep "$1")
  if [[ $result = *$'\n'* ]]; then
    echo "error, found multiple branches matching \"$1\""
    return 1
  fi
  branch=$(echo ${result/\*/} | sed 's/+//' | xargs)

  # Check if this is a worktree (starts with +)
  if [[ $result == *"+"* ]]; then
    echo "Removing worktree for branch: $branch"
    git worktree remove $branch
  fi

  git branch ${2:-\-d} $branch
}
alias gbd=git_regex_delete

function git_me_delete() {
    current_branch=$(git branch --show-current)
    echo "----> Checking out origin/main"
    git checkout origin/main
    echo "----> Deleting branch: $current_branch":w
    git branch -D "$current_branch"
}
alias gbdme=git_me_delete

function delete_this_worktree() {
    local current_branch worktree_dir ticket status_json status_name status_category force=0
    for arg in "$@"; do
        case "$arg" in
            -f|--force) force=1 ;;
            *) echo "Usage: delete_this_worktree [-f|--force]" >&2; return 1 ;;
        esac
    done
    current_branch=$(git branch --show-current)
    worktree_dir=$(basename "$(git rev-parse --show-toplevel)")
    echo "----> Current branch/worktree: $current_branch"

    if [[ "$current_branch" != "$worktree_dir" ]]; then
        echo "----> Branch '$current_branch' does not match worktree directory '$worktree_dir'" >&2
        return 1
    fi

    ticket=$(echo "$current_branch" | grep -oE '[A-Z][A-Z0-9]+-[0-9]+' | head -1)
    if [[ -z "$ticket" ]]; then
        echo "----> No Jira ticket in branch name '$current_branch'; skipping Jira check"
    else
        echo "----> Checking Jira ticket: $ticket"
        status_json=$(curl -sf \
            -u "${JIRA_EMAIL:-mattf@ziprecruiter.com}:$(op read op://Employee/jira/credential)" \
            "${JIRA_URL:-https://ziprecruiter.atlassian.net}/rest/api/3/issue/$ticket?fields=status")
        if [[ $? -ne 0 || -z "$status_json" ]]; then
            echo "----> Could not fetch $ticket from Jira" >&2
            if [[ $force -eq 1 ]]; then
                echo "----> --force given; continuing anyway"
            else
                return 1
            fi
        else
            status_name=$(echo "$status_json" | jq -r '.fields.status.name')
            status_category=$(echo "$status_json" | jq -r '.fields.status.statusCategory.key')
            if [[ "$status_category" != "done" ]]; then
                echo "----> $ticket is not closed (status: $status_name)" >&2
                if [[ $force -eq 1 ]]; then
                    echo "----> --force given; deleting anyway"
                else
                    return 1
                fi
            fi
        fi
    fi

    if [[ -n "$(git status --porcelain)" ]]; then
        echo "----> Worktree has uncommitted or untracked files:" >&2
        git status --short >&2
        return 1
    fi

    z
    echo "----> Deleting worktree for branch: $current_branch"
    git worktree remove "$current_branch" || return 1
    echo "----> Deleting branch: $current_branch"
    git branch -d "$current_branch" || return 1
    exit
}
alias byee=delete_this_worktree

function add_new_worktree {
  gnb $1
  git checkout origin/main
  git worktree add ../$1
  cd ../$1
}
alias hyee=add_new_worktree

function worktree_and_claude {
  local prompt="$*"
  local slug="${prompt// /-}"
  slug="${slug//[^a-zA-Z0-9-]/}"
  if (( ${#slug} > 60 )); then
    slug="${slug[1,61]}"
    slug="${slug%-*}"
    slug="${slug[1,60]}"
  fi
  while [[ $slug == *- ]]; do slug="${slug%-}"; done
  add_new_worktree "mattf.$slug" && claude "$prompt"
}
alias bananas='noglob worktree_and_claude'

function git_regex_checkout() {
  result=$(git branch | grep "$1")
  if [[ $result = *$'\n'* ]]; then
    echo "error, found multiple branches matching \"$1\""
    return 1
  fi
  git checkout $(echo ${result/\*/} | xargs)
}
alias gco=git_regex_checkout
alias gcom='git checkout origin/main'

function cd_regex_branch() {
  result=$(git branch | grep "^\s*+" | grep "$1")
  if [[ -z $result ]]; then
    echo "error, no worktree branches matching \"$1\""
    return 1
  fi
  if [[ $result = *$'\n'* ]]; then
    echo "error, found multiple worktree branches matching \"$1\""
    return 1
  fi
  branch=$(echo ${result/+/} | xargs)
  cd ../$branch
}
alias gcow=cd_regex_branch

function edit_conflicts() {
  vim -p $(git status | grep "both modified:" | perl -pe 's/both modified:\s*(.*)$/$1/')
}
alias ugh=edit_conflicts

function edit_modified() {
  vim -p $(git status | grep "^\s*modified:" | perl -pe 's/modified:\s*(.*)$/$1/')
}
alias work=edit_modified

open_go_coverage () {
  go test -v -run Test -coverprofile /tmp/go-cover.tmp $1
  go tool cover -html /tmp/go-cover.tmp -o /tmp/go-cover.html
  open /tmp/go-cover.html
}
alias cvr=open_go_coverage

k_namespace () {
  if [[ -z "${KNAMESPACE}" ]]; then
    kubectl $@ | tee /tmp/_last_k.out
  else
    kubectl -n $KNAMESPACE $@ | tee /tmp/_last_k.out
  fi
}
alias k=k_namespace

k_set_namespace () {
  export KNAMESPACE=$1
}
alias kns=k_set_namespace

alias _k=k_last_output_regex
function k_last_output_regex() {
  result=$(cat /tmp/_last_k.out | grep "$1")
  if [[ $result = *$'\n'* ]]; then
    out=$(echo $result | sed '1p;d' | awk '{print $1}')
  else
    out=$(echo $result | awk '{print $1}')
  fi
  >&2 echo "_k selected ouptut $out\n"
  echo $out
}
alias gco=git_regex_checkout

k_reset () {
  export KNAMESPACE=
  export KUBECONFIG=
}
alias kr=k_reset

function ugh_what_now_ffs() {
  git fetch origin main $1
  git diff $(git merge-base origin/main origin/$1)..origin/$1
}
alias ffs=ugh_what_now_ffs

function ugh_what_now() {
  git fetch origin main $1
  git log $(git merge-base origin/main origin/$1)..origin/$1
}
alias ughwhatnow=ugh_what_now

function k_logs() {
  k logs -l app.kubernetes.io/name=$1 --since=${2:-5m} --max-log-requests=10
}
alias kl=k_logs

function coco() {
  if [ -t 0 ]; then
    # No piped input, output the saved file
    cat /tmp/coco_last_output
  else
    # Piped input, process it
    input=$(cat)
    if [ -z "$1" ]; then
      line_num=$(echo "$input" | wc -l)
    else
      line_num=$(($1 + 1))  # Convert 0-indexed to 1-indexed
    fi
    result=$(echo "$input" | sed -n "${line_num}p" | awk '{print $1}')
    echo "$result" > /tmp/coco_last_output
    printf "%s" "$result" | pbcopy
    echo "$input"
    echo
    echo "Captured: $result"
  fi
}

function git_check_out_but_not_really() {
  git fetch origin $1
  git checkout origin/$1
  git checkout -b $1
}
alias gcoo=git_check_out_but_not_really


# Resume the saved Claude session in this folder, if there is one.
claude() {
  if [[ -f .claude.resume.txt ]]; then
    command claude --resume "$(cat .claude.resume.txt)" "$@"
  else
    command claude "$@"
  fi
}
