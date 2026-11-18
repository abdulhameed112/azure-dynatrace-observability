resource "dynatrace_alerting_profile" "sre_profile" {
  display_name = "${upper(var.prefix)} ${upper(var.environment)} SRE Alerting"

  rules {
    rule {
      severity_level = "AVAILABILITY"
      tag_filter {
        include_mode = "NONE"
      }
      delay_in_minutes = 0
    }

    rule {
      severity_level = "ERROR"
      tag_filter {
        include_mode = "NONE"
      }
      delay_in_minutes = 3
    }

    rule {
      severity_level = "RESOURCE_CONTENTION"
      tag_filter {
        include_mode = "NONE"
      }
      delay_in_minutes = 5
    }

    rule {
      severity_level = "PERFORMANCE"
      tag_filter {
        include_mode = "NONE"
      }
      delay_in_minutes = 10
    }
  }
}

resource "dynatrace_email_notification" "sre_email" {
  name                 = "${var.prefix}-${var.environment}-email-alerts"
  active               = true
  profile              = dynatrace_alerting_profile.sre_profile.id
  to                   = [var.alert_email]
  subject              = "[{State}] {ProblemSeverity} - {ProblemTitle}"
  body                 = "{ProblemDetailsText}\n\nImpact: {ProblemImpact}\nURL: {ProblemURL}"
  notify_closed_problems = true
}
