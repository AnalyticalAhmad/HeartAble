const assert = require('node:assert/strict');
const { calculateCompatibility } = require('./utils/compatibility');

const currentProfile = {
  dateOfBirth: '01/01/1995', city: 'Lahore', country: 'Pakistan', religion: 'Islam', sect: 'Sunni',
  maritalStatus: 'Single', education: 'Graduate', foodPreference: 'Halal', smoking: 'Non-smoker',
  familyValues: 'Moderate', religiousPreference: 'Moderately religious', personalityTags: ['Empathic', 'Creative'],
  interests: 'poetry, baking',
};
const candidateProfile = { ...currentProfile, dateOfBirth: '01/01/1998' };
const preferences = {
  preferredAgeRange: { min: 26, max: 34 }, preferredCountry: 'Same country', preferredCity: 'Any',
  religionPreference: 'Same religion', maritalStatusPreference: 'Single', disabilityPreference: ['Matches my ability type'],
  educationPreference: 'Graduate or above',
};
const disability = { disabilityCategory: ['Mobility'] };

const fullMatch = calculateCompatibility({ currentProfile, currentDisability: disability, preferences, candidateProfile, candidateDisability: disability });
assert.equal(fullMatch.percentage, 100);

const mismatch = calculateCompatibility({
  currentProfile,
  currentDisability: disability,
  preferences,
  candidateProfile: { ...candidateProfile, country: 'Canada', smoking: 'Smoker' },
  candidateDisability: { disabilityCategory: ['Vision'] },
});
assert.ok(mismatch.percentage < 100);

const anyDisabilityMatch = calculateCompatibility({
  currentProfile,
  currentDisability: disability,
  preferences: { ...preferences, disabilityPreference: ['Any disability'] },
  candidateProfile,
  candidateDisability: { disabilityCategory: ['Vision'] },
});
const abilityAcceptance = anyDisabilityMatch.criteria.find(
  (criterion) => criterion.label === 'Ability acceptance',
);
assert.equal(abilityAcceptance.score, abilityAcceptance.maxScore);

console.log('Compatibility scoring tests passed');
