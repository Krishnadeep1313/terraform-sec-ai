import os
import json
import time
import requests
from openai import AzureOpenAI

api_key     = os.environ.get("AZURE_OPENAI_KEY", "")
endpoint    = os.environ.get("AZURE_OPENAI_ENDPOINT", "")
deploy_name = os.environ.get("AZURE_OPENAI_DEPLOY", "gpt-deployment")
gh_token    = os.environ["GITHUB_TOKEN"]
repo        = os.environ["GITHUB_REPOSITORY"]
pr_number   = os.environ.get("PR_NUMBER")


def get_ai_fix(client: AzureOpenAI, check_id: str, resource: str, file_path: str, guideline: str) -> str | None:
    prompt = (
        f"Checkov check {check_id} failed on resource '{resource}' in {file_path}.\n"
        f"Checkov guideline: {guideline}\n\n"
        "Provide a concise Terraform HCL fix with a brief explanation. "
        "Format your response as:\n"
        "**Issue:** <one line>\n"
        "**Fix:**\n```hcl\n<corrected block>\n```\n"
        "**Why this matters:** <one sentence>"
    )
    try:
        response = client.chat.completions.create(
            model=deploy_name,
            messages=[
                {"role": "system", "content": "You are a DevSecOps engineer specializing in Terraform and Azure security. Be concise and practical."},
                {"role": "user", "content": prompt}
            ],
            max_tokens=600,
            temperature=0.1
        )
        return response.choices[0].message.content
    except Exception as e:
        print(f"AI API error for {check_id}: {e}")
        return None


def post_pr_comment(comment_body: str) -> bool:
    url = f"https://api.github.com/repos/{repo}/issues/{pr_number}/comments"
    headers = {
        "Authorization": f"token {gh_token}",
        "Accept": "application/vnd.github.v3+json"
    }
    response = requests.post(url, headers=headers, json={"body": comment_body}, timeout=15)
    if response.status_code == 201:
        print("PR comment posted successfully.")
        return True
    print(f"Failed to post PR comment: {response.status_code} — {response.text}")
    return False


def load_checkov_findings(path: str) -> list:
    try:
        with open(path, encoding="utf-8") as f:
            data = json.load(f)
    except (FileNotFoundError, json.JSONDecodeError) as e:
        print(f"Could not read {path}: {e}")
        return []

    # Checkov JSON can be a dict or a list of dicts depending on framework output
    if isinstance(data, list):
        failed = []
        for entry in data:
            failed.extend(entry.get("results", {}).get("failed_checks", []))
    else:
        failed = data.get("results", {}).get("failed_checks", [])

    seen = set()
    unique = []
    for check in failed:
        cid = check.get("check_id", "")
        if cid and cid not in seen:
            seen.add(cid)
            unique.append(check)
    return unique


def main():
    if not pr_number:
        print("No PR number — skipping comment.")
        return

    findings = load_checkov_findings("checkov-results.json")
    if not findings:
        print("No Checkov findings to process.")
        return

    if not api_key or not endpoint:
        print("Azure OpenAI secrets not configured yet — posting raw Checkov summary to PR.")
        summary = ["## 🛡️ Checkov Security Gate Findings\n\n"]
        for i, check in enumerate(findings[:5], 1):
            summary.append(f"{i}. **`{check.get('check_id')}`** on `{check.get('resource')}` (`{check.get('file_path')}`)\n")
        post_pr_comment("".join(summary))
        return

    client = AzureOpenAI(
        api_key=api_key,
        azure_endpoint=endpoint,
        api_version="2024-02-15-preview"
    )

    sections = [
        "## 🛡️ AI Security Remediation\n",
        f"Checkov found **{len(findings)}** unique issue(s). Here are suggested fixes:\n\n",
        "---\n"
    ]

    for i, check in enumerate(findings[:5]):
        check_id  = check.get("check_id", "UNKNOWN")
        resource  = check.get("resource", "unknown")
        file_path = check.get("file_path", "unknown")
        guideline = check.get("guideline", check.get("check_name", ""))

        print(f"  [{i+1}] Calling AI for {check_id} on {resource}...")
        fix = get_ai_fix(client, check_id, resource, file_path, guideline)

        if fix:
            sections.append(f"### Finding {i+1}: `{check_id}`\n")
            sections.append(f"**Resource:** `{resource}` in `{file_path}`\n\n")
            sections.append(fix + "\n\n---\n")

        if i < len(findings) - 1:
            time.sleep(1)

    if len(findings) > 5:
        sections.append(f"_... and {len(findings) - 5} more findings. Fix the above first._\n")

    post_pr_comment("".join(sections))


if __name__ == "__main__":
    main()
