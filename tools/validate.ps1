[CmdletBinding()]
param(
  [string]$RepositoryRoot = ''
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

if ([string]::IsNullOrWhiteSpace($RepositoryRoot)) {
  $RepositoryRoot = Split-Path -Parent $PSScriptRoot
}
$RepositoryRoot = (Resolve-Path -LiteralPath $RepositoryRoot).Path

$script:Failures = [System.Collections.Generic.List[string]]::new()
$script:Checks = 0

function Test-Requirement {
  param(
    [bool]$Condition,
    [string]$Message
  )
  $script:Checks++
  if (-not $Condition) {
    $script:Failures.Add($Message)
    Write-Host "FAIL: $Message" -ForegroundColor Red
  }
}

function Get-RepositoryText {
  param([string]$RelativePath)
  return Get-Content -Raw -LiteralPath (Join-Path $RepositoryRoot $RelativePath)
}

$requiredFiles = @(
  '.editorconfig', '.gitattributes', '.gitignore', 'AGENTS.md', 'LICENSE',
  'README.md', 'THIRD_PARTY_NOTICES.md', 'project.godot',
  'game/main.tscn', 'game/presentation/main.gd', 'game/assets/brain-icon.svg',
  'game/presentation/demo_ux_state.gd',
  'game/simulation/decision_record.gd',
  'game/simulation/guardian_policy.gd',
  'game/simulation/door_keeper_simulation.gd',
  'game/simulation/brain_configuration.gd',
  'game/learning/learning_concept_detector.gd',
  'game/learning/explanation_provider.gd',
  'game/learning/local_deterministic_explanation_provider.gd',
  'game/learning/optional_openai_explanation_provider.gd',
  'game/learning/mock_openai_explanation_provider.gd',
  'game/learning/explanation_service.gd',
  'game/learning/experiment_record.gd',
  'game/learning/experiment_manager.gd',
  'game/learning/research_engine.gd',
  'game/learning/research_notebook.gd',
  'game/learning/knowledge_graph.gd',
  'game/learning/research_reflection.gd',
  'game/learning/scientist_journey.gd',
  'game/learning/research_report.gd',
  'game/presentation/wonder_state.gd',
  'game/presentation/laboratory_audio.gd',
  'tests/run_g001_tests.gd',
  'tests/run_g002_tests.gd',
  'tests/run_g003a_tests.gd',
  'tests/run_g003a_interaction_checks.gd',
  'tests/run_g003b_demo_driver.gd',
  'tests/run_g004_tests.gd',
  'tests/run_g004_interaction_checks.gd',
  'tests/run_g005_tests.gd',
  'tests/run_g005_demo_driver.gd',
  'tests/run_g005_interaction_checks.gd',
  'tests/run_g006_tests.gd',
  'tests/run_g006_journey_driver.gd',
  'tests/run_g006_interaction_checks.gd',
  'export_presets.cfg',
  'tools/run-godot-checks.ps1',
  'tools/build-windows-release.ps1',
  'tools/test-windows-release.ps1',
  'tools/validate-submission.ps1',
  'content/door_keeper_g001.md',
  'content/guardian_presets_g002.json',
  'content/explanation_samples_g002.md',
  'content/structured_explanation_sample_g002.json',
  'content/experiment_comparison_sample_g002.json',
  'content/README.md', 'tests/README.md', 'tools/README.md',
  'docs/PRODUCT_VISION.md', 'docs/DESIGN_PRINCIPLES.md',
  'docs/LEARNING_FRAMEWORK.md', 'docs/SAFETY_MODEL.md',
  'docs/ARCHITECTURE.md', 'docs/ROADMAP.md',
  'docs/HACKATHON_STRATEGY.md', 'docs/DEMO_PLAN.md',
  'docs/ASSET_REGISTER.md', 'docs/DEPENDENCY_REGISTER.md',
  'docs/AI_USAGE_DISCLOSURE.md', 'docs/DECISIONS/README.md',
  'docs/GOALS/G-000-product-foundation.md',
  'docs/GOALS/G-001-walking-simulation.md',
  'docs/GOALS/G-002-brain-builder-learning-inspector.md',
  'docs/GOALS/G-003A-demo-ux-onboarding.md',
  'docs/GOALS/G-003A-interaction-validation.md',
  'docs/GOALS/G-003B-submission-readiness.md',
  'docs/GOALS/G-004-curiosity-engine.md',
  'docs/GOALS/G-005-wonder-reflection.md',
  'docs/GOALS/G-006-scientists-journey.md',
  'docs/JUDGE_TESTING.md',
  'docs/DEVPOST_SUBMISSION.md',
  'docs/VIDEO_SCRIPT.md',
  'docs/SUBMISSION_HANDOFF.md',
  'docs/DECISIONS/0002-g002-evidence-first-learning-boundary.md',
  'docs/DECISIONS/0003-g002-bounded-experiment-records.md',
  'docs/DECISIONS/0004-g003a-state-observed-guide.md',
  'docs/DECISIONS/0005-g004-evidence-earned-progression.md',
  'docs/DECISIONS/0006-g005-evidence-bound-wonder.md',
  'docs/DECISIONS/0007-g006-local-scientist-report.md'
)

$requiredDirectories = @(
  'game', 'game/presentation', 'game/simulation', 'game/learning', 'game/adapters',
  'content', 'tests', 'tools', 'docs', 'docs/DECISIONS', 'docs/GOALS'
)

foreach ($relativePath in $requiredFiles) {
  Test-Requirement (Test-Path -LiteralPath (Join-Path $RepositoryRoot $relativePath) -PathType Leaf) "Missing required file: $relativePath"
}
foreach ($relativePath in $requiredDirectories) {
  Test-Requirement (Test-Path -LiteralPath (Join-Path $RepositoryRoot $relativePath) -PathType Container) "Missing required directory: $relativePath"
}

if ($script:Failures.Count -eq 0) {
  $project = Get-RepositoryText 'project.godot'
  $scene = Get-RepositoryText 'game/main.tscn'
  $entryScript = Get-RepositoryText 'game/presentation/main.gd'
  Test-Requirement ($project -match '(?m)^config_version=5$') 'project.godot must use Godot config_version=5.'
  Test-Requirement ($project -match 'config/name="brAIn"') 'Godot application name must be brAIn.'
  Test-Requirement ($project -match 'run/main_scene="res://game/main.tscn"') 'Godot main scene must point to game/main.tscn.'
  Test-Requirement ($project -match 'config/features=PackedStringArray\("4\.6"\)') 'project.godot must pin the Godot 4.6 feature version.'
  Test-Requirement ($project -match 'renderer/rendering_method="gl_compatibility"') 'project.godot must use the Compatibility rendering method.'
  Test-Requirement ($project -match 'gl_compatibility/driver\.windows="opengl3"') 'project.godot must pin the native OpenGL 3 Windows Compatibility driver.'
  Test-Requirement ($scene -match 'res://game/presentation/main.gd') 'Main scene must load the presentation entry script.'
  Test-Requirement ($entryScript -match 'extends Node2D') 'Presentation entry script must extend Node2D.'
  Test-Requirement ($entryScript -match 'brAIn') 'Presentation must visibly identify brAIn.'
  Test-Requirement ($entryScript -match 'PROTECTED') 'Presentation must visibly identify the protected doorway.'
  Test-Requirement ($entryScript -match 'KEY_R') 'Presentation must provide a reset control.'
  foreach ($mode in @('BUILD', 'SIMULATE', 'EXPERIENCE', 'INSPECT', 'IMPROVE')) {
    Test-Requirement ($entryScript -match $mode) "Presentation is missing G-002 mode: $mode"
  }
  foreach ($inspectorEvidence in @('observed_player_position', 'distance_to_guarded_area', 'memory_flags', 'candidate_scores', 'selected_action', 'reason_code', 'thresholds', 'active_configuration', 'randomness_used')) {
    Test-Requirement ($entryScript -match $inspectorEvidence) "User-facing inspector is missing evidence: $inspectorEvidence"
  }
  Test-Requirement ($entryScript -match 'DRAFT.*APPLIED|DRAFT') 'Brain Builder must visibly distinguish draft and applied configuration.'
  Test-Requirement ($entryScript -match 'LOCAL.*OFFLINE') 'Presentation must identify the default local/offline provider.'
  foreach ($g003aCopy in @('FIRST-TIME GUIDE', 'GUIDED EXPERIMENT', 'UNAPPLIED EDITS', 'HELP  H', 'RESEARCH  G', 'EDUCATIONAL EXPLANATION')) {
    Test-Requirement ($entryScript -match [regex]::Escape($g003aCopy)) "G-003A presentation is missing required UX copy: $g003aCopy"
  }
  Test-Requirement ($entryScript -match 'active_marker.*>') 'Active navigation state must have a non-colour marker.'

  $sharedDocs = @(
    'docs/PRODUCT_VISION.md', 'docs/DESIGN_PRINCIPLES.md',
    'docs/LEARNING_FRAMEWORK.md', 'docs/ARCHITECTURE.md',
    'docs/HACKATHON_STRATEGY.md'
  )
  foreach ($relativePath in $sharedDocs) {
    $text = Get-RepositoryText $relativePath
    Test-Requirement ($text -match 'Door Keeper') "$relativePath must identify The Door Keeper."
  }

  $architecture = Get-RepositoryText 'docs/ARCHITECTURE.md'
  Test-Requirement ($architecture -match 'deterministic simulation') 'Architecture must define deterministic simulation.'
  Test-Requirement ($architecture -match 'structured evidence') 'Architecture must define structured evidence.'
  Test-Requirement ($architecture -match 'local template') 'Architecture must define the offline local explanation fallback.'
  Test-Requirement ($architecture -match 'optional GPT-5\.6') 'Architecture must keep GPT-5.6 optional.'

  $assetRegister = Get-RepositoryText 'docs/ASSET_REGISTER.md'
  $dependencyRegister = Get-RepositoryText 'docs/DEPENDENCY_REGISTER.md'
  Test-Requirement ($assetRegister -match 'Exact licence') 'Asset register must include an exact-licence field.'
  Test-Requirement ($assetRegister -match 'Retrieved') 'Asset register must include a retrieval-date field.'
  Test-Requirement ($assetRegister -match 'Modified') 'Asset register must include a modification field.'
  Test-Requirement ($dependencyRegister -match 'Replacement/fallback') 'Dependency register must include replacement/fallback.'
  Test-Requirement ($dependencyRegister -match 'Godot Engine 4\.6\.3 stable') 'Dependency register must record the pinned Godot 4.6.3 stable version.'

  $g001 = Get-RepositoryText 'docs/GOALS/G-001-walking-simulation.md'
  Test-Requirement ($g001 -match 'Playable Room and Deterministic Guardian') 'G-001 goal must describe the playable room and deterministic guardian.'
  Test-Requirement ($g001 -match 'Status: active|Status: complete') 'G-001 must have an active or complete status.'
  $simulationCode = @(Get-ChildItem -LiteralPath (Join-Path $RepositoryRoot 'game/simulation') -Recurse -File -ErrorAction SilentlyContinue | Where-Object { $_.Extension -in @('.gd', '.cs') })
  Test-Requirement ($simulationCode.Count -eq 4) 'Simulation must contain the three G-001 scripts plus bounded brain configuration.'
  foreach ($file in $simulationCode) {
    $simulationText = Get-Content -Raw -LiteralPath $file.FullName
    Test-Requirement ($simulationText -notmatch '(?m)^extends (Node|Node2D|Control|CharacterBody)') "Simulation domain script depends on a presentation Node: $($file.Name)"
  }

  $recordModel = Get-RepositoryText 'game/simulation/decision_record.gd'
  foreach ($field in @('simulation_tick', 'sequence_number', 'observed_player_position', 'distance_to_guarded_area', 'inside_warning_range', 'inside_blocking_range', 'active_guardian_state', 'candidate_actions', 'selected_action', 'reason_code', 'thresholds', 'deterministic_seed', 'randomness_used')) {
    Test-Requirement ($recordModel -match [regex]::Escape($field)) "Decision record is missing required field: $field"
  }

  $guardianPolicy = Get-RepositoryText 'game/simulation/guardian_policy.gd'
  foreach ($state in @('idle', 'observe', 'warn', 'block', 'return')) {
    Test-Requirement ($guardianPolicy -match ('STATE_' + $state.ToUpperInvariant())) "Guardian policy is missing state: $state"
  }
  Test-Requirement ($guardianPolicy -notmatch 'randf|randi|RandomNumberGenerator') 'Guardian policy must not use unseeded randomness.'

  $brainConfiguration = Get-RepositoryText 'game/simulation/brain_configuration.gd'
  foreach ($parameter in @('observation_range', 'warning_range', 'blocking_range', 'warning_priority', 'blocking_priority', 'confidence_threshold', 'remember_intrusion')) {
    Test-Requirement ($brainConfiguration -match $parameter) "Brain configuration is missing parameter: $parameter"
  }
  foreach ($preset in @('Balanced Guardian', 'Overprotective Guardian', 'Easily Distracted Guardian')) {
    Test-Requirement ($brainConfiguration -match [regex]::Escape($preset)) "Brain configuration is missing preset: $preset"
  }

  $learningCode = @(Get-ChildItem -LiteralPath (Join-Path $RepositoryRoot 'game/learning') -Recurse -File | Where-Object { $_.Extension -eq '.gd' })
  foreach ($file in $learningCode) {
    $learningText = Get-Content -Raw -LiteralPath $file.FullName
    Test-Requirement ($learningText -notmatch '(?m)^extends (Node|Node2D|Control|CharacterBody)') "Learning domain script depends on a presentation Node: $($file.Name)"
  }
  $optionalProvider = Get-RepositoryText 'game/learning/optional_openai_explanation_provider.gd'
  $providerContract = (Get-RepositoryText 'game/learning/explanation_provider.gd') + $optionalProvider
  Test-Requirement ($optionalProvider -match 'MODEL_ALIAS := "gpt-5\.6"') 'Optional provider must target the documented GPT-5.6 alias.'
  Test-Requirement ($optionalProvider -match 'enabled: bool = false') 'Optional provider must be disabled by default.'
  Test-Requirement ($optionalProvider -match 'OPENAI_API_KEY') 'Optional provider must document environment-based credentials.'
  foreach ($task in @('rewrite_explanation', 'suggest_experiment', 'explain_concept', 'compare_experiments')) {
    Test-Requirement ($providerContract -match $task) "Optional provider is missing bounded task: $task"
  }
  Test-Requirement ($optionalProvider -match 'REQUEST_TIMEOUT_SECONDS := 15') 'Optional-provider schema must define timeout handling.'
  Test-Requirement ($optionalProvider -match 'MAX_OUTPUT_CHARACTERS := 2000') 'Optional-provider schema must bound output.'
  Test-Requirement ($optionalProvider -notmatch '\b(HTTPRequest|HTTPClient|WebSocket|ENet)\b|api\.openai\.com') 'G-002 optional provider must not include an unreviewed production transport.'

  $conceptDetector = Get-RepositoryText 'game/learning/learning_concept_detector.gd'
  foreach ($conceptField in @('threshold_sensitivity', 'overprotective_behavior', 'under_protective_behavior', 'student_explanation', 'suggested_experiment')) {
    Test-Requirement ($conceptDetector -match $conceptField) "Learning concept detector is missing: $conceptField"
  }

  $researchEngine = Get-RepositoryText 'game/learning/research_engine.gd'
  foreach ($researchMarker in @('CANONICAL_QUESTION', 'set_custom_hypothesis', 'hypothesis_locked', 'complete_investigation', 'Supported', 'Partially Supported', 'Contradicted by Evidence', 'evidence', 'next_experiment')) {
    Test-Requirement ($researchEngine -match [regex]::Escape($researchMarker)) "G-004 research engine is missing: $researchMarker"
  }
  Test-Requirement ($researchEngine -match 'useful discovery, not a failure') 'Contradicted hypotheses must receive explicit non-punitive language.'
  Test-Requirement ($researchEngine -notmatch '(?m)^extends (Node|Node2D|Control|CharacterBody)') 'Research engine must remain presentation-independent.'

  $researchNotebook = Get-RepositoryText 'game/learning/research_notebook.gd'
  foreach ($notebookMarker in @('MAX_ENTRIES := 50', 'XP_INVESTIGATION := 20', 'XP_EVIDENCE_COMPARISON := 10', 'XP_CONCEPT_UNLOCK := 5', 'research_question', 'hypothesis', 'evidence', 'conclusion', 'concepts', 'next_experiment', 'already_recorded', 'save_to_path', 'load_from_path')) {
    Test-Requirement ($researchNotebook -match [regex]::Escape($notebookMarker)) "G-004 notebook is missing: $notebookMarker"
  }
  $knowledgeGraph = Get-RepositoryText 'game/learning/knowledge_graph.gd'
  foreach ($conceptId in @('hypothesis_testing', 'threshold_sensitivity', 'controlled_comparison', 'overprotective_behavior', 'under_protective_behavior', 'conflicting_priorities', 'memory_effect')) {
    Test-Requirement ($knowledgeGraph -match [regex]::Escape($conceptId)) "G-004 Knowledge Graph is missing node: $conceptId"
  }
  foreach ($presentationMarker in @('RESEARCH QUESTION', 'PREDICT BEFORE YOU TEST', 'WRITE YOUR OWN', 'EVIDENCE  [OBSERVED BEFORE EXPLANATION]', 'RESEARCH NOTEBOOK', 'KNOWLEDGE GRAPH', 'NEXT EXPERIMENT', 'Research XP')) {
    Test-Requirement ($entryScript -match [regex]::Escape($presentationMarker)) "G-004 presentation is missing: $presentationMarker"
  }
  $g004EvidencePosition = $entryScript.IndexOf('EVIDENCE  [OBSERVED BEFORE EXPLANATION]')
  $g004OutcomePosition = if ($g004EvidencePosition -ge 0) { $entryScript.IndexOf('OUTCOME  %s', $g004EvidencePosition) } else { -1 }
  Test-Requirement ($g004EvidencePosition -ge 0 -and $g004OutcomePosition -gt $g004EvidencePosition) 'G-004 result must define evidence before outcome explanation.'

  $experimentRecord = Get-RepositoryText 'game/learning/experiment_record.gd'
  foreach ($experimentField in @('experiment_id', 'deterministic_sequence_id', 'configuration', 'initial_state', 'state_transitions', 'final_guardian_state', 'warning_count', 'block_count', 'reached_protected_area', 'first_warning_evidence', 'first_block_evidence', 'detected_learning_concepts', 'explanation_provider', 'deterministic_seed', 'randomness_used')) {
    Test-Requirement ($experimentRecord -match $experimentField) "Experiment record is missing required field: $experimentField"
  }
  $experimentManager = Get-RepositoryText 'game/learning/experiment_manager.gd'
  foreach ($comparisonField in @('configuration_changes', 'changed_state_transitions', 'warning_count_delta', 'block_count_delta', 'protected_area_outcome_changed', 'educational_conclusion')) {
    Test-Requirement ($experimentManager -match $comparisonField) "Experiment comparison is missing evidence: $comparisonField"
  }

  $tests = Get-RepositoryText 'tests/run_g001_tests.gd'
  foreach ($coverage in @('identical_inputs', 'fixed_tick_four_direction_movement', 'threshold_states', 'return_to_post', 'decision_record_contract', 'reset_restores_initial_state', 'invalid_state_is_recovered')) {
    Test-Requirement ($tests -match [regex]::Escape($coverage)) "G-001 deterministic tests are missing coverage: $coverage"
  }

  $g002Tests = Get-RepositoryText 'tests/run_g002_tests.gd'
  foreach ($coverage in @('default_brain_configuration_validity', 'configuration_validation_and_presets', 'apply_and_reset_preserve_configuration', 'restore_defaults', 'configured_replay_is_deterministic', 'presets_change_policy_behavior', 'priority_and_confidence_change_policy', 'intrusion_memory', 'local_explanations_for_each_audience', 'identical_evidence_produces_identical_explanation', 'explanations_do_not_invent_hidden_claims', 'optional_provider_is_safe_and_falls_back', 'mock_provider_success_and_failure', 'invalid_provider_output_falls_back', 'optional_provider_makes_no_automatic_calls', 'concept_detection', 'experiment_snapshot_baseline_and_comparison', 'experiment_record_completeness_and_bound', 'presentation_workflow_integration')) {
    Test-Requirement ($g002Tests -match [regex]::Escape($coverage)) "G-002 deterministic tests are missing coverage: $coverage"
  }

  $demoUX = Get-RepositoryText 'game/presentation/demo_ux_state.gd'
  foreach ($guideGate in @('balanced_ready', 'balanced_decision', 'inspect_balanced', 'pin_baseline', 'overprotective_ready', 'overprotective_decision', 'comparison_ready')) {
    Test-Requirement ($demoUX -match $guideGate) "G-003A guide is missing real-state gate: $guideGate"
  }
  foreach ($onboardingControl in @('WASD', 'Press R', 'Press 1–5', 'E records', 'B pins', 'C compares', 'offline')) {
    Test-Requirement ($demoUX -match [regex]::Escape($onboardingControl)) "G-003A onboarding is missing actual control/capability: $onboardingControl"
  }

  $g003aTests = Get-RepositoryText 'tests/run_g003a_tests.gd'
  foreach ($coverage in @('onboarding_first_launch_progression', 'onboarding_skip_and_reopen', 'guide_requires_real_state', 'canonical_guide_completion', 'canonical_demo_is_deterministic', 'edited_and_applied_state', 'feedback_and_availability_states', 'local_fallback_presentation', 'gpt_output_cannot_modify_simulation', 'keyboard_escape_routes_prevent_traps', 'visible_copy_avoids_prohibited_claims')) {
    Test-Requirement ($g003aTests -match [regex]::Escape($coverage)) "G-003A focused tests are missing coverage: $coverage"
  }

  $g003aInteraction = Get-RepositoryText 'tests/run_g003a_interaction_checks.gd'
  foreach ($interactionId in 1..30) {
    Test-Requirement ($g003aInteraction -match ('"I{0:d2}"' -f $interactionId)) ("G-003A autonomous interaction audit is missing I{0:d2}." -f $interactionId)
  }
  Test-Requirement ($g003aInteraction -match 'frame_post_draw') 'G-003A interaction audit must capture rendered frames.'
  Test-Requirement ($g003aInteraction -match '1280, 720') 'G-003A interaction audit must validate 1280x720.'

  $g004Tests = Get-RepositoryText 'tests/run_g004_tests.gd'
  foreach ($coverage in @('question_and_hypothesis', 'outcome_classifications', 'notebook_xp_and_idempotency', 'knowledge_graph', 'persistence', 'custom_hypothesis')) {
    Test-Requirement ($g004Tests -match [regex]::Escape($coverage)) "G-004 deterministic tests are missing coverage: $coverage"
  }
  $g004Interaction = Get-RepositoryText 'tests/run_g004_interaction_checks.gd'
  foreach ($interactionId in 1..20) {
    Test-Requirement ($g004Interaction -match ('"R{0:d2}"' -f $interactionId)) ("G-004 rendered audit is missing R{0:d2}." -f $interactionId)
  }
  Test-Requirement ($g004Interaction -match 'g004-rendered-notebook') 'G-004 rendered audit must isolate its persistence fixture.'

  $g005Tests = Get-RepositoryText 'tests/run_g005_tests.gd'
  foreach ($coverage in @('_test_reflection', '_test_wonder_state', '_test_audio', 'changes their mind', 'LOOP_DISABLED')) {
    Test-Requirement ($g005Tests -match [regex]::Escape($coverage)) "G-005 deterministic tests are missing coverage: $coverage"
  }
  $g005Demo = Get-RepositoryText 'tests/run_g005_demo_driver.gd'
  foreach ($demoMarker in @('Input.parse_input_event', '_run_investigation(presentation, 1)', '_run_investigation(presentation, 2)', '_run_investigation(presentation, 3)', 'reflection_visible')) {
    Test-Requirement ($g005Demo -match [regex]::Escape($demoMarker)) "G-005 public-input driver is missing: $demoMarker"
  }
  $g005Interaction = Get-RepositoryText 'tests/run_g005_interaction_checks.gd'
  foreach ($interactionId in 1..9) {
    Test-Requirement ($g005Interaction -match ('"W{0:d2}"' -f $interactionId)) ("G-005 rendered audit is missing W{0:d2}." -f $interactionId)
  }
  Test-Requirement ($g005Interaction -match 'frame_post_draw') 'G-005 rendered audit must capture rendered frames.'

  $scientistJourney = Get-RepositoryText 'game/learning/scientist_journey.gd'
  foreach ($journeyMarker in @('investigations_completed', 'hypotheses_tested', 'supported_count', 'partial_count', 'contradicted_count', 'concepts_discovered', 'research_xp', 'evidence_records_reviewed', 'timeline', 'remaining_concepts', 'future_investigations', 'continually improving their understanding')) {
    Test-Requirement ($scientistJourney -match [regex]::Escape($journeyMarker)) "G-006 Scientist's Journey is missing: $journeyMarker"
  }
  $researchReport = Get-RepositoryText 'game/learning/research_report.gd'
  foreach ($reportMarker in @('Scientist Profile', 'Research Timeline', 'Knowledge Graph Progress', 'Key discoveries', 'Remaining concepts', 'Future Recommended Investigations', 'Final Reflection', 'Generated locally')) {
    Test-Requirement ($researchReport -match [regex]::Escape($reportMarker)) "G-006 Research Report is missing: $reportMarker"
  }
  $g006Tests = Get-RepositoryText 'tests/run_g006_tests.gd'
  foreach ($coverage in @('_test_journey', '_test_report', 'without completed investigations', 'safely escape', 'not deterministic')) {
    Test-Requirement ($g006Tests -match [regex]::Escape($coverage)) "G-006 tests are missing coverage: $coverage"
  }
  $g006Journey = Get-RepositoryText 'tests/run_g006_journey_driver.gd'
  foreach ($driverMarker in @('Input.parse_input_event', 'KEY_F', 'KEY_RIGHT', 'KEY_X', 'Fresh application state')) {
    Test-Requirement ($g006Journey -match [regex]::Escape($driverMarker)) "G-006 public journey driver is missing: $driverMarker"
  }
  $g006Interaction = Get-RepositoryText 'tests/run_g006_interaction_checks.gd'
  foreach ($interactionId in 1..12) {
    Test-Requirement ($g006Interaction -match ('"J{0:d2}"' -f $interactionId)) ("G-006 rendered audit is missing J{0:d2}." -f $interactionId)
  }
  Test-Requirement ($g006Interaction -match 'frame_post_draw') 'G-006 rendered audit must capture rendered frames.'

  $godotHelper = Get-RepositoryText 'tools/run-godot-checks.ps1'
  Test-Requirement ($godotHelper -match '_console\.exe') 'Godot automation helper must select the console executable.'
  Test-Requirement ($godotHelper -match "EditorImport.*--headless.*--editor.*--path.*--quit") 'Godot helper must use the approved headless editor/import command.'
  Test-Requirement ($godotHelper -match "MainLaunch.*--headless.*--path.*--quit-after.*'2'") 'Godot helper must use the approved bounded headless launch command.'
  Test-Requirement ($godotHelper -match "G002.*--headless.*--rendering-method.*gl_compatibility") 'Presentation integration test must remain headless and force Compatibility rendering.'
  Test-Requirement ($godotHelper -match "G003A.*--headless.*--rendering-method.*gl_compatibility") 'G-003A UX tests must remain headless and force Compatibility rendering.'
  Test-Requirement ($godotHelper -match "G003AInteraction.*--rendering-method.*gl_compatibility.*run_g003a_interaction_checks") 'G-003A rendered audit must force Compatibility and use the bounded interaction script.'
  Test-Requirement ($godotHelper -match "G004.*--headless.*--rendering-method.*gl_compatibility.*run_g004_tests") 'G-004 domain tests must remain headless and force Compatibility.'
  Test-Requirement ($godotHelper -match "G004Interaction.*--rendering-method.*gl_compatibility.*run_g004_interaction_checks") 'G-004 rendered audit must force Compatibility and use its bounded script.'
  Test-Requirement ($godotHelper -match "G005.*--headless.*--rendering-method.*gl_compatibility.*run_g005_tests") 'G-005 deterministic tests must remain headless and force Compatibility.'
  Test-Requirement ($godotHelper -match "G005Demo.*--headless.*--rendering-method.*gl_compatibility.*run_g005_demo_driver") 'G-005 public-input driver must remain headless and force Compatibility.'
  Test-Requirement ($godotHelper -match "G005Interaction.*--rendering-method.*gl_compatibility.*run_g005_interaction_checks") 'G-005 rendered audit must force Compatibility and use its bounded script.'
  Test-Requirement ($godotHelper -match "G006.*--headless.*--rendering-method.*gl_compatibility.*run_g006_tests") 'G-006 deterministic tests must remain headless and force Compatibility.'
  Test-Requirement ($godotHelper -match "G006Journey.*--headless.*--rendering-method.*gl_compatibility.*run_g006_journey_driver") 'G-006 journey driver must remain headless and force Compatibility.'
  Test-Requirement ($godotHelper -match "G006Interaction.*--rendering-method.*gl_compatibility.*run_g006_interaction_checks") 'G-006 rendered audit must force Compatibility and use its bounded script.'

  $exportPreset = Get-RepositoryText 'export_presets.cfg'
  Test-Requirement ($exportPreset -match 'name="Windows Desktop"') 'Release preset must define Windows Desktop.'
  Test-Requirement ($exportPreset -match 'binary_format/architecture="x86_64"') 'Windows release must target x86-64.'
  Test-Requirement ($exportPreset -match 'binary_format/embed_pck=true') 'Windows release must embed its project pack.'
  Test-Requirement ($exportPreset -match 'exclude_filter="tests/\*, tools/\*, docs/\*"') 'Release must exclude test drivers, tools, and internal docs.'

  $releaseBuilder = Get-RepositoryText 'tools/build-windows-release.ps1'
  Test-Requirement ($releaseBuilder -match '_console\.exe') 'Release builder must use the pinned console executable.'
  Test-Requirement ($releaseBuilder -match "(?s)--headless.*--rendering-method.*gl_compatibility.*--export-release") 'Release builder must export headlessly with Compatibility.'
  Test-Requirement ($releaseBuilder -match 'SHA256SUMS') 'Release builder must create a checksum manifest.'
  Test-Requirement ($releaseBuilder -match 'JUDGE_TESTING') 'Release builder must package judge instructions.'

  $releaseTester = Get-RepositoryText 'tools/test-windows-release.ps1'
  Test-Requirement ($releaseTester -match "--headless.*--rendering-method.*gl_compatibility.*--quit-after.*'2'") 'Exported-build test must be bounded, headless, and force Compatibility.'
  Test-Requirement ($releaseTester -match "brAIn G-006 Scientist's Journey launched") 'Exported-build test must require the G-006 launch marker.'

  $g003bDemo = Get-RepositoryText 'tests/run_g003b_demo_driver.gd'
  foreach ($demoMarker in @('Input.parse_input_event', '_run_canonical_flow(presentation, 1)', '_run_canonical_flow(presentation, 2)', 'Overprotective did not warn earlier', 'guide_complete')) {
    Test-Requirement ($g003bDemo -match [regex]::Escape($demoMarker)) "G-003B public-input demo driver is missing: $demoMarker"
  }
  Test-Requirement ($godotHelper -match "G003BDemo.*--headless.*--rendering-method.*gl_compatibility.*run_g003b_demo_driver") 'G-003B demo driver must remain headless and force Compatibility.'

  $submissionCopy = Get-RepositoryText 'docs/DEVPOST_SUBMISSION.md'
  foreach ($submissionPhrase in @('Education', 'Codex', 'GPT-5.6', 'What it does', 'How it was built', 'Testing instructions')) {
    Test-Requirement ($submissionCopy -match [regex]::Escape($submissionPhrase)) "Devpost package is missing: $submissionPhrase"
  }
  $videoScript = Get-RepositoryText 'docs/VIDEO_SCRIPT.md'
  foreach ($videoPhrase in @('2:55', 'voiceover', 'Codex', 'GPT-5.6', 'YouTube', 'public')) {
    Test-Requirement ($videoScript -match [regex]::Escape($videoPhrase)) "Video script is missing: $videoPhrase"
  }
  $handoff = Get-RepositoryText 'docs/SUBMISSION_HANDOFF.md'
  foreach ($externalAction in @('/feedback', 'YouTube', 'repository', 'Devpost')) {
    Test-Requirement ($handoff -match [regex]::Escape($externalAction)) "Submission handoff is missing external action: $externalAction"
  }

  $visiblePresentationCopy = $entryScript + $demoUX
  foreach ($prohibitedPhrase in @('guardian thinks', 'guardian feels', 'became suspicious', 'decided you were dangerous')) {
    Test-Requirement ($visiblePresentationCopy -notmatch [regex]::Escape($prohibitedPhrase)) "Visible G-003A copy contains misleading anthropomorphism: $prohibitedPhrase"
  }

  $readme = Get-RepositoryText 'README.md'
  Test-Requirement ($readme -match 'WASD') 'README must document player movement controls.'
  Test-Requirement ($readme -match 'RESET') 'README must document the reset control.'

  $forbiddenSecretFiles = @(Get-ChildItem -LiteralPath $RepositoryRoot -Recurse -File -Force | Where-Object {
    $_.FullName -notmatch '[\\/]\.git[\\/]' -and
    ($_.Name -match '^\.env($|\.)' -or $_.Extension -in @('.key', '.pem', '.p12', '.pfx')) -and
    $_.Name -ne '.env.example'
  })
  Test-Requirement ($forbiddenSecretFiles.Count -eq 0) 'Forbidden secret-like file detected.'

  $textFiles = @(Get-ChildItem -LiteralPath $RepositoryRoot -Recurse -File | Where-Object {
    $_.FullName -notmatch '[\\/]\.git[\\/]' -and
    $_.Extension -in @('.md', '.gd', '.tscn', '.godot', '.ps1', '.json', '.yml', '.yaml', '.txt')
  })
  $secretPattern = '(?im)(api[_-]?key|password|client[_-]?secret|access[_-]?token)\s*[:=]\s*["''][^"'']{8,}["'']'
  $suspectedSecrets = @($textFiles | Select-String -Pattern $secretPattern)
  Test-Requirement ($suspectedSecrets.Count -eq 0) 'Likely hard-coded secret assignment detected.'

  $registeredMedia = @(
    'game\assets\brain-icon.svg',
    'docs\media\01-playable-environment.png',
    'docs\media\02-decision-inspector.png',
    'docs\media\03-knowledge-graph.png'
  )
  $externalMedia = @(Get-ChildItem -LiteralPath $RepositoryRoot -Recurse -File | Where-Object {
    $_.FullName -notmatch '[\\/]\.git[\\/]' -and
    $_.FullName -notmatch '[\\/]\.godot[\\/]' -and
    $_.FullName -notmatch '[\\/]builds[\\/]' -and
    $_.Extension.ToLowerInvariant() -in @('.png', '.jpg', '.jpeg', '.webp', '.svg', '.wav', '.ogg', '.mp3', '.glb', '.gltf', '.ttf', '.otf')
  })
  $unregisteredMedia = @($externalMedia | Where-Object {
    $relativeMediaPath = $_.FullName.Substring($RepositoryRoot.Length).TrimStart('\', '/').Replace('/', '\')
    $relativeMediaPath -notin $registeredMedia
  })
  Test-Requirement ($unregisteredMedia.Count -eq 0) 'Unregistered product media/font content exists.'
  $assetRegister = Get-RepositoryText 'docs/ASSET_REGISTER.md'
  Test-Requirement ($assetRegister -match 'AST-001.*game/assets/brain-icon\.svg.*Approved original asset') 'Original application icon must be registered completely.'

  $networkCode = @($textFiles | Where-Object { $_.Extension -eq '.gd' } | Select-String -CaseSensitive -Pattern '\b(HTTPRequest|HTTPClient|WebSocket|ENet)\b|api\.openai\.com')
  Test-Requirement ($networkCode.Count -eq 0) 'G-002 schema/mock implementation must not contain network or external API transport.'

  $g002Goal = Get-RepositoryText 'docs/GOALS/G-002-brain-builder-learning-inspector.md'
  Test-Requirement (([regex]::Matches($g002Goal, '(?im)^\d+\. \[(?: |yes|no)\]')).Count -eq 20) 'G-002 goal must contain the exact 20-step manual checklist with pending/yes/no evidence states.'
  foreach ($requiredDocPhrase in @('Student', 'Teacher', 'Professional', 'privacy', 'cost', 'schema and mock only')) {
    $allG002Docs = (Get-RepositoryText 'README.md') + (Get-RepositoryText 'docs/LEARNING_FRAMEWORK.md') + (Get-RepositoryText 'docs/SAFETY_MODEL.md') + (Get-RepositoryText 'game/adapters/README.md')
    Test-Requirement ($allG002Docs -match [regex]::Escape($requiredDocPhrase)) "G-002 documentation is missing required topic: $requiredDocPhrase"
  }
}

if ($script:Failures.Count -gt 0) {
  Write-Host "`nRepository validation failed: $($script:Failures.Count) of $($script:Checks) checks failed." -ForegroundColor Red
  exit 1
}

Write-Host "Repository validation passed: $($script:Checks) checks." -ForegroundColor Green
exit 0
