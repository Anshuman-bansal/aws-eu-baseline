output "alerts_topic_arn" {
  description = "SNS topic receiving budget and anomaly alerts."
  value       = aws_sns_topic.alerts.arn
}

output "budget_name" {
  description = "Name of the monthly budget."
  value       = aws_budgets_budget.monthly.name
}
