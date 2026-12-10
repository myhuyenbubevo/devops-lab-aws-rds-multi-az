## Part 0:
Q1: too expensive, unreliable and insecure

## Part 1:
VPC=$(aws ec2 describe-vpcs --filters Name=isDefault,Values=true --query 'Vpcs[0].VpcId' --output text)
aws ec2 describe-subnets --filters Name=vpc-id,Values=$VPC --query 'Subnets[].[SubnetId,AvailabilityZone]' --output text -- shows subnets
subnet-02c64c878381ed53d        us-east-1a
subnet-0873b0d9b11896d17        us-east-1c
subnet-0b4d51e4d20ed7013        us-east-1b
subnet-05df739d2c4ca2cca        us-east-1a
subnet-07d42128a5a0a9f9d        us-east-1d
aws rds create-db-subnet-group --db-subnet-group-name clippy-db-my --db-subnet-group-description "Clippy database" --subnet-ids subnet-02c64c878381ed53d subnet-0873b0d9b11896d17 subnet-0b4d51e4d20ed7013 subnet-05df739d2c4ca2cca subnet-07d42128a5a0a9f9d --tags Key=lab,Value=aws-rds-multi-az Key=student,Value=my

 echo $VPC = vpc-0c191489f702038c7 -> VPC ID

check tags:
buvo@LAPTOP-HJM98DG3:~/devops-lab-aws-rds-multi-az$ aws rds list-tags-for-resource \
>   --resource-name arn:aws:rds:us-east-1:686699774218:subgrp:clippy-db-my
{
    "TagList": [
        {
            "Key": "lab",
            "Value": "aws-rds-multi-az"
        },
        {
            "Key": "student",
            "Value": "my"
        }
    ]
}
buvo@LAPTOP-HJM98DG3:~/devops-lab-aws-rds-multi-az$

Q: means you can directly get access to any new server in that group without manually updating IP adresses,

## Part 2

aws rds create-db-instance --db-instance-identifier clippy-db-my \
  --engine postgres --db-instance-class db.t3.micro \
  --allocated-storage 20 --storage-type gp3 --storage-encrypted \
  --multi-az --no-publicly-accessible \
  --db-subnet-group-name clippy-db-my --vpc-security-group-ids sg-0f3ad42aad737c68b \
  --backup-retention-period 7 \
  --master-username clippy --manage-master-user-password \
  --tags Key=lab,Value=aws-rds-multi-az Key=student,Value=my

aws ec2 describe-security-groups --group-names clippy-db-my --query 'SecurityGroups[0].GroupId' --output text
buvo@LAPTOP-HJM98DG3:~/devops-lab-aws-rds-multi-az$ APP_SG=$(aws ec2 describe-security-groups --group-names clippy-app-my --query 'SecurityGroups[0].GroupId' --output text) // create variable
buvo@LAPTOP-HJM98DG3:~/devops-lab-aws-rds-multi-az$ echo $APP_SG // show security group id
sg-0f3ad42aad737c68b // also in console

Output:
• "DBInstanceStatus": "creating" → AWS is building it right now
• "MultiAZ": true → Standby twin in a second data center is active.
• "PubliclyAccessible": false → Private only; blocked from the public internet.
• "StorageEncrypted": true → 20 GiB gp3 disk is encrypted.
• "BackupRetentionPeriod": 7 → Daily backups kept for 7 days.
• "MasterUserSecret" → AWS generated the password and locked it in Secrets Manager (you never see it).
• "TagList" → Both required labels (lab & student) are attached.

Q1: in AWS Secrets Manager same region as RDS Instance
Q2: it gets automatically deleted

 aws secretsmanager get-secret-value \
  --secret-id arn:aws:secretsmanager:us-east-1:686699774218:secret:rds!db-2ff0396f-a347-4040-9d55-87393fd23730-krsFrr \
  --query SecretString \
  --output text

## Part 3

aws rds describe-db-instances --db-instance-identifier clippy-db-my \
  --query 'DBInstances[0].[DBInstanceStatus,AvailabilityZone,SecondaryAvailabilityZone,MultiAZ,StorageEncrypted,PubliclyAccessible,BackupRetentionPeriod,Endpoint.Address]' --output text
python3 -c "import socket,sys; print(socket.gethostbyname(sys.argv[1]))" clippy-db-my.c8dksiii.us-east-1.rds.amazonaws.com

1. Primary Zone (us-east-1d)
2. Standby Zone (us-east-1b)
3. Private IP-Adresse 172.31.17.105

## Part 4
aws rds reboot-db-instance --db-instance-identifier clippy-db-my --force-failover
Endpoint Adress: aws rds describe-db-instances --db-instance-identifier clippy-db-my --query 'DBInstances[0].Endpoint.Address' --output text

aws rds describe-events --source-identifier clippy-db-my -source-type db-instance --duration 60 --query 'Events[].[Date,Message]' --output text
python3 -c "import socket,sys; print(socket.gethostbyname(sys.argv[1]))" aws rds describe-db-instances --db-instance-identifier clippy-db-my --query 'DBInstances[0].Endpoint.Address' --output text

