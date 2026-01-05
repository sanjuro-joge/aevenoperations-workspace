# Monitoring Dashboards

**Navigation**: [Home](../Home) > [Operations](../Operations) > Monitoring Dashboards

Real-time monitoring dashboards and key performance indicators for the AI Control Plane platform.

---

## Overview

Monitoring dashboards provide real-time visibility into platform health, performance, and business metrics. Use these dashboards to proactively identify issues and track system performance.

---

## Available Dashboards

### [Platform Health](Monitoring-Dashboards/Platform-Health)
Overall platform health, service availability, error rates, and performance metrics.

**Key Metrics**:
- Service availability (%)
- Error rate (requests/sec)
- Response time (ms, p95)
- Active incidents

### [Governance Metrics](Monitoring-Dashboards/Governance-Metrics)
Governance actions, policy compliance, and remediation tracking.

**Key Metrics**:
- Policy compliance rate (%)
- Active policy violations
- Remediation actions taken
- Governance events/day

### [Cost Monitoring](Monitoring-Dashboards/Cost-Monitoring)
Multi-cloud cost tracking, optimization opportunities, and budget alerts.

**Key Metrics**:
- Daily cloud spend ($)
- Month-to-date spend ($)
- Budget utilization (%)
- Cost optimization savings ($)

---

## Dashboard Access

### Azure Portal
1. Navigate to Azure Portal
2. Go to "Monitor" service
3. Select "Dashboards"
4. Choose "AI Control Plane" dashboard

### Application Insights
1. Navigate to Application Insights resource
2. Select "Dashboard" or "Workbooks"
3. Choose relevant dashboard

### Custom Dashboards
Custom dashboards are available in the `.automation/dashboards/` directory.

---

## Key Performance Indicators

### Availability Metrics
- **Service Uptime**: 99.9% target
- **API Availability**: 99.9% target
- **UI Availability**: 99.5% target

### Performance Metrics
- **API Response Time**: < 200ms (p95)
- **UI Load Time**: < 2s
- **Deployment Time**: < 5 minutes

### Reliability Metrics
- **MTTD**: < 5 minutes
- **MTTR**: < 30 minutes
- **Change Success Rate**: > 98%

---

## Alert Configuration

### Critical Alerts
- Service completely down
- Error rate > 5%
- Response time > 1s (p95)

### Warning Alerts
- Error rate > 1%
- Response time > 500ms (p95)
- Resource utilization > 80%

### Info Alerts
- Deployment started
- Configuration changed
- Scheduled maintenance

---

## See Also

- [Operations Overview](Overview) - Operations philosophy
- [Runbooks](Runbooks) - Operational procedures
- [Troubleshooting](Troubleshooting) - Problem solving

---

**Last Updated**: January 5, 2026  
**Section Owner**: SRE Team  
**Review Cycle**: Quarterly
