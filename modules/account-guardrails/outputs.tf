output "boundary_policy_arn" {
  description = "ARN of the EU permissions boundary."
  value       = aws_iam_policy.boundary.arn
}
