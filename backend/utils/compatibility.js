const normalize = (value) => String(value || '').trim().toLowerCase();

const sameValue = (first, second) => {
  const normalizedFirst = normalize(first);
  return normalizedFirst.length > 0 && normalizedFirst === normalize(second);
};

const isAny = (value) => ['any', 'any country', 'any religion', 'any education'].includes(normalize(value));

const getAge = (dateOfBirth) => {
  if (!dateOfBirth) return null;

  let date;
  const parts = String(dateOfBirth).split('/');
  if (parts.length === 3) {
    date = new Date(Number(parts[2]), Number(parts[1]) - 1, Number(parts[0]));
  } else {
    date = new Date(dateOfBirth);
  }

  if (Number.isNaN(date.getTime())) return null;

  const today = new Date();
  let age = today.getFullYear() - date.getFullYear();
  const hasNotHadBirthday =
    today.getMonth() < date.getMonth() ||
    (today.getMonth() === date.getMonth() && today.getDate() < date.getDate());
  if (hasNotHadBirthday) age -= 1;
  return age;
};

const splitValues = (value) =>
  String(value || '')
    .split(',')
    .map(normalize)
    .filter(Boolean);

const overlapRatio = (expected, actual) => {
  if (!expected.length || !actual.length) return null;
  const actualValues = new Set(actual);
  return expected.filter((value) => actualValues.has(value)).length / expected.length;
};

const educationMatches = (preference, education) => {
  const normalizedEducation = normalize(education);
  switch (normalize(preference)) {
    case 'graduate or above':
      return /graduate|postgraduate|master|phd|doctorate/.test(normalizedEducation);
    case 'postgraduate':
      return /postgraduate|master|phd|doctorate/.test(normalizedEducation);
    case 'high school':
      return /high school|secondary/.test(normalizedEducation);
    default:
      return sameValue(preference, education);
  }
};

const addCriterion = (criteria, label, maxScore, matchRatio, applicable = true) => {
  if (!applicable || matchRatio === null) return;
  const score = maxScore * Math.max(0, Math.min(1, matchRatio));
  criteria.push({
    label,
    matched: score === maxScore,
    score,
    maxScore,
  });
};

/**
 * Scores the information a member has shared against their stated partner
 * preferences. The result is normalized against only criteria with enough
 * data to evaluate, so a complete match always reaches 100%.
 */
const calculateCompatibility = ({
  currentProfile,
  currentDisability,
  preferences,
  candidateProfile,
  candidateDisability,
}) => {
  const criteria = [];
  const preferredAgeRange = preferences?.preferredAgeRange;
  const candidateAge = getAge(candidateProfile?.dateOfBirth);

  if (preferredAgeRange && candidateAge !== null) {
    const minimumAge = Number(preferredAgeRange.min);
    const maximumAge = Number(preferredAgeRange.max);
    if (Number.isFinite(minimumAge) && Number.isFinite(maximumAge)) {
      addCriterion(criteria, 'Age preference', 18, candidateAge >= minimumAge && candidateAge <= maximumAge ? 1 : 0);
    }
  }

  const countryPreference = preferences?.preferredCountry;
  const cityPreference = preferences?.preferredCity;
  if (countryPreference) {
    let locationMatch = null;
    if (isAny(countryPreference)) {
      locationMatch = 1;
    } else if (normalize(countryPreference) === 'same city') {
      locationMatch = sameValue(currentProfile?.city, candidateProfile?.city) ? 1 : 0;
    } else if (normalize(countryPreference) === 'same country') {
      locationMatch = sameValue(currentProfile?.country, candidateProfile?.country) ? 1 : 0;
    } else if (cityPreference && !isAny(cityPreference)) {
      locationMatch = sameValue(cityPreference, candidateProfile?.city) ? 1 : 0;
    } else {
      locationMatch = sameValue(countryPreference, candidateProfile?.country) ? 1 : 0;
    }
    addCriterion(criteria, 'Location preference', 12, locationMatch);
  }

  const religionPreference = preferences?.religionPreference;
  if (religionPreference) {
    let religionMatch = null;
    if (isAny(religionPreference)) {
      religionMatch = 1;
    } else if (normalize(religionPreference) === 'same religion') {
      religionMatch = sameValue(currentProfile?.religion, candidateProfile?.religion) ? 1 : 0;
    } else if (normalize(religionPreference) === 'same sect') {
      religionMatch = sameValue(currentProfile?.sect, candidateProfile?.sect) ? 1 : 0;
    } else {
      religionMatch = sameValue(religionPreference, candidateProfile?.religion) ? 1 : 0;
    }
    addCriterion(criteria, 'Religion preference', 12, religionMatch);
  }

  const maritalStatusPreference = preferences?.maritalStatusPreference;
  if (maritalStatusPreference) {
    addCriterion(
      criteria,
      'Marital-status preference',
      8,
      isAny(maritalStatusPreference) || sameValue(maritalStatusPreference, candidateProfile?.maritalStatus) ? 1 : 0,
    );
  }

  const disabilityPreferences = (preferences?.disabilityPreference || []).map(normalize);
  if (disabilityPreferences.length) {
    let disabilityMatch = null;
    if (
      disabilityPreferences.includes('accept all') ||
      disabilityPreferences.includes('any disability')
    ) {
      disabilityMatch = 1;
    } else if (disabilityPreferences.includes('matches my ability type')) {
      disabilityMatch = overlapRatio(
        (currentDisability?.disabilityCategory || []).map(normalize),
        (candidateDisability?.disabilityCategory || []).map(normalize),
      );
    } else {
      const selectedCategories = disabilityPreferences.filter(
        (value) => !['specific disabilities only'].includes(value),
      );
      disabilityMatch = overlapRatio(
        selectedCategories,
        (candidateDisability?.disabilityCategory || []).map(normalize),
      );
    }
    addCriterion(criteria, 'Ability acceptance', 15, disabilityMatch);
  }

  const educationPreference = preferences?.educationPreference;
  if (educationPreference) {
    addCriterion(
      criteria,
      'Education preference',
      10,
      isAny(educationPreference) || educationMatches(educationPreference, candidateProfile?.education) ? 1 : 0,
    );
  }

  const sharedProfileValues = [
    ['Food preference', 'foodPreference', 4],
    ['Smoking preference', 'smoking', 4],
    ['Family values', 'familyValues', 4],
    ['Religious practice', 'religiousPreference', 4],
  ];
  for (const [label, field, maxScore] of sharedProfileValues) {
    const currentValue = currentProfile?.[field];
    const candidateValue = candidateProfile?.[field];
    if (currentValue && candidateValue) {
      addCriterion(criteria, label, maxScore, isAny(currentValue) || isAny(candidateValue) || sameValue(currentValue, candidateValue) ? 1 : 0);
    }
  }

  addCriterion(
    criteria,
    'Personality',
    6,
    overlapRatio(
      (currentProfile?.personalityTags || []).map(normalize),
      (candidateProfile?.personalityTags || []).map(normalize),
    ),
  );
  addCriterion(
    criteria,
    'Languages',
    3,
    overlapRatio(
      (currentProfile?.languagesSpoken || []).map(normalize),
      (candidateProfile?.languagesSpoken || []).map(normalize),
    ),
  );
  addCriterion(
    criteria,
    'Shared interests',
    3,
    overlapRatio(splitValues(currentProfile?.interests), splitValues(candidateProfile?.interests)),
  );

  const totalScore = criteria.reduce((sum, criterion) => sum + criterion.score, 0);
  const maximumScore = criteria.reduce((sum, criterion) => sum + criterion.maxScore, 0);
  const percentage = maximumScore ? Math.round((totalScore / maximumScore) * 100) : 0;

  return {
    percentage,
    criteria: criteria.map(({ score, maxScore, ...criterion }) => ({
      ...criterion,
      score: Number(score.toFixed(2)),
      maxScore,
    })),
  };
};

module.exports = { calculateCompatibility };
