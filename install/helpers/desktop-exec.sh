# The program an Exec= value actually runs.
#
# A desktop file may quote a path and may start with env(1) plus NAME=value
# assignments. Cutting at the first space launches env, or keeps the quotes and
# finds nothing. Field codes (%u, %U, %f, ...) are arguments, not the program.
#
# Sets DESKTOP_EXEC_PROGRAM and DESKTOP_EXEC_ENV. DESKTOP_EXEC_PROGRAM is empty
# when the line names no program.

desktop_exec_parse() {
  local LC_ALL=C line=$1 i=0 n=${#1} ch quoted=0 escaped=0 token=""
  local -a tokens=()

  DESKTOP_EXEC_PROGRAM=""
  DESKTOP_EXEC_ENV=()

  while (( i < n )); do
    ch=${line:i:1}
    if (( escaped )); then
      token+=$ch
      escaped=0
    elif [[ $ch == '\' ]]; then
      escaped=1
    elif [[ $ch == '"' ]]; then
      quoted=$((1 - quoted))
    elif (( !quoted )) && [[ $ch == [[:space:]] ]]; then
      if [[ -n $token ]]; then
        tokens+=("$token")
        token=""
      fi
    else
      token+=$ch
    fi
    i=$((i + 1))
  done
  if [[ -n $token ]]; then
    tokens+=("$token")
  fi

  (( ${#tokens[@]} )) || return 0
  i=0
  if [[ ${tokens[0]##*/} == "env" ]]; then
    i=1
    while (( i < ${#tokens[@]} )); do
      token=${tokens[i]}
      if [[ ! $token =~ ^[A-Za-z_][A-Za-z0-9_]*= ]]; then
        break
      fi
      DESKTOP_EXEC_ENV+=("$token")
      i=$((i + 1))
    done
  fi
  if (( i >= ${#tokens[@]} )); then
    return 0
  fi
  token=${tokens[i]}
  if [[ $token == %? || $token == "%%" ]]; then
    return 0
  fi
  DESKTOP_EXEC_PROGRAM=$token
}
