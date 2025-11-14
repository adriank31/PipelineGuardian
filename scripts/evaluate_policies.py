#!/usr/bin/env python3
"""Evaluate security scan reports against policy thresholds.

This script reads policy files from the policies/ directory and report files from the
reports/ directory. It checks the number of findings and fails the pipeline if
thresholds are exceeded.
"""
import json
import yaml
import sys
import os

REPORTS_DIR = os.environ.get("REPORTS_DIR", "reports")
POLICIES_DIR = os.environ.get("POLICIES_DIR", "policies")


def load_json(path: str):
    try:
        with open(path) as f:
            return json.load(f)
    except Exception as e:
        print(f"Error reading JSON report {path}: {e}")
        return None

def load_yaml(path: str):
    try:
        with open(path) as f:
            return yaml.safe_load(f)
    except Exception as e:
        print(f"Error reading YAML policy {path}: {e}")
        return None

def evaluate_sast():
    policy = load_yaml(os.path.join(POLICIES_DIR, "sast.yml")) or {}
    report = load_json(os.path.join(REPORTS_DIR, "bandit.json")) or {}
    results = report.get("results", [])
    medium_count = sum(1 for r in results if r.get("issue_severity", "").upper() == "MEDIUM")
    high_count = sum(1 for r in results if r.get("issue_severity", "").upper() == "HIGH")
    if policy.get("block_on_high", False) and high_count > 0:
        print(f"SAST policy violation: {high_count} high-severity issues found")
        return False
    if medium_count > policy.get("max_medium", medium_count):
        print(f"SAST policy violation: {medium_count} medium-severity issues exceed limit {policy.get('max_medium')}")
        return False
    return True

def evaluate_container():
    policy = load_yaml(os.path.join(POLICIES_DIR, "container.yml")) or {}
    report = load_json(os.path.join(REPORTS_DIR, "trivy_image.json")) or {}
    # Count critical vulnerabilities
    crit_count = 0
    for result in report.get("Results", []):
        for vuln in result.get("Vulnerabilities", []) or []:
            if vuln.get("Severity", "").upper() == "CRITICAL":
                crit_count += 1
    if policy.get("block_critical_vulns", False) and crit_count > 0:
        print(f"Container policy violation: {crit_count} critical vulnerabilities found in container image")
        return False
    return True

def evaluate_all():
    passed = True
    if not evaluate_sast():
        passed = False
    if not evaluate_container():
        passed = False
    # Additional policy checks can be added here (IaC and supply chain)
    return passed

def main():
    passed = evaluate_all()
    if not passed:
        print("Policy evaluation failed")
        sys.exit(1)
    print("Policy evaluation passed")

if __name__ == "__main__":
    main()
