output "access_analyzer_arn" {
  description = "ARN of the account Access Analyzer in this region."
  value       = aws_accessanalyzer_analyzer.account.arn
}
