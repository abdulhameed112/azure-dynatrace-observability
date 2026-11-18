resource "dynatrace_dashboard" "golden_signals" {
  dashboard_metadata {
    name   = "${upper(var.prefix)} Azure Golden Signals"
    shared = true
    owner  = var.alert_email
  }

  tile {
    name       = "Active Problems"
    tile_type  = "OPEN_PROBLEMS"
    configured = true
    bounds {
      top    = 0
      left   = 0
      width  = 304
      height = 152
    }
  }

  tile {
    name       = "Service Health Overview"
    tile_type  = "SERVICES"
    configured = true
    bounds {
      top    = 0
      left   = 304
      width  = 304
      height = 152
    }
  }

  tile {
    name       = "Host Health Overview"
    tile_type  = "HOSTS"
    configured = true
    bounds {
      top    = 0
      left   = 608
      width  = 304
      height = 152
    }
  }

  tile {
    name       = "Service Request Rate"
    tile_type  = "DATA_EXPLORER"
    configured = true
    bounds {
      top    = 152
      left   = 0
      width  = 456
      height = 304
    }
    queries {
      query {
        metric = "builtin:service.requestCount.total:splitBy()"
      }
    }
  }

  tile {
    name       = "Service Response Time (p95)"
    tile_type  = "DATA_EXPLORER"
    configured = true
    bounds {
      top    = 152
      left   = 456
      width  = 456
      height = 304
    }
    queries {
      query {
        metric = "builtin:service.response.time:percentile(95)"
      }
    }
  }
}
