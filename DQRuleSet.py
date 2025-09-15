from flask import Flask, request, jsonify
from sqlalchemy import create_engine, text
from datetime import datetime

app = Flask(__name__)

# Set up the SQLAlchemy engine to connect to your target database
# Replace "sqlite:///test_database.db" with your actual database connection string
DATABASE_URL = "sqlite:///test_database.db"
engine = create_engine(DATABASE_URL)

def calculate_overall_score(rules):
    """Calculates the overall compliance score."""
    total_weighted_score = 0
    total_weight = 0
    compliant_rules_count = 0
    non_compliant_rules_count = 0

    for rule in rules:
        weightage = rule.get('weightage', 1.0)
        severity_factor = {"Low": 1, "Medium": 2, "High": 3, "Critical": 4}.get(rule["severity"], 1)
        rule_score = 100 if rule["complianceStatus"] == "Compliant" else 0

        total_weighted_score += rule_score * weightage * severity_factor
        total_weight += weightage * severity_factor

        if rule["complianceStatus"] == "Compliant":
            compliant_rules_count += 1
        else:
            non_compliant_rules_count += 1

    overall_score = (total_weighted_score / total_weight) if total_weight else 0

    return round(overall_score, 2), compliant_rules_count, non_compliant_rules_count

@app.route('/execute_rules', methods=['POST'])
def execute_rules():
    # Parse the input JSON
    input_data = request.json
    rule_set = input_data.get('ruleSet', {})
    rules = input_data.get('rules', [])

    # Initialize the result list to hold rule execution results
    execution_results = []

    # Iterate over each rule in the input
    for rule in rules:
        rule_id = rule['ruleID']
        rule_name = rule['dqRuleName']
        description = rule['dqRuleDescription']
        rule_sql = rule['dqRuleDefinition']
        severity = rule['dqRuleSeverity']
        weightage = 0.3  # Assign default or retrieve from rule properties
        dq_metric_type = rule.get("dqMetricType", "Unknown")
        metric_threshold_value = rule.get("metricThresholdValue", 0)

        # Execute the SQL rule using SQLAlchemy
        with engine.connect() as connection:
            try:
                result = connection.execute(text(rule_sql)).fetchall()
                non_compliant_count = len(result)
                total_records_checked = non_compliant_count  # Assuming this query returns only non-compliant records

                # Determine compliance status
                compliance_status = "Compliant" if non_compliant_count == 0 else "Non-Compliant"
            except Exception as e:
                compliance_status = "Error"
                non_compliant_count = -1
                total_records_checked = -1
                print(f"Error executing rule {rule_name}: {e}")

        # Build the rule result dictionary
        rule_result = {
            "ruleID": rule_id,
            "ruleName": rule_name,
            "description": description,
            "severity": severity,
            "weightage": weightage,
            "complianceStatus": compliance_status,
            "dqRuleMetricType": dq_metric_type,
            "dqRuleMetricValue": non_compliant_count,
            "metricThresholdValue": metric_threshold_value,
            "nonCompliantRecordsCount": non_compliant_count,
            "totalRecordsChecked": total_records_checked
        }

        # Add the rule result to the final results list
        execution_results.append(rule_result)

    # Calculate the overall compliance score
    overall_compliance_score, compliant_rules, non_compliant_rules = calculate_overall_score(execution_results)

    # Build the final JSON output following the given data quality execution result format
    result_json = {
        "assetID": rule_set["assetID"],
        "assetType": rule_set["assetType"],
        "customerID": rule_set["customerID"],
        "ruleSet": {
            "ruleSetID": rule_set["ruleSetID"],
            "ruleSetName": rule_set["ruleSetName"],
            "executionID": "RSE-45678",  # Generate or use a unique execution ID
            "executionDate": datetime.utcnow().isoformat() + 'Z',  # Get the current UTC timestamp
            "executionStatus": "Completed",
            "rules": execution_results,
            "overallComplianceScore": overall_compliance_score,
            "totalRules": len(execution_results),
            "compliantRules": compliant_rules,
            "nonCompliantRules": non_compliant_rules
        }
    }

    # Return the JSON response
    return jsonify(result_json)

if __name__ == '__main__':
    app.run(debug=True, host='0.0.0.0', port=5000)
