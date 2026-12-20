
import os
import json

from dotenv import load_dotenv
from google import genai

load_dotenv()

api_key = os.getenv("GEMINI_API_KEY")

if not api_key:
    raise ValueError("GEMINI_API_KEY is missing from the .env file")

client = genai.Client(api_key=api_key)


def analyze_resume(resume_text, job_description):
    prompt = f"""
You are an expert resume evaluator.

Analyze the following resume against the job description.

RESUME:
{resume_text}

JOB DESCRIPTION:
{job_description}

Return:
1. ATS compatibility score out of 100.
2. Resume strengths.
3. Missing skills.
4. Improvement suggestions.
5. Job description match percentage.

Be accurate and do not invent qualifications.
"""

    response = client.models.generate_content(
        model="gemini-2.5-flash",
        contents=prompt
    )

    return response.text


def generate_interview_questions(role, experience, interview_type):
    prompt = f"""
You are an expert technical and HR interviewer.

Generate exactly 5 realistic interview questions for:
Job Role: {role}
Experience Level: {experience}
Interview Type: {interview_type}

Rules:
- For Technical interviews, focus on role-related technical concepts.
- For HR interviews, focus on behavioral and personality questions.
- For Mixed interviews, include both technical and HR questions.
- Match the difficulty to the experience level.
- Questions must be clear and non-repetitive.

Return ONLY valid JSON in this exact format:
{{
  "questions": [
    {{
      "question": "Question text",
      "category": "Technical or HR"
    }}
  ]
}}
"""

    response = client.models.generate_content(
        model="gemini-2.5-flash",
        contents=prompt
    )

    response_text = response.text.strip()
    response_text = response_text.replace("```json", "").replace("```", "").strip()

    try:
        data = json.loads(response_text)
        questions = data.get("questions", [])

        if not questions:
            raise ValueError("Gemini returned no questions.")

        return questions[:5]

    except (json.JSONDecodeError, AttributeError):
        raise ValueError("Unable to generate valid interview questions.")


def evaluate_interview_answers(role, experience, interview_type, answers):
    prompt = f"""
You are an expert technical and HR interview evaluator.

Evaluate the candidate's interview answers fairly and constructively.

Job Role: {role}
Experience Level: {experience}
Interview Type: {interview_type}

Candidate's Questions and Answers:
{json.dumps(answers, ensure_ascii=False)}

Evaluation rules:
- Evaluate each answer for relevance, correctness, clarity and completeness.
- Give each answer a score out of 100.
- Do not reward incorrect or irrelevant information.
- Do not invent facts about the candidate.
- Give specific and constructive feedback.
- Provide strengths and improvements for each answer.
- Provide a better sample answer for each question.
- Calculate overall_score as the average of individual answer scores.
- Keep feedback appropriate for the candidate's experience level.

Return ONLY valid JSON in this exact structure:
{{
  "overall_score": 75,
  "summary": "Overall interview performance summary",
  "results": [
    {{
      "question": "Original question",
      "category": "Technical or HR",
      "answer": "Candidate's answer",
      "score": 75,
      "feedback": "Detailed feedback",
      "strengths": ["Strength 1", "Strength 2"],
      "improvements": ["Improvement 1", "Improvement 2"],
      "sample_answer": "An improved sample answer"
    }}
  ],
  "overall_strengths": ["Strength 1", "Strength 2"],
  "areas_to_improve": ["Area 1", "Area 2"]
}}
"""

    response = client.models.generate_content(
        model="gemini-2.5-flash",
        contents=prompt
    )

    response_text = response.text.strip()
    response_text = response_text.replace("```json", "").replace("```", "").strip()

    try:
        data = json.loads(response_text)

        if not isinstance(data, dict) or not data.get("results"):
            raise ValueError("Gemini returned an invalid evaluation.")

        return data

    except (json.JSONDecodeError, AttributeError):
        raise ValueError("Unable to generate a valid interview evaluation.")
