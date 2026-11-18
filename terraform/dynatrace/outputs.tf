output "alerting_profile_id" {
  value = dynatrace_alerting_profile.sre_profile.id
}

output "dashboard_id" {
  value = dynatrace_dashboard.golden_signals.id
}
