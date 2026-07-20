# G-002 explanation samples

These project-owned samples demonstrate audience changes over the same evidence:
distance 250 px, action `issue_warning`, reason
`player_inside_warning_range`, action score 0.75, confidence gate 0.35.

- **Student:** The guardian was 250 px from the protected door and chose
  `issue_warning`. Its 0.75 score passed the 0.35 confidence setting. Try one
  small threshold change.
- **Teacher:** Ask learners why the 250 px observation activated warning and
  how changing one range demonstrates threshold sensitivity.
- **Professional:** Trace distance=250, selected=issue_warning, score=0.75,
  confidence_gate=0.35; replay identical inputs after changing one parameter.

Templates explain supplied evidence only. They do not reveal private
chain-of-thought and do not determine simulation outcomes.
