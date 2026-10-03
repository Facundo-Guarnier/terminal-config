#---------- Guarnold -----------
#-- Oh-my-posh (el tema vive en este mismo repo: ../shell/omp.sh)
# readlink -f resuelve el symlink: sirve aunque este archivo este enlazado como ~/.bashrc.
_omp_init="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../shell/omp.sh"
[ -f "$_omp_init" ] && . "$_omp_init"
unset _omp_init
#-- Oh-my-posh

#-- Alias o atajos de comandos
alias k='kubectl'
echo -e "\nkubectl get pod,service,deployment,statefulset,cm,secret,ep,ingress,pvc,pv -owide"
alias ka='kubectl get pod,service,deployment,statefulset,cm,secret,ep,ingress,pvc,pv -owide'
echo -e "kubectl get ...todo... -> $ ka \n"

alias su='sudo su'
alias la='ls -laF'
#-- Alias o atajos de comandos

#-- Facilitar busqueda
bind '"\e[B": history-search-forward'
bind '"\e[A": history-search-backward'
#-- Facilitar busqueda


#--------- Default ------------