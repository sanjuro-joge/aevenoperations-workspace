# Wiki Adoption Survey - Implementation Guide

**Version**: 1.0  
**Date**: January 5, 2026  
**Epic**: [#7 - Establish GitHub Wiki](https://github.com/aevenoperation/ai-control-plane-workspace/issues/7)  
**Status**: Ready for Implementation

---

## Purpose

This directory contains all materials needed to conduct the Wiki Adoption Survey to validate Epic #7 acceptance criteria:

> **80%+ of platform engineers** report wiki as primary source for cross-project architecture

---

## Quick Start

### Prerequisites
1. Epic #7 wiki content substantially complete
2. Wiki has been live for at least 2-4 weeks
3. Target audience identified (15-25 platform engineers)
4. Survey platform selected (Microsoft Forms recommended)
5. Team lead buy-in for promoting survey

### Implementation Timeline
- **Week 1**: Survey creation, distribution, collection (7 days open)
- **Week 2**: Analysis, reporting, action planning

### Minimum Viable Survey
If you only have time for quick validation:
1. Use Q4 (Primary Source) only via GitHub Discussions poll
2. Post in #platform-engineering Teams channel
3. Gather 10+ responses
4. Calculate adoption percentage
5. Create 1-2 issues for obvious improvements

---

## Documents in This Package

### 1. Survey Instrument
**File**: [WIKI-ADOPTION-SURVEY.md](./WIKI-ADOPTION-SURVEY.md)

**Contains**:
- Complete 7-question survey design
- Question specifications (type, options, logic)
- Success metrics definition
- Target audience breakdown
- Platform selection guidance (Microsoft Forms vs Google Forms)
- Survey introduction and closing text
- Analysis framework

**Use For**:
- Creating survey in Microsoft Forms/Google Forms
- Understanding question purpose and logic
- Reference during analysis

**Key Sections**:
- Questions Q1-Q7 (complete specifications)
- Target Audience (15-25 engineers)
- Success Metrics (80% primary source adoption)
- Analysis Framework (how to calculate results)

---

### 2. Distribution Plan
**File**: [WIKI-ADOPTION-SURVEY-DISTRIBUTION.md](./WIKI-ADOPTION-SURVEY-DISTRIBUTION.md)

**Contains**:
- Day-by-day distribution timeline (7 days)
- Communication templates for all channels
- Email templates (launch, reminder, close)
- Teams/Slack message templates
- Wiki and README banner markdown
- Response rate monitoring approach
- Risk mitigation strategies

**Use For**:
- Planning survey launch
- Scheduling communications
- Copying message templates
- Tracking daily responses
- Ensuring comprehensive distribution

**Key Sections**:
- Day 1: Launch (all channels)
- Day 4: Midpoint reminder
- Day 7: Close and thank you
- Communication templates (ready to copy)
- Daily tracking sheet

---

### 3. Results Template
**File**: [WIKI-ADOPTION-SURVEY-RESULTS.md](./WIKI-ADOPTION-SURVEY-RESULTS.md)

**Contains**:
- Complete results report template
- Sections for all 7 questions
- Metrics calculation instructions
- Epic #7 validation section
- Action items framework
- Recommendations (if pass/fail)
- Follow-up planning structure

**Use For**:
- Analyzing survey results
- Creating final report
- Validating Epic #7 acceptance criteria
- Identifying improvement actions
- Communicating results to stakeholders

**Key Sections**:
- Executive Summary (fill after analysis)
- Q1-Q7 detailed results (tables and analysis)
- Q4: Epic #7 Validation (CRITICAL)
- Q7: Verbatim Feedback by Theme
- Action Items Summary
- Recommendations (pass/fail paths)

---

### 4. Issue Template
**File**: [WIKI-IMPROVEMENT-ISSUE-TEMPLATE.md](./WIKI-IMPROVEMENT-ISSUE-TEMPLATE.md)

**Contains**:
- GitHub issue template for improvements
- 4 complete examples (content, navigation, quality, feature)
- Issue title format
- Required sections (background, solution, criteria)
- Batch creation checklist
- Labels and linking guidance

**Use For**:
- Creating GitHub issues from survey feedback
- Tracking improvement implementation
- Ensuring consistent issue format
- Planning improvement work

**Key Sections**:
- Issue template structure
- Example 1: Content Gap
- Example 2: Navigation Issue
- Example 3: Quality Issue
- Example 4: Feature Request
- Batch creation checklist

---

## Implementation Steps

### Phase 1: Preparation (1-2 days before launch)

#### Step 1: Review Survey Design
- [ ] Read [WIKI-ADOPTION-SURVEY.md](./WIKI-ADOPTION-SURVEY.md) completely
- [ ] Understand all 7 questions and their purpose
- [ ] Confirm target audience (15-25 engineers)
- [ ] Verify 80% primary source metric is still valid

#### Step 2: Create Survey in Platform
- [ ] Choose platform (Microsoft Forms recommended)
- [ ] Copy questions from WIKI-ADOPTION-SURVEY.md
- [ ] Configure Q1 → Q7 skip logic (if No, skip to Q7)
- [ ] Set anonymous option (optional for respondents)
- [ ] Test survey flow completely
- [ ] Get survey link

#### Step 3: Prepare Communications
- [ ] Copy templates from WIKI-ADOPTION-SURVEY-DISTRIBUTION.md
- [ ] Customize with survey link and dates
- [ ] Update wiki/Home.md banner
- [ ] Update README.md banner
- [ ] Schedule Teams/Slack posts
- [ ] Draft emails (launch, reminder, close)

#### Step 4: Stakeholder Alignment
- [ ] Brief team leads on survey purpose
- [ ] Request they promote to their teams
- [ ] Confirm distribution channel access
- [ ] Set up response tracking spreadsheet

---

### Phase 2: Distribution (7 days)

#### Day 1: Launch (Monday 9:00 AM)
- [ ] Post Teams/Slack announcement (#platform-engineering)
- [ ] Send email to target audience
- [ ] Publish wiki/Home.md banner
- [ ] Publish README.md banner
- [ ] Pin Teams post
- [ ] DM team leads for promotion
- [ ] Monitor for questions

**Use**: WIKI-ADOPTION-SURVEY-DISTRIBUTION.md "Day 1" section

#### Day 2-3: Monitor
- [ ] Track response rate daily
- [ ] Answer questions in Teams
- [ ] Update wiki banner with response count
- [ ] Share progress update (Day 3 afternoon)

#### Day 4: Reminder (Thursday 2:00 PM)
- [ ] Post Teams reminder
- [ ] Send email reminder (if <40% response rate)
- [ ] Update wiki banner ("3 days left")

**Use**: WIKI-ADOPTION-SURVEY-DISTRIBUTION.md "Day 4" section

#### Day 5-6: Final Push
- [ ] Continue monitoring
- [ ] Direct outreach if needed (<50% response)
- [ ] Prepare for Day 7 close

#### Day 7: Close (Sunday 11:59 PM)
- [ ] Post final reminder (morning)
- [ ] Close survey at 11:59 PM
- [ ] Export data immediately
- [ ] Backup data to secure location

**Use**: WIKI-ADOPTION-SURVEY-DISTRIBUTION.md "Day 7" section

---

### Phase 3: Analysis (Week 2, Days 8-10)

#### Day 8: Initial Analysis
- [ ] Send thank you message to Teams
- [ ] Remove wiki and README banners
- [ ] Import data to Excel/Google Sheets
- [ ] Calculate response rate
- [ ] Calculate Q4 primary source %
- [ ] Calculate Q5, Q6 averages
- [ ] Begin reading Q7 responses

#### Day 9: Deep Analysis
- [ ] Analyze all quantitative data (Q1-Q6)
- [ ] Identify Q7 themes (content, navigation, quality, features)
- [ ] Group verbatim quotes by theme
- [ ] Draft results report using template
- [ ] Calculate all metrics vs targets

**Use**: WIKI-ADOPTION-SURVEY-RESULTS.md template

#### Day 10: Finalize Report
- [ ] Complete results report
- [ ] Validate all calculations
- [ ] Write executive summary
- [ ] Write recommendations (pass/fail paths)
- [ ] Review with wiki owner/team lead
- [ ] Prepare presentation for Day 11

---

### Phase 4: Action Planning (Week 2, Days 11-14)

#### Day 11: Present Results
- [ ] Present to platform leadership
- [ ] Share results in team meeting
- [ ] Communicate transparently (show all results)
- [ ] Get buy-in for action items

#### Day 12-13: Create Issues
- [ ] Identify top 3-5 improvement themes from Q7
- [ ] Create GitHub issues using WIKI-IMPROVEMENT-ISSUE-TEMPLATE.md
- [ ] Assign owners for each issue
- [ ] Set target completion dates (2-4 weeks)
- [ ] Link issues to Epic #7

**Use**: WIKI-IMPROVEMENT-ISSUE-TEMPLATE.md

#### Day 14: Update Epic and Communicate
- [ ] Update Epic #7 with adoption metric results
- [ ] Mark acceptance criteria ✅ or ⚠️
- [ ] Publish results report to docs/wiki-planning/
- [ ] Communicate action plan to survey participants
- [ ] Schedule follow-up check-ins

---

## Success Metrics

### Survey Execution Success
- ✅ Survey launched on schedule (Day 1)
- ✅ All communication channels reached
- ✅ Response rate ≥60%
- ✅ Survey closed on Day 7
- ✅ Data exported and analyzed

### Epic #7 Validation Success
- ✅ **Primary Source Adoption ≥80%** (Q4)
- ✅ Awareness ≥90% (Q1)
- ✅ Weekly+ usage ≥70% (Q2)
- ✅ Content quality ≥4.0/5.0 (Q5)
- ✅ Findability ≥4.0/5.0 (Q6)

### Action Planning Success
- ✅ Results report published
- ✅ Top 3 improvement issues created
- ✅ Issues assigned with target dates
- ✅ Epic #7 updated with results
- ✅ Results communicated to team

---

## Common Scenarios

### Scenario 1: Low Response Rate (<40% on Day 4)

**Actions**:
1. Intensify outreach:
   - DM team leads for direct promotion
   - Post in additional channels
   - Send targeted DMs to frequent wiki users
2. Consider extending survey 2-3 days
3. Offer incentive (recognition, coffee card, etc.)
4. Make survey more visible (pin Teams post, bold in email)

**Prevention**:
- Launch on Monday morning
- Get team lead buy-in before launch
- Keep survey short (5 minutes)
- Emphasize impact on improvements

---

### Scenario 2: Primary Source Adoption <80%

**Q4 Result**: <80% report wiki as primary source

**Actions**:
1. **Analyze root causes** from Q4 alternative sources and Q7 feedback
2. **Identify specific gaps** vs alternative sources (other docs, Confluence, etc.)
3. **Create targeted improvement plan**:
   - Quick wins (2 weeks): Fix top pain points
   - Strategic initiatives (4-8 weeks): Address fundamental gaps
4. **Re-survey in 6-8 weeks** after improvements
5. **Communicate progress** weekly to team

**Report Section**: Use "If <80% Adoption" path in WIKI-ADOPTION-SURVEY-RESULTS.md

---

### Scenario 3: Negative Quality/Findability Ratings

**Q5 or Q6 Average**: <4.0/5.0

**Actions**:
1. **Quality issues** (Q5 <4.0):
   - Audit all wiki content for accuracy
   - Add "Last Reviewed" dates
   - Establish content review schedule
   - Update outdated pages
   - Improve consistency
2. **Findability issues** (Q6 <4.0):
   - Restructure navigation
   - Add quick index pages
   - Improve cross-linking
   - Add search keywords
   - Create landing pages

**Cross-reference**: Q7 feedback for specific issues

---

### Scenario 4: Low Q7 Feedback (<50% provide feedback)

**Actions**:
1. **Still valuable**: Even 50% of respondents = significant feedback
2. **Supplement with**:
   - Direct conversations with frequent wiki users
   - GitHub Discussions post for open feedback
   - Team meeting discussion
   - Office hours for wiki feedback
3. **For next survey**:
   - Make Q7 more prominent
   - Add example prompts
   - Emphasize importance in survey intro

---

## FAQ

### Q: When should we run this survey?
**A**: Wait until wiki has been live for at least 2-4 weeks and has substantial content (80%+ of Epic #7 content complete). Ideally after Phase 2b (Content Migration) is complete.

### Q: Can we skip questions?
**A**: All questions are important for comprehensive feedback, but Q4 (Primary Source) is absolutely critical for Epic #7 validation. Minimum viable survey is Q1 + Q4 + Q7.

### Q: Should responses be anonymous?
**A**: Give respondents the choice. Anonymous option reduces bias and encourages honest feedback, but identified responses allow follow-up for clarification.

### Q: What if we don't reach 60% response rate?
**A**: 60% is target, but even 40-50% is valuable. Document response rate in report. Lower response may indicate awareness issues (which is itself important feedback).

### Q: How do we handle contradictory feedback?
**A**: Document all themes proportionally. If 3 say "too much detail" and 2 say "need more detail", both are valid for their use cases. Consider creating content for different audience levels.

### Q: Can we add custom questions?
**A**: Yes, but keep survey short (5-7 min). Additional questions should support Epic #7 validation or address specific concerns. Don't exceed 10 questions total.

### Q: What if adoption is >95%?
**A**: Excellent! This exceeds expectations. Still implement top improvements from Q7. Consider case study for other teams. Plan quarterly surveys to maintain quality.

---

## File Checklist

Use this checklist to ensure you have all materials:

- [x] WIKI-ADOPTION-SURVEY.md (Survey questions and methodology)
- [x] WIKI-ADOPTION-SURVEY-DISTRIBUTION.md (Distribution plan and templates)
- [x] WIKI-ADOPTION-SURVEY-RESULTS.md (Results report template)
- [x] WIKI-IMPROVEMENT-ISSUE-TEMPLATE.md (GitHub issue template)
- [x] WIKI-ADOPTION-SURVEY-README.md (This file - implementation guide)

All files are in: `docs/wiki-planning/`

---

## Support

### Questions or Issues
- **Survey Design**: Review WIKI-ADOPTION-SURVEY.md, contact wiki owner
- **Distribution**: Review WIKI-ADOPTION-SURVEY-DISTRIBUTION.md, contact comms team
- **Analysis**: Review WIKI-ADOPTION-SURVEY-RESULTS.md, contact data analyst
- **GitHub Issues**: Review WIKI-IMPROVEMENT-ISSUE-TEMPLATE.md

### Additional Resources
- [Epic #7](https://github.com/aevenoperation/ai-control-plane-workspace/issues/7) - Parent epic
- [WIKI-REQUIREMENTS.md](../requirements/WIKI-REQUIREMENTS.md) - Full wiki requirements (BA-001, BA-002, BA-003)
- [OWNERSHIP-MATRIX.md](./OWNERSHIP-MATRIX.md) - Section owners for improvement assignments
- [IA-MAP.md](./IA-MAP.md) - Wiki structure for context

---

## Version History

| Version | Date | Changes | Author |
|---------|------|---------|--------|
| 1.0 | 2026-01-05 | Initial creation | Wiki Team |

---

**Document Owner**: Wiki Governance Team  
**Last Updated**: January 5, 2026  
**Status**: Ready for Implementation

---

**Next Steps**:
1. Review all 5 documents in this package
2. Schedule survey launch date (Monday preferred)
3. Create survey in Microsoft Forms
4. Begin Phase 1: Preparation checklist
5. Execute survey and validation as planned

Good luck! 🚀
