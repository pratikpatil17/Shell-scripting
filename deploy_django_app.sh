#!/bin/bash
#

<<comment 

the script to deply django app on aws
and handle the errors

comment

code_clone()  {  

           echo "clonning the code...."
           git clone https://github.com/pratikpatil17/django-notes-app.git
}
install_requirements()  {

	echo " installing dependencies...."
	sudo apt update
	sudo apt install docker.io -y
	sudo apt install nginx -y

}


required_restarts() {
        sudo chown $USER /var/run/docker.sock
	#sudo systemctl enable docker 
	sudo systemctl enable nginx 
        #sudo systemctl restart docker
}

deploy(){

	docker build -t notes-app .
	#docker run -d -p 8000:8000 notes-app:latest
	docker-compose up -d
}


echo " ******DEPLOYMENT STARTED*********" 
if ! code_clone ; then
	echo " code directory already exist...."
	cd django-notes-app
fi	
if ! install_requirements ; then 
	echo "installation failed...."
	exit 1
fi 	
if ! required_restarts ; then 
	echo "sytem has some issues ...."
	exit 1
fi
if ! deploy ; then 
	echo "********DEPLOYEMENT FAILED*****"
	# sendmail
	exit 1
fi
echo "*********DEPLOYEMENT DONE********"

