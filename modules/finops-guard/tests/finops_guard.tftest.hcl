mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "111122223333"
    }
  }

  mock_resource "aws_kms_key" {
    defaults = {
      arn = "arn:aws:kms:eu-central-1:111122223333:key/11111111-2222-3333-4444-555555555555"
    }
  }

  mock_resource "aws_ce_anomaly_monitor" {
    defaults = {
      arn = "arn:aws:ce::111122223333:anomalymonitor/00000000-0000-0000-0000-000000000000"
    }
  }

  mock_resource "aws_sns_topic" {
    defaults = {
      arn = "arn:aws:sns:eu-central-1:111122223333:test-cost-alerts"
    }
  }
}

variables {
  name_prefix        = "test"
  admin_role_arns    = ["arn:aws:iam::111122223333:role/platform-admin"]
  monthly_budget_usd = 50
}

run "topic_is_encrypted_and_publishable" {
  assert {
    condition     = aws_sns_topic.alerts.kms_master_key_id == module.key.key_arn
    error_message = "The alerts topic must use the module's key."
  }

  assert {
    condition     = jsondecode(aws_sns_topic_policy.alerts.policy).Statement[0].Condition.StringEquals["aws:SourceAccount"] == "111122223333"
    error_message = "Only this account's budgets and anomaly monitors may publish."
  }
}

run "budget_has_actual_and_forecast_alerts" {
  assert {
    condition     = aws_budgets_budget.monthly.limit_amount == "50.00"
    error_message = "The budget limit should be written with two decimals."
  }

  assert {
    condition     = length(aws_budgets_budget.monthly.notification) == 2
    error_message = "The budget needs an actual and a forecast notification."
  }
}

run "anomalies_are_sent_immediately_to_sns" {
  assert {
    condition     = aws_ce_anomaly_subscription.immediate.frequency == "IMMEDIATE"
    error_message = "The anomaly subscription should be IMMEDIATE."
  }

  assert {
    condition     = one(aws_ce_anomaly_subscription.immediate.subscriber).address == aws_sns_topic.alerts.arn
    error_message = "Anomaly alerts must go to the alerts topic."
  }
}

run "rejects_zero_budget" {
  command = plan

  variables {
    monthly_budget_usd = 0
  }

  expect_failures = [var.monthly_budget_usd]
}
