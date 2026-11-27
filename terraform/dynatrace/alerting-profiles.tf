resource "dynatrace_alerting_profile" "sre_profile" {
  display_name = "${upper(var.prefix)} ${upper(var.environment)} SRE Alerting"

  rules {
    severity_level   = "AVAILABILITY"
    delay_in_minutes = 0
    tag_filter {
      include_mode = "NONE"
    }
  }

  rules {
    severity_level   = "ERROR"
    delay_in_minutes = 3
    tag_filter {
      include_mode = "NONE"
    }
  }

  rules {
    severity_level   = "RESOURCE_CONTENTION"
    delay_in_minutes = 5
    tag_filter {
      include_mode = "NONE"
    }
  }

  rules {
    severity_level   = "PERFORMANCE"
    delay_in_minutes = 10
    tag_filter {
      include_mode = "NONE"
    }
  }
}

resource "dynatrace_email_notification" "sre_email" {
  name                   = "${var.prefix}-${var.environment}-email-alerts"
  active                 = true
  profile                = dynatrace_alerting_profile.sre_profile.id
  to                     = [var.alert_email]
  subject                = "[{State}] {ProblemSeverity} - {ProblemTitle}"
  body                   = "{ProblemDetailsText}\n\nImpact: {ProblemImpact}\nURL: {ProblemURL}"
  notify_closed_problems = true
}
