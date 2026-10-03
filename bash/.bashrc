#---------- Guarnold -----------
#-- Oh-my-posh (el tema vive en el repo oh-my-posh-theme; ver su README)
# Busca shell/omp.sh en: $OMP_THEME_DIR, el clon en el home, o D: montado en WSL / Git Bash.
for _d in "${OMP_THEME_DIR:-}"           "$HOME/Repositorios_GitHub/tools/oh-my-posh-theme"           "/mnt/d/Repositorios_GitHub/tools/oh-my-posh-theme"           "/d/Repositorios_GitHub/tools/oh-my-posh-theme"; do
  [ -f "$_d/shell/omp.sh" ] && . "$_d/shell/omp.sh" && break
done
unset _d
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