#!/bin/bash
#script for creating ec2 instance

set -euo pipefail

#shows error hamdling beutifully
#
check_awscli() {
	if ! command -v aws &>/dev/null; then
		echo "AWS CLi is not installed...please install" >&2
	        return 1
	fi
}

install_awscli(){
	echo "installing AWSCLI V2 on linux"
	curl -s "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
        sudo apt-get install -y unzip &> /dev/null
        unzip -q awscliv2.zip
        sudo ./aws/install

#verify installation
	aws --version

	#cleanup
	rm -rf awscliv2.zip./aws

}

create_instance(){
	local ami_id="$1"
	local instance_type="$2"
	local key_name="$3"
	local subnet_id="$4"
	local security_group_ids="$5"
	local instance_name="$6"

	#run AWS CLI command to create ec2 instance
	
	instance_id=$(aws ec2 run-instances \
		--image-id "$ami_id" \
		--instance-type "$instance_type" \
		--key-name "$key_name" \
		--subnet-id "$subnet_id" \
		--security-group-ids "$security_group_ids" \
		--tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=$instance_name}]" \
		--query 'Instances[0].InstanceId' \
	        --output text
	)

	if [[ -z "$instance_id" ]]; then
	  echo " failed to create ec2 instance." >&2
	  exit 1
	fi
        echo " instance $instance_id created successfully."
	#wait for instance to be in running state
	wait_for_instance "$instance_id"
}

wait_for_instance(){
     local instance_id="$1"
     echo "waiting for instance $instance_id to be running state.."

     while true ; do
	     state=$(aws ec2 describe-instances --instance-ids "$instance_id" --query 'Reservations[0].Instances[0].State.Name' --output text)
	     if [[ "$state" == "running" ]]; then 
		     echo "instance $instance_id is now running."
		     break
	    fi
              sleep 10
    done
}


main(){
	if ! check_awscli ; then
		install_awscli || exit 1
	fi
	echo "creating ec2 instance...."
#specify parameters for creating ec2 instance

    AMI_ID="ami-0fa91bc90632c73c9"
    INSTANCE_TYPE="t3.micro"
    KEY_NAME="shell-scripting"
    SUBNET_ID="subnet-04a7662573a777ab1"
    SECURITY_GROUP_IDS="sg-016770ec3fece79db"
    INSTANCE_NAME="ec2-demo"

#Call the functions to create the ec2 instance

create_instance "$AMI_ID" "$INSTANCE_TYPE" "$KEY_NAME" "$SUBNET_ID" "$SECURITY_GROUP_IDS" "$INSTANCE_NAME"

echo " EC2 instances created"
}
main "$@"

		     
	
          	  
