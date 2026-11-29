// Rules of screen 3.1 that the web app checks early (spec 9.3, 8.1.3, 8.1.4). The procedures of
// section 2.1 stay the place that decides; these values only warn before a request is sent.

export const LEVELS = ['Beginner', 'Intermediate', 'Expert', 'All Levels'];

// Language is free text of at most 40 characters in the database; the picker offers common ones.
export const LANGUAGES = ['English', 'Vietnamese', 'Chinese', 'French', 'German', 'Japanese', 'Korean', 'Spanish'];

export const TITLE_MIN = 5;
export const TITLE_MAX = 120;
export const SUBTITLE_MAX = 160;

// Spec 8.1.3: the statuses usp_Course_Update accepts from each status. A course In Review cannot
// be edited at all (error 51021), and moving to Live from Draft or Needs Fixes is an administrator's
// decision outside the application.
const STATUS_MOVES = {
  Draft: ['Draft', 'In Review'],
  'Needs Fixes': ['Needs Fixes', 'In Review'],
  'In Review': [],
  Live: ['Live', 'Unpublished'],
  Unpublished: ['Unpublished', 'Live'],
};

export function allowedStatuses(current) {
  return STATUS_MOVES[current] ?? [];
}

// Same measure as the procedure: the title after trimming spaces (spec 8.1.2, errors 51001, 51002).
export function titleProblem(value) {
  const length = (value ?? '').trim().length;
  if (length === 0) return 'Course title is required.';
  if (length < TITLE_MIN || length > TITLE_MAX) {
    return `Course title must be ${TITLE_MIN} to ${TITLE_MAX} characters (now ${length}).`;
  }
  return null;
}

// Spec 8.1.4, said in one breath for the confirm box of the Delete button.
export const DELETE_RULE =
  'Only the owner can delete a course, and only while it is a Draft with no enrollment and no '
  + 'publication review. Its modules, lessons and quizzes go with it. A course that has learners or '
  + 'has been sent for review is kept; unpublish a Live course instead.';
