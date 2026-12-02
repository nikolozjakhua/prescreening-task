# Assumptions and questions

## Where I followed the customer, and what can go wrong

1. Use the **default VPC** ("private IP needs the same VPC") | Used the default VPC. | Their reason isn't right. A custom VPC works just as well. The default VPC has open SSH and RDP rules (`0.0.0.0/0`). I have no VMs, so nothing is exposed today. For production I would use a separate VPC. 
2. CI uses a **JSON key** stored in GitHub | Did it, for the `terraform plan` workflow, with a read-only account. | A key doesn't expire, so it can leak. I would use Workload Identity Federation. Also, the key can read the state file, and the state has the DB password.
3. Database not reachable from the internet, but developers run **migrations from laptops** | Kept the database private. Laptop access is **not built**. | These two wishes clash. I would not open a public IP. Better: run migrations as a Cloud Run Job inside the VPC, or use an IAP bastion.

## My assumptions

- The name in `/health` is "Nikoloz Jakhua". `commit` is the short SHA of the commit the image was built from.
- Region is `europe-west1`, like the exercise example. Customers are in Lithuania and Germany, so Frankfurt (`europe-west3`) may fit better.
- New GCP project, no organization. The reviewer address `gcp-devops@comm-it.cloud` is a group (Google confirmed this). It gets read-only Viewer.
- The API token is a fake value (`demo-token-123`). No real provider is called.
- Terraform makes the DB password, so it is also in the state file. The state bucket is private and has versioning.
- The database uses a password, not IAM login. IAM login would be better for production.
- Proof-of-concept settings: one zone, small `db-f1-micro`, deletion protection off so I can delete it later. Cloud Run is public on purpose, because `/health` must be open.
- If a check fails, `/health` returns the same JSON with `"error"` and HTTP 503.
- Cost is about $10-15 a month. Most of it is Cloud SQL.

## Questions I would ask

1. Which region must the data stay in? Which rules apply? What does "US customers later" mean for where data lives?
2. How much downtime and data loss can they accept (RTO and RPO)? This decides HA, backups and a replica in another region.
3. How should developers reach the database to run migrations?
4. Can we use Workload Identity Federation instead of a key?
5. Why the default VPC? It would be better to deploy custom VPC.
6. How often does third-party API token changed?
7. Is a public Cloud Run URL fine for production, or should there be a load balancer and Cloud Armor in front?
8. How much traffic do they expect? I need it to size Cloud Run and Cloud SQL.
