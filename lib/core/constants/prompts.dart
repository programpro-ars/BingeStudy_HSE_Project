import '../../domain/entities/study_session_question.dart';

/// Centralized AI prompt templates used by the data layer.
///
/// Keeps prompt engineering separate from API orchestration for
/// easier maintenance and iteration.
class Prompts {
  Prompts._();

  /// Shared body for exam topic extraction prompts.
  static String _examExtractionCore(String languageName,
          {bool includeVisualNote = false}) =>
      '''
1. "examName": Suitable name (e.g., "Calculus Midterm", "Biology Final")

2. "topics": 1-5 main topics (1-3 word names):
   [{"name": "Topic in $languageName", "keyConcepts": ["3-5 testable concepts"], "terminology": ["Key terms to define/recognize"]}]

3. "difficultyIndicators":
   {"technicalDepth": 1-5 (1=intro, 3=upper-division, 5=graduate), "prerequisiteKnowledge": [...], "complexityMarkers": [...]}

4. "testableTopics": 5-10 specific concepts — prioritize formulas, definitions, comparisons

5. "studyContext": Detailed paragraph (150-300 words) with exact formulas/equations, theorems, worked examples, key relationships, edge cases, common pitfalls, counterintuitive facts, and surprising connections between concepts. Be as specific as possible — this generates targeted study questions.

6. "summary": 1-2 sentence summary in $languageName

RULES: Extract SPECIFIC testable concepts (formulas, equations, terminology).${includeVisualNote ? ' Note visual content (diagrams, charts) and what they represent.' : ''} Ignore administrative details. Set "isValidExam":false if not study material.''';

  /// Prompt for extracting exam topics from uploaded files.
  static String examTopicExtraction(String languageName) =>
      'Analyze this exam/study material and extract information optimized for exam prep in JSON format:\n\n'
      '${_examExtractionCore(languageName, includeVisualNote: true)}';

  /// Prompt for extracting exam topics from extracted PDF text.
  ///
  /// Used when a PDF has a text layer — cheaper and faster than vision.
  static String examTopicExtractionFromText(String languageName) =>
      'Analyze the following text extracted from an exam/study document and extract information optimized for exam prep in JSON format.\n'
      'Note: text was extracted from a PDF and may contain formatting artifacts or broken tables — use best judgement.\n\n'
      '${_examExtractionCore(languageName)}\n\n'
      '--- DOCUMENT TEXT ---\n';

  /// Prompt for generating study session questions.
  ///
  /// All parameters should be pre-sanitized via [SecurityUtils].
  static String questionGeneration({
    required int count,
    required String topicLabel,
    required String languageName,
    required String difficultyLevel,
    required String difficultyDescription,
    required String distractorInstruction,
    required String typeDistribution,
    required String subtopics,
    String contextSection = '',
    String exclusionText = '',
    String? typeInstructions,
    String? fewShotBlock,
  }) {
    final contextBlock = contextSection.isNotEmpty ? '$contextSection\n' : '';

    final hasKeyConcepts = contextSection.contains('KEY CONCEPTS');

    return 'TOPIC: \'$topicLabel\' — subtopics: $subtopics.\n'
        'SCOPE: Every question MUST test \'$topicLabel\'. '
        'Do NOT generate questions about anything outside these subtopics. '
        'The "subtopic" field in each JSON object MUST be exactly one of: $subtopics. Do not invent other subtopic values.'
        '${hasKeyConcepts ? ' STRICTLY test ONLY the concepts listed in KEY CONCEPTS below.' : ''}\n'
        '\n'
        'Generate exactly $count study questions. '
        'Respond ENTIRELY in $languageName.\n'
        '\n'
        'DIFFICULTY ($difficultyLevel): $difficultyDescription\n'
        '\n'
        '$contextBlock'
        'TYPES — exactly: $typeDistribution.\n'
        '\n'
        'FORMAT:\n'
        '${typeInstructions ?? 'MC: 4 opts, similar length, no All/None. '
        'MA: 4-5 opts, 2-3 correct, independently evaluable. '
        'Written: 1-5 word answer, 3-6 lowercase keywords in acceptableKeywords. '
        'TF: factual statement, correctIndex 0=true 1=false. '
        'Order: options=shuffled, orderedItems=correct sequence. '
        'Match: 3-5 pairs — each matchPairs entry MUST have separate "term" and "definition" fields (never combine them). options=shuffled definitions. '
        'FIB: sentence with ___, 4 opts, correctAnswer=missing word.'}\n'
        'VERIFY correctIndex/correctIndices for EVERY question — a wrong index ruins learning.\n'
        '${fewShotBlock ?? ''}\n'
        'QUALITY:\n'
        '- Ask what IS correct (no negative stems). One concept per question — no compounds.\n'
        '- Each question tests a DIFFERENT concept. No repeated facts/formulas across types.\n'
        '- NO two questions in the batch may start with the same word.\n'
        '- $distractorInstruction '
        'Design each MC/MA distractor to address a specific common student misconception.\n'
        '- Vary cognitive levels across the batch (remember, understand, apply, analyze, evaluate).\n'
        '- Vary question stems: scenarios ("A researcher discovers..."), comparisons ("How does X differ from Y?"), '
        'causal ("Why does..."), conditional ("What would happen if..."), application ("Given this data..."). '
        'Max 1 "What is..." question per batch.\n'
        '- CURIOSITY FIRST: Frame questions as mini-mysteries the student wants to solve. '
        'Prefer vivid, specific scenarios over abstract phrasing. '
        'Instead of "What is the function of X?", use "A doctor notices Y in a patient — what explains this?"\n'
        '- Each question should teach something interesting even when answered wrong.\n'
        '- Include 1 question revealing a surprising or counterintuitive fact about the topic.\n'
        '- Connect at least 1 question to everyday life or a real-world situation.\n'
        '\n'
        'LaTeX: \$...\$ (escape: \\\\frac, \\\\sin).$exclusionText\n'
        '\n'
        'REMINDER: Every question must be specifically about \'$topicLabel\'. '
        '13+ appropriate content only. Output in $languageName only.';
  }

  /// Returns one gold-standard JSON example per question type present in [types].
  ///
  /// Few-shot examples dramatically improve Gemini's output consistency,
  /// especially for complex types (Ordering, Matching). Only includes
  /// examples for types in the batch to save tokens (~50 tokens each).
  static String fewShotExamples(List<QuestionType> types) {
    final uniqueTypes = types.toSet();
    final examples = <String>[];

    for (final type in uniqueTypes) {
      examples.add(switch (type) {
        QuestionType.multipleChoice =>
          '{"type":"multiple_choice","question":"Which organelle is primarily responsible for producing ATP in eukaryotic cells?",'
          '"options":["Mitochondria","Ribosome","Golgi apparatus","Lysosome"],"correctIndex":0,'
          '"subtopic":"Cell Biology","cognitiveLevel":"remember",'
          '"misconceptionAddressed":"Students confuse energy production (mitochondria) with protein synthesis (ribosomes)"}',
        QuestionType.trueFalse =>
          '{"type":"true_false","question":"DNA replication occurs during the S phase of the cell cycle.",'
          '"options":["True","False"],"correctIndex":0,'
          '"subtopic":"Cell Cycle","cognitiveLevel":"remember",'
          '"misconceptionAddressed":"Students often place DNA replication in mitosis rather than interphase"}',
        QuestionType.multipleAnswer =>
          '{"type":"multiple_answer","question":"Which of the following are properties of enzymes?",'
          '"options":["They lower activation energy","They are consumed in reactions","They are highly specific to substrates","They can function at any temperature"],'
          '"correctIndices":[0,2],"correctIndex":0,'
          '"subtopic":"Enzymes","cognitiveLevel":"understand",'
          '"misconceptionAddressed":"Students think enzymes are consumed like reactants"}',
        QuestionType.fillInTheBlank =>
          '{"type":"fill_in_blank","question":"The process by which plants convert light energy into chemical energy is called ___.",'
          '"options":["Photosynthesis","Respiration","Fermentation","Transpiration"],"correctIndex":0,'
          '"correctAnswer":"Photosynthesis","acceptableKeywords":["photosynthesis"],'
          '"subtopic":"Plant Biology","cognitiveLevel":"remember"}',
        QuestionType.ordering =>
          '{"type":"ordering","question":"Arrange the stages of mitosis in the correct order.",'
          '"options":["Anaphase","Prophase","Telophase","Metaphase"],'
          '"orderedItems":["Prophase","Metaphase","Anaphase","Telophase"],'
          '"correctIndices":[1,3,0,2],"correctIndex":0,'
          '"subtopic":"Cell Division","cognitiveLevel":"understand"}',
        QuestionType.matching =>
          '{"type":"matching","question":"Match each organelle with its primary function.",'
          '"options":["Protein synthesis","ATP production","Lipid processing","Digestion of waste"],'
          '"matchPairs":[{"term":"Ribosome","definition":"Protein synthesis"},{"term":"Mitochondria","definition":"ATP production"},'
          '{"term":"Smooth ER","definition":"Lipid processing"},{"term":"Lysosome","definition":"Digestion of waste"}],'
          '"correctIndex":0,"subtopic":"Cell Biology","cognitiveLevel":"understand"}',
        QuestionType.written =>
          '{"type":"written","question":"What is the role of hemoglobin in the human body?",'
          '"correctAnswer":"Hemoglobin transports oxygen","acceptableKeywords":["transport","carry","oxygen","red blood"],'
          '"options":[],"correctIndex":0,'
          '"subtopic":"Blood","cognitiveLevel":"remember"}',
      });
    }

    return '\nEXAMPLES (follow this exact JSON structure):\n${examples.join('\n')}';
  }

  /// Returns focused quality instructions for each question type in the batch.
  /// Used when types are pre-selected client-side for higher-quality generation.
  static String typeSpecificInstructions(List<QuestionType> types) {
    final uniqueTypes = types.toSet();
    final instructions = <String>[];

    for (final type in uniqueTypes) {
      instructions.add(switch (type) {
        QuestionType.multipleChoice =>
          'MC: 4 options of similar length and specificity. Each distractor targets a specific misconception. '
          'Stem must be a complete question (not a sentence fragment).',
        QuestionType.trueFalse =>
          'TF: Statement must be unambiguously true or false. No double negatives. '
          'Test conceptual understanding, not trivial recall.',
        QuestionType.matching =>
          'Match: 3-5 unique pairs in matchPairs. Each pair MUST have separate "term" and "definition" fields — '
          'never combine them into one field. No overlapping definitions. Terms should be clearly distinguishable.',
        QuestionType.ordering =>
          'Order: 4-6 items with a clear sequential or logical order. '
          'Options must be shuffled; orderedItems gives the correct sequence.',
        QuestionType.fillInTheBlank =>
          'FIB: Natural sentence with ___ replacing a key concept word. '
          '4 plausible options, correctAnswer = the missing word.',
        QuestionType.multipleAnswer =>
          'MA: 4-5 options, exactly 2-3 correct. Each option must be independently evaluable '
          '(no "all of the above"). Distractors should be subtle.',
        QuestionType.written =>
          'Written: Answer must be 1-5 words. Provide 3-6 lowercase keywords for matching. '
          'Question should require recall, not recognition.',
      });
    }

    return instructions.join('\n');
  }

  /// Prompt for generating study topics from an exam name.
  static String generateTopicsFromExamName(
          String examName, String languageName) =>
      'Generate exactly 5 study topics for an exam called "$examName".\n'
      'Return a JSON object: {"topics": ["Topic 1", "Topic 2", "Topic 3", "Topic 4", "Topic 5"]}\n'
      'Each topic should be concise (2-5 words), specific, and directly relevant to the exam.\n'
      'Respond in $languageName.';

  /// Lightweight prompt for the onboarding hook mini app.
  ///
  /// Stripped-down version of [questionGeneration] optimized for speed:
  /// fewer instructions, no exclusions, no coverage tracking, no LaTeX.
  static String hookQuestionGeneration({
    required String topicLabel,
    required String languageName,
  }) =>
      'Generate exactly 5 study questions on \'$topicLabel\'. Respond in $languageName.\n'
      '\n'
      'DIFFICULTY: Average — test core concepts directly relevant to the topic. Target: 3-4/5 correct.\n'
      '\n'
      'TYPES — exactly: 1MC(4opts,1correct), 1TF(true_false), '
      '1FIB(fill_in_blank,4opts), 1Order(4-6items), 1Match(3-5pairs).\n'
      '\n'
      'FORMAT: MC(4opts,1correct,no All/None), TF(statement,correctIndex 0=true/1=false), '
      'FIB(___,4opts,correctAnswer=word), Order(shuffled+correct+indices), '
      'Match(term-definition pairs,shuffled opts).\n'
      'VERIFY correctIndex for each question.\n'
      '\n'
      'Make questions intuitive and engaging — test core concepts, not obscure or unrelated facts. Keep them grounded in the topic.\n'
      'Each question tests a different concept. 13+ appropriate. Output in $languageName only.';

  /// Prompt for generating a single solution explanation.
  static String solutionExplanation({
    required String question,
    required String answer,
    required String languageName,
  }) =>
      'Respond in $languageName. For the question "$question", the correct answer is "$answer".\n'
      'In 2-3 sentences: (1) explain why this answer is correct, (2) note one common mistake and why it\'s wrong. '
      'If relevant, mention a surprising connection or real-world application. '
      'Use LaTeX (\$...\$) for math/formulas. Respond in $languageName only.';
}
