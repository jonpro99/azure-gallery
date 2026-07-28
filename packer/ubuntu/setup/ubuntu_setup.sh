#!/bin/bash
set +e
base() {
echo '==================================================='
echo ' Base veriables and security'
echo '==================================================='
    sed -i 's/PS1=.*/PS1=/g' ~/.bashrc
    sed -i 's/PS1=.*/PS1=/g' /etc/skel/.bashrc
    sed -i 's/PS1=.*/PS1=/g' /etc/bash.bashrc
    echo 'export PS1="\[\033[38;5;21m\][\[$(tput sgr0)\]\[\033[38;5;196m\]\u\[$(tput sgr0)\]\[\033[38;5;147m\]@\[$(tput sgr0)\]\[\033[38;5;208m\]\H\[$(tput sgr0)\]\[\033[38;5;21m\]]\[$(tput sgr0)\]\[\033[38;5;15m\]:\[$(tput sgr0)\]\[\033[38;5;112m\]\w\[$(tput sgr0)\]\[\033[38;5;15m\]:\[$(tput sgr0)\]\[\033[38;5;160m\]\\$\[$(tput sgr0)\]"' >>/etc/skel/.bashrc
    echo 'export PS1="\[\033[38;5;21m\][\[$(tput sgr0)\]\[\033[38;5;196m\]\u\[$(tput sgr0)\]\[\033[38;5;147m\]@\[$(tput sgr0)\]\[\033[38;5;208m\]\H\[$(tput sgr0)\]\[\033[38;5;21m\]]\[$(tput sgr0)\]\[\033[38;5;15m\]:\[$(tput sgr0)\]\[\033[38;5;112m\]\w\[$(tput sgr0)\]\[\033[38;5;15m\]:\[$(tput sgr0)\]\[\033[38;5;160m\]\\$\[$(tput sgr0)\]"' >>~/.bashrc
    echo 'export PS1="\[\033[38;5;21m\][\[$(tput sgr0)\]\[\033[38;5;196m\]\u\[$(tput sgr0)\]\[\033[38;5;147m\]@\[$(tput sgr0)\]\[\033[38;5;208m\]\H\[$(tput sgr0)\]\[\033[38;5;21m\]]\[$(tput sgr0)\]\[\033[38;5;15m\]:\[$(tput sgr0)\]\[\033[38;5;112m\]\w\[$(tput sgr0)\]\[\033[38;5;15m\]:\[$(tput sgr0)\]\[\033[38;5;160m\]\\$\[$(tput sgr0)\]"' >>/root/.bashrc
    echo 'export PS1="\[\033[38;5;21m\][\[$(tput sgr0)\]\[\033[38;5;196m\]\u\[$(tput sgr0)\]\[\033[38;5;147m\]@\[$(tput sgr0)\]\[\033[38;5;208m\]\H\[$(tput sgr0)\]\[\033[38;5;21m\]]\[$(tput sgr0)\]\[\033[38;5;15m\]:\[$(tput sgr0)\]\[\033[38;5;112m\]\w\[$(tput sgr0)\]\[\033[38;5;15m\]:\[$(tput sgr0)\]\[\033[38;5;160m\]\\$\[$(tput sgr0)\]"' >>/etc/bash.bashrc
}

tools() {
    set +e
echo '==================================================='
echo ' update base tools'
echo '==================================================='
    export GETOSNAME=$(cat /etc/os-release | egrep "ID=[a-z]" | cut -d '' -f1 | cut -d '=' -f2)
    if [ $GETOSNAME == "ubuntu" ]; then
    echo "NTP=10.18.28.224" >> /etc/systemd/timesyncd.conf
    apt update -y >/dev/null 2>&1
    apt install -y tcpdump unzip >/dev/null 2>&1
    apt install ubuntu-advantage-tools >/dev/null 2>&1
    sleep 2
    apt install -y git wget bind9utils net-tools >/dev/null 2>&1
    sleep 2
    apt install -y vim apt-utils lvm2 mlocate curl lsof >/dev/null 2>&1
    apt install -y jq nmap >/dev/null 2>&1
    apt install -y ntpupdate ntp >/dev/null 2>&1
    fi
}

bettermotd() {
    set +e
echo '==================================================='
echo ' Better MOTD'
echo '==================================================='
cat<<"EOF1">/usr/local/bin/dynmotd
#!/bin/bash
set +e
    PROCCOUNT=`ps -Afl | wc -l`
    PROCCOUNT=`expr $PROCCOUNT - 5`
    last=`last | head -n 2`
    NDSESSION=`cat /etc/security/limits.conf | grep "@wheel" | grep maxlogins | awk {'print $4'}`
    export DOMAIN="azure.dhe.duke.edu"
    export GETOSNAME=$(cat /etc/os-release | egrep "ID=[a-z]" | cut -d '' -f1 | cut -d '=' -f2)
    export GETOSRELEASE=$(cat /etc/os-release | grep "VERSION_ID" | cut -d '.' -f1 | cut -d '"' -f2)
    export GETHOSTNAME=$(hostname)
    export PVTIP=$(/sbin/ip -o -4 addr list eth0 | awk '{print $4}' | cut -d/ -f1)
    export myResourceGroup=$(curl -s -H Metadata:true --noproxy "*" "http://169.254.169.254/metadata/instance/compute/resourceGroupName?api-version=2019-11-01&format=text")
    black='\e[0;30m'
    red='\e[0;31m'
    green='\e[0;32m'
    yellow='\e[1;33m'
    blue='\e[0;34m'
    purp='\e[0;35m'
    cyan='\e[0;38m'
    ired='\e[0;91m'
    white='\e[0;37m'
    RESET='tput sgr0'
    IFS=$'\n'
    stop='\e[0m'
    echo -e $red
cat << "EOF"
     ____        _          _         _   _             ____ _                 _
    |  _ \ _   _| | _____  (_)_ __   | |_| |__   ___   / ___| | ___  _   _  __| |
    | | | | | | | |/ / _ \ | | '_ \  | __| '_ \ / _ \ | |   | |/ _ \| | | |/ _` |
    | |_| | |_| |   <  __/ | | | | | | |_| | | |  __/ | |___| | (_) | |_| | (_| |
    |____/ \__,_|_|\_\___| |_|_| |_|  \__|_| |_|\___|  \____|_|\___/ \__,_|\__,_|

EOF
echo -e "
$blue+++++++++++++: $white       SYSTEM INFO    $blue        :++++++++++++++++++++++++
$blue+** $white Hostname $purp : $ired `hostname` $stop
$blue+** $white Uptime $purp   : $green`uptime | sed 's/.*up ([^,]*), .*/1/'` $stop
$blue+** $white Memory $purp   : $green `cat /proc/meminfo | grep MemTotal | awk {'print $2'}` kB $stop
$blue+** $white Username $purp : $green `whoami`
$blue+++++++++++++: $white       AZURE VM INFO  $blue        :++++++++++++++++++++++++
$(for h in $(hostnamectl); do echo ''"$blue+++$purp $h" ; done) $stop
$blue+++ $white     Resource Group$green: $myResourceGroup
$blue+++++++++++++: $white       SECURITY INFO $blue         :++++++++++++++++++++++++
$blue+++++++++++++: $white  Who is currently logged in  $blue:++++++++++++++++++++++++
$(for w in $(who); do echo ''$blue+++ "$yellow $w"; done) $stop
$blue+++++++++++++: $white       Last logins  $blue          :++++++++++++++++++++++++
$(for i in $last; do echo ''$blue+++ "$yellow $i"; done) $stop
$blue++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
echo -e "\e[0m"

EOF1
    
    chmod +x /usr/local/bin/dynmotd
    if [ -z $(grep dynmotd /etc/bash.bashrc) ]; then $(echo "/usr/local/bin/dynmotd" >>/etc/bash.bashrc); fi

}

localadmin() {
echo '==================================================='
echo ' Create CPE.ADMIN USer for our team access and support'
echo '==================================================='
    export GETOSNAME=$(cat /etc/os-release | egrep "ID=[a-z]" | cut -d '' -f1 | cut -d '=' -f2)
    if [ -z $1 ]; then
        username="cpe.admin"
    else
        username=$1
    fi
    if [ $(id -u) -eq 0 ]; then
        egrep "^$username" /etc/passwd >/dev/null
        if [ $? -eq 0 ]; then
            echo "$username exists! "
        else
            useradd $username
            if [ $GETOSNAME == "ubuntu" ]; then
                #ubuntu
                echo "$username  ALL=(ALL) NOPASSWD:ALL" >>/etc/sudoers.d/$username
                echo "$username  ALL=(ALL) NOPASSWD:ALL" | tee /etc/sudoers
            else
                #redhat
                sed 's/\%admin\ ALL\=\(ALL\)\ ALL/\%admin\ ALL\=\(ALL\:ALL\)\ ALL/g' /etc/sudoers
                echo "$username  ALL=(ALL) NOPASSWD:ALL" | tee /etc/sudoers
            fi
            mkdir -p /home/$username/.ssh
            touch /home/$username/.ssh/authorized_keys
            chown $username:$username /home/$username -Rf
            chmod 600 /home/$username/.ssh/*
            [ $? -eq 0 ] && echo "User has been added to system! " || echo "Failed to add a user! "
        fi
    else
        echo "Only root may add a user to the system"
    fi
}

sec() {
echo '==================================================='
echo ' Hello Security'
echo '==================================================='
    userdel -r games
    userdel -r ftp
    userdel -r halt
    userdel -r operator
}

stopfirewall() {
echo '==================================================='
echo ' Firewal'
echo '==================================================='
    systemctl disable firewalld 2>&1 >/dev/null
    systemctl stop firewalld 2>&1 >/dev/null
}

stopselinux() {
echo '==================================================='
echo ' SELINUX'
echo '==================================================='
    setenforce 0
    sed -i 's/^SELINUX=.*/SELINUX=disabled/g' /etc/selinux/config
}

azure() {
echo '==================================================='
echo ' azureCLI '
echo '==================================================='
    #ubuntu
    cd /tmp/
    if [ $GETOSNAME == "ubuntu" ]; then
    apt install -y azure-cli >/dev/null 2>&1
    curl -sL https://aka.ms/InstallAzureCLIDeb | bash
    else
    yum install -y azure-cli
    fi
}

adbridge() {
    echo '==================================================='
    echo ' Join to dhe domian using the AD Bridge PBIS Open'
    echo '==================================================='

cat <<"EOF9">/etc/adbridge.sh
    if [ $(id -u) -eq 0 ]; then
        #install the AD bridge
        export DOMAIN="azure.dhe.duke.edu"
        export DOMAINNAME="dhe.duke.edu"
        export GETOSNAME=$(cat /etc/os-release | egrep "ID=[a-z]" | cut -d '' -f1 | cut -d '=' -f2)
        export GETOSRELEASE=$(cat /etc/os-release | grep "VERSION_ID" | cut -d '.' -f1 | cut -d '"' -f2)
        export GETHOSTNAME=$(hostname)
        export PVTIP=$(/sbin/ip -o -4 addr list eth0 | awk '{print $4}' | cut -d/ -f1)
        export repoendpoint='scripts.azure.dhe.duke.edu/in'
        echo $GETOSNAME $GETOSRELEASE $GETHOSTNAME $PVTIP
        if [ $GETOSNAME == "ubuntu" ]; then
            cd /tmp/
            apt install libnsl -y
            wget --no-check-certificate https://$repoendpoint/apt/pbis-open-9.1.0.551.linux.x86_64.deb.sh
        else
            cd /tmp/
            wget --no-check-certificate https://$repoendpoint/yum/pbis-open-9.1.0.551.linux.x86_64.rpm.sh
        fi
        echo "###################################################################"
        sleep 2
        cd /tmp/
        chmod +x /tmp/pbis-open-*.sh
        /tmp/pbis-open-*.sh
        sleep 2
        #Setting up perams
        export HOSTNAME=$(hostname)
        export DOMAINNAME='dhe.duke.edu'
        export DOMAINUSER='svc_DHTSDeploy'
        export DOMAINPASS='Wh@tG03sUpMu$tCom3D0wn!'
        export repoendpoint="scripts.azure.dhe.duke.edu/in"
        echo -n "Joining $HOSTNAME.$DOMAINNAME to Active Directory $DOMAINNAME in OU \"OU=DHTSIS,OU=Servers,DC=dhe,DC=duke,DC=edu\" with NetID $DOMAINUSER \n\n"
            domainjoin-cli leave
           domainjoin-cli join --ou Servers/DHTSIS $DOMAINNAME $DOMAINUSER $DOMAINPASS
        echo "###################################################################"
        echo '==================================================='
        echo "Setting up config files require Domain security gorup memebership Membership to log in"
        echo "Setting up config files for Domain Prefix default of DHE"
        echo "Setting up config files for default home directiry login shell and use of skel templete"
        #this is the first level security, change this tot he Gorup who has permsions to log in via SSH or RDP
        /opt/pbis/bin/config RequireMembershipOf "$DOMAINNAME\\Domain^Users"
        #sets teh default comain upon login without this one would be requierd to use the fomainname\\username at login
        /opt/pbis/bin/config UserDomainPrefix $DOMAINNAME
        #sets the default user directory for "home/username"
        /opt/pbis/bin/config HomeDirTemplate %H/%U
        #sets teh default shell
        /opt/pbis/bin/config LoginShellTemplate /bin/bash
        #sets teh assumed domain to true otehrwise it will be local user auth
        /opt/pbis/bin/config AssumeDefaultDomain true
        echo "###################################################################"
        echo '==================================================='
        echo "Adding Domain^Users to Sudoers file **lack of admin gorup in dhe domain**"
        if [ $GETOSNAME == "ubuntu" ]; then
            #this will be for admins permsions in sudo rights::
            echo "%DHE\\Domain^Users ALL=(ALL:ALL) ALL" >>/etc/sudoers.d/adgroups
        else
            echo "hy"
        fi
        echo '==================================================='
       # /opt/pbis/bin/update-dns #this does not work in duke they turned it off for some reason
        echo '==================================================='
        echo "###################################################################"
        echo -n 'DONE!'
        #exit 1
    else
        echo -e "Only root may perform these tasks to the system"
        #exit 2
    fi
EOF9
}

keys() {
echo '==================================================='
echo ' set the current ssh keys Need a please to grab all valid keys for CPE Access for VMs.'
echo '==================================================='

cat <<"EOF10">/home/cpe.admin/.ssh/authorized_keys
    ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQDYKUfRtCquN1DDjeBNtpAnXB7KK+SiGR5WWrnQyFvltNK5kc6+okYDmAlDgBRD8NZd1kDNbY4s7KpiPWCJ6MRxEXiajuCWLDMYUvyU4i1Xbvo2jRSX/g1niFUaiQfKgVUSr6MvgT7I/mKRGTy04lBANEZT9cESkJDSp59T/FPpI66ENAXF5mkB4415uDasyJ2TCSGbv73G1Y1LvakEVJJbofJuOPEqlZQFMNpDZg/N4xkjt1A3roPOcHQPnZnVsIoUpqKbikV+Gb1UebF3W7y+gndEL6kVX4VH/pcWxZhKrrR7+VW/2d+trVj4zDnlB9iQSuCvjuqENZ2evG6hO4gp iv10
    ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQDWza8RoLqkdVQ6gJZmbjuGctBN9nluIritfbDemAETRhM2amdAgYGzV/e+iD3kyxsgt9xsjGcWJ927HmQueC7tvDyggJTAEykEZ6lInzNS7o9f9lKA5/I+VmzOkjjjT2E33MwX5rt7Ti2J+hNKd44DGVMydRmYqb91FiqUnMDNY5A5VZZgiWPKUjo8OwtRWM4jnUMqbTUQmdVCVgKxtzTL0seHongPasPYFN5rYVwgqEBI92GabW61gD+8Z8VugA37U6x5cJNmmJhMTI650xwOy13RGlfFXICxMwVlIcYPH3wYulnFcXmI1PfgvQztiOB8GFRzUuz5wR9Cytxe5ovVhB+tddY+PfUoCooGJuaGpaTGzVF35q/lTxKOF/NCqen3iyeJH8DwtGFuRKnA6vIRKrEHiAcoCGXOfY3ooy+n5Uc97SrKq84ey4UyJYVHbJVPIWZlVpTW8I62U9OTEmlzWJMQOSA0l9D4uKqt1P15Vs06uzMvaIKwc24X22YRw6U= cpe.admin
    ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQC4U/d5Tfn13ky4KMTurwlBDQ8Ltn02BdRjhVavOAI7KUHzapCSG2vGJ+6Jv9NXqRMqlng46GjlCfFHfQUY/fDV4f2eAeVmedN19LDQOwv4KMzYc3WsNHaqdsdyf/A7bb7IExRfgGWiPJeFPYHwgivN9CLq9YdNhUbdZZFyEMFHf/jxc9nCUqNBkhzqKBax6k17CjYtm7l3Bo4FQBEXZ6KbGP3LClK7WpkRsjRNFC/AcDDfwYj3IhNnhwnHPHS2UHW2f++AN1x+lM3HXbzaeNsVgVoqdCHrIaNU/JZ95plQEpIODOrmpRE8XT/kjJOqG64VKhf7P7yri1DNUIEHGM5L jp541
    ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQDFWhSGF2aPdvkg/ey1DoCgNGe974AAGbtJGxJdSWbzqWKgrBwEp2XpElIQwn4b8ejjz0Y86gti23/P1BSDdysDe4P6B3sLzhOW22cR+tTQyZuWDgHPP9EOjEm5HEnM+CB1hw8s5VXRB/KB0j1doEcwpTq6ia1xxmRoeCOTsn5Kc54nivCi8iAxbIqsguzC+8RdsbQX+bayjOMj/krLTvZvs00ZFjcwuvSjzsvMiRlKSV7QHBfg/hi/0lwo4orC0OmdsAGiMtqn4Ga5CooDJddUxZAE3GJvn+d/f41gYok7daN3kYB/5saj3diMQ7+e4MSdaQYcP1boUvXz8MPJg1aNCeGerQKJYJHoXfgk7z4NCqlRkeeY/6qQwhyMMEoBdnv2ElbDe4utsDeu93vWTg8u3Ih2MbxdqHB/9umOCGy792FoGa9O/Inlu2Bn8F+z3tHSvbh5u7atwCM1Z0nKghvnTZrHWOFIHbZfJtucmkxe0sk6tuJV4a/D1r+YJLHWz4ZuNsfCX7PZPX8WgJiI5tZpI3cGXgQs5HnhaRdCDjP8sMhzqQ6vDmzAOF9X1McSyL2HP6OajYXUZEmS0cxPO+w0lY68zLoOuxl5LoHhcqc2o6bXHzlPs/nr3ccoRgBSKW2KOmuOSCxSB2p8yO5guR4R47JMcUuh/EqDAP8n3HCuHQ== jkb49
    ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQC/pxCams7TRKIGxfIP65VWhoXd9ymH+/YUaUD64xVh9E6d+9b8YrJBA41t9L5b/Y7KCs/OJA5ZpDwPiIriRuQ5emZnK4yBJbUrF302zPHaDRspIe3rcjur0YAN477TTAekffAzDxu1AsX+Wf9jsY4U2UvpgIKT25QlKN4kItSfO0XbSXo6dKoBWH5De/fso+Xct26vYmSmVjZv7ckWve7eOkKBSS44z3u1q1VLD0ThqMpNPK3D1F/6qKON+9wzS3jcxB+py7vDQMR9N26xWI/rAlQgEEMWGn8kVYmSx7yS+MxNt9bsa8DQBTh7JZ5C9QiysfiJYJh/cvAo7X01FK/H8F6WQ8KrMUtDG2RslYdvFt73O3pfnZIV5lmscpDgw9l9zIAsy+SqbNRk520lnVDl3K1w4b8GgnOSSzAPf3OQM4Jed+PcjL22yd9tXqB7c9LCqDmPBtgMZQ/pC2GJV7VBTz2orm9ONsY9XZpYC8ZJ10sGdWcGMPcO+/Pns8W+mBE= cw194
EOF10

chmod 600 /home/cpe.admin/.ssh/authorized_keys
#echo "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQCwF9Y9NgVjetLwfPDgP3iOu9QudkIa9GFfrSrFEZ8OG5nodcJbXMw68R2l9OknaxZgentYDSSd8JJ1fUqj1pRWYIKH9WFW8gKIf7mszGlt0l/zO++HN/yrkiKZgJI4yYAf/6wFbvFzpjDj/RAGvXcu2NRz6ia0nTqPyJRwpC1ORJJo+C5DEFVImP7TW0Wyt1u2y/+4T9oSMe5q4yeVklB5eaGc2T9NoY4G4dvPu8NEG+REld7WFtPdO8jGrNY+O8AUVTgRQfR+bViDjA0C9fb6b58sGsstRh6MegnTma8HwtVHiaM5MDZHcc7voxn9TTY/NdenDdgLV76ZWYP2ebG6dF12bGjCL+rfQG7ryr0oyVo6XIQCvLQjCc8OhrdQHN5GwaLC+t0t4sBF9wPIpewIsZrbp3ytsXHGLI1vKFp5wZQJGTXKGw8tkp+iDG+sBxnKyks/FyoMbwHXQ0WZPKL+YruXvs4sp69yYSbll08Hq7PVg0FJKRaJF0RjEu2FiQXiXite/eGGpY+I9bn2/GcSvsa3BNMn49SzHg/bwJRlh5WkQ/VfP3vTq+QdEJ3eCj7Iw1+Lkx+QL5umS5T+m+xAQA8DvENSGrCEre6lqJUXGVgbd/GZLxuPMAiQ4iF6Jpv1y5urs8wh7KKoYGhzb1IjKSej0vvlt6a+wumSroC1KQ== fcap.admin" >> /home/fcap.admin/.ssh/authorized_keys
#chmod 600 /home/fap.admin/.ssh/authorized_keys
}

fboot2() {
    set +e
echo '==================================================='
echo ' first Boot'
echo '==================================================='
    sleep 3
cat <<"EOF5">/etc/fboot2.sh
#!/bin/bash
set +e
sleep 300
    ##set vars##
    export myResourceGroup=$(curl -s -H Metadata:true --noproxy "*" "http://169.254.169.254/metadata/instance/compute/resourceGroupName?api-version=2019-11-01&format=text")
    export mysubscriptionid=$(curl -s -H Metadata:true --noproxy "*" "http://169.254.169.254/metadata/instance/compute/subscriptionId?api-version=2019-11-01&format=text")
    export GETHOSTNAME=$(curl -s -H Metadata:true --noproxy "*" "http://169.254.169.254/metadata/instance/compute/name?api-version=2019-11-01&format=text")
    ##the following uses the CPE Resorce Gorup Naming convetion to identify the correct Domain Prefix or Domain enviroment *this will not work with custom resorce Gorup name##
    export DOMAINPFX=$(echo $myResourceGroup | cut -d'-' -f 3)
    export DOMAINENV=$(echo $myResourceGroup | cut -d'-' -f 4)
    ##set domain using the Azure resorce gorup##
    export DOMAIN="fcapprd.azure.dhe.duke.edu"
    export GETOSNAME=$(cat /etc/os-release | egrep "ID=[a-z]" | cut -d '' -f1 | cut -d '=' -f2)
    export GETOSRELEASE=$(cat /etc/os-release | grep "VERSION_ID" | cut -d '.' -f1 | cut -d '"' -f2)
    export PVTIP=$(/sbin/ip -o -4 addr list eth0 | awk '{print $4}' | cut -d/ -f1)
    export repoendpoint='scripts.azure.dhe.duke.edu/in'
    
echo '==================================================='
echo ' Config DHCP, HOSTS, DNS'
echo '==================================================='

    ##Set the Hosts file with host name##
    if [[ -z `grep $GETHOSTNAME /etc/hosts` ]]; then echo "$PVTIP  $GETHOSTNAME  $GETHOSTNAME.$DOMAIN" >> /etc/hosts; fi
    
    ##set Hostname of VM##
    hostnamectl set-hostname --static $GETHOSTNAME
    
    ## Dynamicly seting the Domainname of the VM##
    domainname azure.dhe.duke.edu
    ##Dynamicly assigned Domain search for the resolver in redhat###
    echo 'prepend domain-name "azure.dhe.duke.edu";'>>/etc/dhcp/dhclient.conf
    echo 'prepend domain-search "$DOMAIN", "azure.dhe.duke.edu", "dhe.duke.edu";'>>/etc/dhcp/dhclient.conf

    ##Dynamicly assigned Domain search for the resolver in ubuntu###
    sed -i "s/\#Domains\=/Domains\=$DOMAIN\ azure\.dhe\.duke\.edu\ dhe\.duke\.edu/g" /etc/systemd/resolved.conf
    systemctl restart systemd-resolved
    
    ##Info for Logs##
    echo "$PVTIP  $GETHOSTNAME  $GETHOSTNAME.$DOMAIN"

    
echo '==================================================='
echo 'update this VM after first boot'
echo '==================================================='

    apt update -y >/dev/null 2>&1
    apt upgrade -y > /dev/null 2>&1

echo '==================================================='
echo 'INSTALL Azure ADSSH'
echo '==================================================='
    
    export SERVICE_PRINCIPAL_ID="21e31e03-8c53-4e3a-8b28-50708a77e93d"
    export SERVICE_PRINCIPAL_SECRET="haE7Q~30inT2LwhIQ0wC1UASref85nSUC8OKH"
    export TENANT_ID="cb72c54e-4a31-4d9e-b14a-1ea36dfac94c"
    az login --service-principal --username "${SERVICE_PRINCIPAL_ID}" --password "${SERVICE_PRINCIPAL_SECRET}" --tenant "${TENANT_ID}"
    az account set --subscription $mysubscriptionid
    az extension add --name ssh
    az vm extension set --publisher Microsoft.Azure.ActiveDirectory --name AADSSHLoginForLinux --resource-group $myResourceGroup --vm-name $GETHOSTNAME

echo '==================================================='
echo 'install and onboard the Agents'
echo '==================================================='  

    cd /tmp
    wget --no-check-certificate https://scripts.azure.dhe.duke.edu/in/install_allAgents.sh
    chmod +x /tmp/install_allAgents.sh
    /tmp/install_allAgents.sh
    sleep 20


echo '==================================================='
echo 'onboard ubuntu 18.04 to the ubuntu pro ESM'
echo '===========================cat========================'

    if [ $GETOSRELEASE == "18" ]; then
    apt install ubuntu-advantage-tools -y
    pro attach C14KL3tqYupTpz1jjTxPH45zRSxH7n 
    fi

echo '==================================================='
echo 'stop and disable and remove FBOOT2'
echo '==================================================='
    sleep 5
    systemctl disable fboot2.service
    systemctl stop fboot2.service
EOF5

    chmod +x /etc/fboot2.sh
echo '==================================================='
echo ' FBOOT2'
echo '==================================================='

cat <<"EOF6">/etc/systemd/system/fboot2.service
    [Unit]
    Description=FBOOT systemd service.

    [Service]
    Type=simple
    ExecStart=/bin/bash /etc/fboot2.sh

    [Install]
    WantedBy=multi-user.target
EOF6
systemctl enable fboot2.service > /dev/null 2>&1
}

certs() {
    set +e
    export GETOSNAME=$(cat /etc/os-release | grep "^ID=.[a-z]" | cut -d '=' -f2 | cut -d '"' -f2)
   
    # wget --no-check-certificate https://scripts.azure.dhe.duke.edu/in/certs/dhtsazurefw_exp2026-06_rootCA.crt

cat <<"EOF7">/tmp/fw_cert.crt
-----BEGIN CERTIFICATE-----
MIIFlTCCA32gAwIBAgIUT/N9q6XdhiAVM9jWhki6Wp8mw+IwDQYJKoZIhvcNAQEL
BQAwUjELMAkGA1UEBhMCVVMxCzAJBgNVBAgMAlVTMRYwFAYDVQQKDA1ESFRTIEF6
dXJlIEZXMR4wHAYDVQQDDBVESFRTIEF6dXJlIEZXIFJvb3QgQ0EwHhcNMjMwNjIy
MTU0NjI3WhcNMjYwNjIxMTU0NjI3WjBSMQswCQYDVQQGEwJVUzELMAkGA1UECAwC
VVMxFjAUBgNVBAoMDURIVFMgQXp1cmUgRlcxHjAcBgNVBAMMFURIVFMgQXp1cmUg
RlcgUm9vdCBDQTCCAiIwDQYJKoZIhvcNAQEBBQADggIPADCCAgoCggIBAMJBgDIc
FloB7h9ra+EqK2DJOVOfyKVZFC6wbodZSvHd1S0cwxw5+RAv/DT0EC7mHs9KUmcV
Bt8LuoBqoRAmqj6DPW7A8Hr+xI/QUrPZczDpC470Izn1NMWs9W6tuLfZ6SZZiHxm
N/r6Rf4MTAteRDY1P/LWReooetgU2e7M8AuLzF6lS2FElCRcxZ1IbFoWASquMBFq
0D22S1gdHklgd+UsSWo3sOTQHUQmrblE1P/yZx9ILdlSbZyiE2WDKyS1hKnXiWiA
ldPd+fLi7neehdeAIXrEsWMbeeofAmOqcFSt5e6hl8hOVDz+hK6IbkGV4UuSvuYG
c7OA8lPaMkvTspxyLwZGJ//3EiSEcgygaED9vg/RTRh/csDvvdup1rtltKAHKz7A
tV5V3+tOPxmmGI0Dg27Si8slauhIb2chSC0QFDMngf2k7oAiwWP1BfFfLaKFbuks
4fRxhoZUv0D2BQm2KPI+cjn8GA4fPtChAVjkdpG6FtKqXoWlxfHudXWXStaZEWFj
zno4AW7UL6D7AD+gdyJTmynOksBQ0uRsh35uyerYfDORTOZBtTN82/hVRffC+EAx
QM0E3gv6yP0Pi9j2PeTOgHX8OJCdsxmRnFLxzkYGU3Qo3cMRrdA23Sza7/un6inH
HFTAz0pGcDTEZGhQRwl9emt2zsLAWtPQB1ZBAgMBAAGjYzBhMB0GA1UdDgQWBBSW
HfnWZ3hep+UZO8j5j3LlNbLB3jAfBgNVHSMEGDAWgBSWHfnWZ3hep+UZO8j5j3Ll
NbLB3jAPBgNVHRMBAf8EBTADAQH/MA4GA1UdDwEB/wQEAwIBhjANBgkqhkiG9w0B
AQsFAAOCAgEAjKWl+ZCVMy5ZNTJ2IleWsWuZr/42KjVWNrBmFr5Cst9Mf3pKozBW
BHQcK/bf0a/5rVXscqNL3nHnUXwbH5Ns7/L259Dh7BUiafxxxG2H+9S1oiy8n6xO
jjqlSHc/IQmD/NxLaTUdpVwG9OjAbW/VMyBuxbXDeXt4nL1svNjILoCzaXB0B9SR
lzSL9JcwNKD/3KLZzuT1m0RuCiCMwZ6eRxzC1l4VORbuoNxmCMTScfcwTGEc/9CY
kk9qPA7kIoJsNT7AMBaOhEm1bYx/nAdQTWqTUIwiO99R/rVGptZd5HO8PNmFeQpL
aQ/+NcPK8coBzFCXhuGVbVxoSe+7hh6qgCqk7UTrQP0Q7Q5eKLoWacrPOc75zmcU
pILwNSnKgMtW36Cdg7jOWR/sM+zHN0Rp/3k5dwzGU7gw3wADhr7Sbz4L5L9gBQuf
R0csxY8aBoPzV53FNxNMCblqtXWbBvZOj+7oXqqmGQA7EBDXMtBng49LmxcZxFet
tCf0da9ic0VoV5DoKikHGxdCsFCKfSILcl4OL2aOZfzH9cQEVuSE6bk2C5+sVaJv
WrAhZ2xWKNdG+8RpPv+e8BBHYmPS0WQAc3gmWLlY6NKnC21iH/sFflEFmOibrLpK
wltoePApw1mOMvc55ojZq9w2ptAVeoD+FWV/e/rBO2db8aBedH6qATY=
-----END CERTIFICATE-----
EOF7
    if [[ $GETOSNAME == "ubuntu" ]]; then
    mv /tmp/fw_cert.crt /usr/local/share/ca-certificates/
    cd /usr/local/share/ca-certificates/
    update-ca-certificates
    else
    mv /tmp/fw_cert.crt /etc/pki/ca-trust/source/
    cd /etc/pki/ca-trust/source/
    update-ca-trust 
    fi
}

exitcode() {
    echo -e " lets exit this town with style \n waiting one min before exit"
    sleep 60
    exit 0
}


base
tools
bettermotd
localadmin
azure
keys
certs
fboot2
adbridge
exitcode
