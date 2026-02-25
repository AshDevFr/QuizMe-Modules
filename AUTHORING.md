# Module Authoring Guide

A QuizMe module is a directory containing exactly three JSON files:

```
My-Module/
  module.json       # metadata, categories, exam presets, config
  questions.json    # structured Q&A with accepted answers
  knowledge.json    # study material organized into sections and chunks
```

## Bundle Schema

### module.json

```json
{
  "id": "animal-facts-v1",
  "title": "Animal Fun Facts",
  "description": "Test your knowledge of the animal kingdom.",
  "version": "1.0.0",
  "icon": "pawprint.fill",
  "author": "QuizMe Team",
  "categories": [
    { "id": "mammals", "title": "Mammals", "parent": null },
    { "id": "birds", "title": "Birds", "parent": null },
    { "id": "ocean", "title": "Ocean Life", "parent": null }
  ],
  "examPresets": [
    {
      "id": "quick-5",
      "title": "Quick 5",
      "description": "Five random questions.",
      "questionCount": 5,
      "passingScore": null,
      "failScore": null,
      "stopOnPass": false,
      "stopOnFail": false,
      "timeLimit": null,
      "allowRepeat": true,
      "maxRepeats": null,
      "allowSkip": true,
      "allowHint": true,
      "questionFilter": null,
      "shuffleQuestions": true
    },
    {
      "id": "mammals-only",
      "title": "Mammals Only",
      "description": "Questions about mammals.",
      "questionCount": 8,
      "passingScore": null,
      "failScore": null,
      "stopOnPass": false,
      "stopOnFail": false,
      "timeLimit": null,
      "allowRepeat": true,
      "maxRepeats": 2,
      "allowSkip": false,
      "allowHint": true,
      "questionFilter": { "tags": null, "categoryIds": ["mammals"] },
      "shuffleQuestions": true
    }
  ],
  "config": {
    "defaultMatchMode": "keyword",
    "supportedModes": ["quiz", "study"],
    "evaluationMode": "local",
    "dynamicFields": null
  }
}
```

### questions.json

A JSON array of question objects:

```json
[
  {
    "id": "q1",
    "categoryId": "mammals",
    "text": "What is the largest land animal?",
    "answers": [
      {
        "canonical": "African elephant",
        "alternates": ["the African elephant", "elephant", "the elephant"],
        "keywords": ["elephant"],
        "matchMode": "keyword",
        "explanation": null
      }
    ],
    "requiredCount": 1,
    "hint": "It lives in Africa and has a trunk.",
    "explanation": "African elephants are the largest land animals on Earth.",
    "contextRefs": ["ks-mammals-elephants"],
    "tags": [],
    "meta": {}
  },
  {
    "id": "q7",
    "categoryId": "ocean",
    "text": "What is the largest animal ever known to have lived on Earth?",
    "answers": [
      {
        "canonical": "Blue whale",
        "alternates": ["the blue whale", "a blue whale"],
        "keywords": ["blue", "whale"],
        "matchMode": "keyword",
        "explanation": null
      }
    ],
    "requiredCount": 1,
    "hint": "It lives in the ocean and can grow up to 30 meters long.",
    "explanation": "Blue whales are the largest animals ever known to have lived on Earth.",
    "contextRefs": ["ks-ocean-whales"],
    "tags": [],
    "meta": {}
  }
]
```

### knowledge.json

```json
{
  "sections": [
    {
      "id": "ks-mammals-elephants",
      "title": "Elephants",
      "content": "**African elephants** are the largest living land animals on Earth. Adult males can weigh up to 6,000 kilograms and stand over 3 meters tall at the shoulder.\n\nElephants are highly social animals that live in family groups led by a matriarch. They are known for their remarkable memory, intelligence, and complex emotional behavior.",
      "categoryId": "mammals",
      "chunks": [
        {
          "id": "ks-mammals-elephants-chunk-1",
          "text": "African elephants are the largest living land animals on Earth. Adult males can weigh up to 6,000 kilograms and stand over 3 meters tall at the shoulder. They are found across sub-Saharan Africa in habitats ranging from dense forests to open savannas.",
          "sectionId": "ks-mammals-elephants"
        },
        {
          "id": "ks-mammals-elephants-chunk-2",
          "text": "Elephants are highly social animals that live in family groups led by a matriarch. They are known for their remarkable memory, intelligence, and complex emotional behavior. Elephants mourn their dead, use tools, and can recognize themselves in mirrors.",
          "sectionId": "ks-mammals-elephants"
        }
      ],
      "relatedQuestionIds": ["q1"]
    }
  ]
}
```

## Keyword Rules

Keywords use **AND logic**: every keyword must appear in the spoken transcript for a match.

**Do:**
- Use word forms for numbers: `["twenty-seven"]` (the app normalizes digits to words)
- Split compound names: `["blue", "whale"]` matches "the blue whale"
- Use short stems: `["hibern"]` matches "hibernate", "hibernation", "hibernating"

**Don't put OR-alternatives in keywords** (they will never match):
- `["15", "fifteen"]` -- user says one or the other, never both
- `["chimp", "chimpanzee"]` -- short/long forms belong in separate answer entries

For synonyms or alternative names, create separate `answers` entries.

## Cross-References

Questions and knowledge sections link bidirectionally:
- `Question.contextRefs` lists knowledge section IDs (shown as "Learn more" after wrong answers)
- `KnowledgeSection.relatedQuestionIds` lists question IDs (shown as "Practice these" in Study Mode)

Keep these consistent: if question Q references section S, then section S should list Q.

## Match Modes

| Mode | Use when |
|------|----------|
| `keyword` | Specific names, terms, facts (default for most questions) |
| `semantic` | Concepts that can be paraphrased many ways with no common keywords |
| `any` | Keyword OR semantic, broadest acceptance (use sparingly) |
