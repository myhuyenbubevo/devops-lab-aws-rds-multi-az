# Submission

Fork URL: https://github.com/myhuyenbubevo/devops-lab-aws-rds-multi-az

## Files to commit

- [x] `notes.md` with your commands and what you saw (optional)

## Questions

Answer in your own words. Where a question asks for output, paste it in a code block.

### Q1. Force a failover and paste the zone before and after, and the event messages. What stayed the same for the application and why does that matter?

**Your answer:**

Zone after Failover: us-east-1b     Zone before Failover: us-east-1d
buvo@LAPTOP-HJM98DG3:~/devops-lab-aws-rds-multi-az$ aws rds describe-events --source-identifier clippy-db-my --source-type db-instance --duration 120 --query 'Events[].[Date,Message]' --output text

2026-12-10T14:36:59.188000+00:00        DB instance restarted
2026-12-10T14:37:46.706000+00:00        DB instance created
2026-12-10T14:37:51.600000+00:00        Applying modification to convert to a Multi-AZ DB Instance
2026-12-10T14:43:36.944000+00:00        Finished applying modification to convert to a Multi-AZ DB Instance
2026-12-10T14:44:45.467000+00:00        Backing up DB instance
2026-12-10T14:47:18.343000+00:00        Finished DB Instance backup
2026-12-10T15:11:10.221000+00:00        Multi-AZ instance failover started.
2026-12-10T15:11:22.799000+00:00        DB instance restarted
2026-12-10T15:11:40.191000+00:00        The user requested a failover of the DB instance.
2026-12-10T15:11:40.191000+00:00        Multi-AZ instance failover completed

buvo@LAPTOP-HJM98DG3:~/devops-lab-aws-rds-multi-az$ aws rds describe-db-instances --db-instance-identifier clippy-db-my --query 'DBInstances[0].Endpoint.Address' --output text
clippy-db-my.c8dksii68r5i.us-east-1.rds.amazonaws.com

### Q2. Multi-AZ and a read replica both create a copy. Which one is for availability and which one is for scaling reads, and can a Multi-AZ standby serve queries?

**Your answer:**

For availability: Multi-AZ is for high availability and automatic failover (using synchronous replication to a standby copy).
For scaling reads: A Read Replica is for scaling read-heavy workloads (using asynchronous replication).
Can a Multi-AZ standby serve queries? No. A Multi-AZ standby is completely passive and cannot accept connections or serve read/write queries unless a failover promotes it to the primary database.


### Q3. Paste the output of `./verify.sh`. It must end with **ALL CHECKS PASSED**.

**Your answer:**

buvo@LAPTOP-HJM98DG3:~/devops-lab-aws-rds-multi-az$ ./verify.sh

== Your repository ==
PASS  no AWS key or database password in the repository
== The database ==
PASS  a database named clippy-db-my exists and is available
PASS  engine PostgreSQL, a small class (db.t3 or db.t4g) and gp3 or gp2 storage
PASS  Multi-AZ is on (a standby in a second zone)
PASS  storage is encrypted
PASS  the database is NOT publicly accessible
PASS  automated backups are kept at least 7 days
PASS  the master password is managed by AWS (Secrets Manager), not typed by you
PASS  tagged lab=aws-rds-multi-az and student=my
PASS  the subnet group covers at least 2 availability zones
== The network around it ==
PASS  the database accepts exactly one thing: port 5432 from the clippy-app-my security group
PASS  nothing is open to a CIDR range (no 0.0.0.0/0, no /16)
== The failover you forced ==
PASS  RDS recorded a completed Multi-AZ failover for clippy-db-my in the last 24 hours

ALL CHECKS PASSED (13/13)

### Q4. **Tear down.** Paste the output of `./verify-teardown.sh`. It must end with **TEARDOWN VERIFIED**.

**Your answer:**

buvo@LAPTOP-HJM98DG3:~/devops-lab-aws-rds-multi-az$ ./verify-teardown.sh
Checking account 686699774218 (handle my), region us-east-1
PASS  no database clippy-db-my (a running database bills every hour)
PASS  no database snapshot or automated backup of clippy-db-my
PASS  no DB subnet group clippy-db-my
PASS  no security groups named clippy-db-my or clippy-app-my
PASS  no secret left from the database (RDS-managed master password)

TEARDOWN VERIFIED (5/5) in account 686699774218
