alias tfi="AWS_SDK_LOAD_CONFIG=1 AWS_PROFILE=dev-terraform terraform init"
alias tfp="TF_VAR_CI=true tf plan  -parallelism=100"
alias tfa="TF_VAR_CI=true tf apply  -parallelism=100"
alias tf=terraform
(( $+commands[terraform] )) && complete -o nospace -C terraform terraform
