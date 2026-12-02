# AI log

## Tools I used

- Claude Code in VScode (model: Claude Sonnet 5.5). It also ran `gcloud` and `terraform` commands.
- I approved every file change and every `terraform apply` before it ran.

## What I rejected or corrected

1. **Default VPC.** The AI wanted a new custom VPC. Its reason: the default VPC has open SSH and RDP rules and Terraform doesn't own it. I went with the default VPC because the customer asked for it. 
2. **JSON key for CI.** The AI warned me that a JSON key never expires, and that this goes against "no long-lived credentials". It suggested Workload Identity Federation. I used the key anyway and to keep the damage small, the key belongs to a read-only service account, and it lives only in a GitHub secret. 
3. **Too much access.** The AI first gave the app the `cloudsql.client` role. We removed it. The app connects over private IP with a password, so it never needs that role.
4. **Bug in the workflow.** The AI wrote `terraform plan | tee plan.txt`. If the plan failed, the step would still show green, because GitHub doesn't use `pipefail` by default. I caught it on review and we added `shell: bash`.
5. **Secrets.** The AI kept the API token out of Terraform and out of state. I added it with `gcloud` instead. The app also reads both secrets itself at runtime. They are not passed as environment variables.

## Something the AI caught that I might have missed

The customer's message has traps: use the default VPC, put a JSON key in GitHub, "keep the database private" but "run migrations from laptops", and "serve US customers later". The AI pointed these out before we built anything.

## My most useful prompt

## How I would write that prompt now

## My most useful prompt

I used two steps. First I asked the AI to write the prompt, then I started a clean session with the result.

"Here is my task: [the full exercise text pasted here]
I have a fresh GCP account with no organization and no project, an empty GitHub repo at https://github.com/nikolozjakhua/prescreening-task, and gcloud and terraform on Windows.
Write me a good prompt for yourself for this task. It should show you the big picture of the infrastructure first. Then you will build it step by step, and wait for my review and approval before every change."

I copied the prompt it wrote, cleared the context, and gave it to the AI in a fresh session. The big picture came first, and then small steps. I checked the files and the plan at each step before saying yes. That way I understood everything, and I caught problems early.

## How much was written by AI

About 95%. 
I made the decisions (default VPC, the key, the region), approved each change, logged in to Google, handled the CI key and read every plan.
