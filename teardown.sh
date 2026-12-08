#!/usr/bin/env bash
# Deletes the database, its subnet group and the security groups. Run with: ./teardown.sh
set -u
aws sts get-caller-identity >/dev/null 2>&1 || { echo "No working AWS credentials." >&2; exit 1; }
H=$(bash "$(dirname "$0")/.lab/handle.sh") || exit 1
DB=clippy-db-$H
if aws rds describe-db-instances --db-instance-identifier $DB >/dev/null 2>&1; then
  echo "Deleting the database $DB (no final snapshot). This takes several minutes..."
  aws rds modify-db-instance --db-instance-identifier $DB --no-deletion-protection --apply-immediately >/dev/null 2>&1
  aws rds delete-db-instance --db-instance-identifier $DB --skip-final-snapshot --delete-automated-backups >/dev/null && aws rds wait db-instance-deleted --db-instance-identifier $DB && echo "  database deleted"
fi
# AWS removes the automated backup a minute or so after the database: wait for it, so the proof passes
backups() { aws rds describe-db-snapshots --db-instance-identifier $DB --query "DBSnapshots[?Status!='deleting'].DBSnapshotIdentifier" --output text 2>/dev/null; }
if [ -n "$(backups)" ]; then
  echo "Waiting for AWS to remove the automated backup (usually 1 to 3 minutes)..."
  n=0
  while [ -n "$(backups)" ] && [ $n -lt 40 ]; do sleep 15; n=$((n+1)); done
  if [ -n "$(backups)" ]; then echo "  still there: wait a few minutes, then run ./verify-teardown.sh"; else echo "  backup removed"; fi
fi
aws rds delete-db-subnet-group --db-subnet-group-name $DB 2>/dev/null && echo "deleted subnet group $DB"
for n in clippy-db-$H clippy-app-$H; do
  for g in $(aws ec2 describe-security-groups --filters Name=group-name,Values=$n --query 'SecurityGroups[].GroupId' --output text); do
    aws ec2 delete-security-group --group-id "$g" >/dev/null 2>&1 && echo "deleted security group $n ($g)"
  done
done
echo "Now run ./verify-teardown.sh"
