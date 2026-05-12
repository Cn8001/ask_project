ifneq (,$(wildcard .env))
include .env
export
endif

all: action.plan.md

ASK=./ask.sh
# Phase 1 - FAN-OUT (parallel under make -j)

quality.md: codebase.txt
	cat $< | $(ASK) "Review the following codebase for CODE QUALITY (readability, structure, duplication). Output 5 to 7 markdown bullets, each in the EXACT form: - problem -> fix. Output only the bullets, no preface, no closing remarks. Codebase:" > $@

perf.md: codebase.txt
	cat $< | $(ASK) "Review the following codebase for PERFORMANCE (bottlenecks, inefficiencies). Output 5 to 7 markdown bullets, each in the EXACT form: - issue -> optimization. Output only the bullets, no preface, no closing remarks. Codebase:" > $@

security.md: codebase.txt
	cat $< | $(ASK) "Review the following codebase for SECURITY (vulnerabilities, unsafe patterns). Output 5 to 7 markdown bullets, each in the EXACT form: - risk -> mitigation. Output only the bullets, no preface, no closing remarks. Codebase:" > $@

# Phase 2 - LOCAL SUMMARIZATION (pattern rule, parallel under make -j)

%.sum.md: %.md
	cat $< | $(ASK) "Compress the following markdown review to EXACTLY 5 markdown bullets. Keep only actionable items. Preserve the original 'X -> Y' arrow form. Output only the 5 bullets, no preface, no closing remarks. Review:" > $@

# Phase 3 - CONCAT REPORT (no LLM, shell only)

concatenated.md: quality.sum.md perf.sum.md security.sum.md
	{ \
	  echo "## Code Quality"; \
	  cat quality.sum.md; \
	  echo; \
	  echo "## Performance"; \
	  cat perf.sum.md; \
	  echo; \
	  echo "## Security"; \
	  cat security.sum.md; \
	} > $@

# Phase 4 - FAN-IN #1 (LLM Refine)

refined.md: concatenated.md
	cat $< | $(ASK) "Refine the following report. Keep exactly three sections with markdown headings: '## Code Quality', '## Performance', '## Security'. Remove duplicate or overlapping bullets across sections. Keep only HIGH-SIGNAL, actionable issues. Preserve the 'X -> Y' arrow form. Output only the refined markdown. Report:" > $@

# Phase 5 - FAN-IN #2 (LLM Final)

action.plan.md: refined.md
	cat $< | $(ASK) "Produce a final markdown document titled '# Engineering Action Plan'. Convert the input into a prioritized action list. For each action include a short title, Priority (High | Medium | Low), Effort (Small | Medium | Large), and a numeric execution order starting at 1. Group by priority (High first). End with a short 'Execution Order' section listing the action titles 1..N in the recommended sequence. Output only the markdown. Input:" > $@

clean:
	rm -f quality.md perf.md security.md \
	      quality.sum.md perf.sum.md security.sum.md \
	      concatenated.md refined.md action.plan.md
