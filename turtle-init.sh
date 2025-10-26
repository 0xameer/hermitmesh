hsh_setup() {
  local hsh_home="${pwd}/.hsh"

  mkdir -p ${hsh_home}

  printf "[INFO] Creating hsh config"
  printf ':set -XOverloadedStrings\n:set prompt "\u03bb> "\n:set +m\nimport Turtle\nimport Prelude hiding (FilePath)' > ${hsh_home}/.ghci
  printf "\n[INFO] hsh setup done"
}

hsh_extend() {
  local hsh_home="${HOME}/.hsh" \
	  command=${1}

  printf "\n[INFO] Creating function for command %-25s" "${command}"
  printf "\n%1\$s = \\\cl -> shell (\"%1\$s \" <> cl) empty\n%1\$s' = \\\cl -> shell (\"%1\$s \" <> cl)" ${command} >> ${hsh_home}/.ghci
}

hsh_init() (
  local hsh_home="${HOME}/.hsh"

  hsh_setup

  while getopts "e:" option; do
  case ${option} in
  e) hsh_extend ${OPTARG}
  esac
  done

  cd ${hsh_home}
  stack ghci
)

alias hsh=hsh_init
