// Uploads the drill library and quiz questions to Firestore.
//
// Usage (once, from this folder):
//   1. Firebase console > Project settings > Service accounts >
//      Generate new private key. Save the file here as serviceAccountKey.json
//      (it is in .gitignore: never commit it).
//   2. npm install
//   3. npm run seed
//
// Safe to run again: each document has a fixed id, so running twice
// updates the same documents instead of creating copies.
const admin = require('firebase-admin');
const path = require('path');
const fs = require('fs');
const { drills, quizQuestions } = require('./seed-data');

const keyPath = path.join(__dirname, 'serviceAccountKey.json');
if (!fs.existsSync(keyPath)) {
  console.error('serviceAccountKey.json not found in tools/seed. See the steps at the top of seed.js.');
  process.exit(1);
}

admin.initializeApp({ credential: admin.credential.cert(require(keyPath)) });
const db = admin.firestore();

/** "Toss Consistency Drill" -> "toss-consistency-drill" */
const slug = (text) => text.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/(^-|-$)/g, '');

async function main() {
  const batch = db.batch();

  for (const d of drills) {
    batch.set(db.collection('drills').doc(slug(d.title)), {
      title: d.title,
      skill: d.skill,
      level: d.level,
      durationMins: d.duration_mins,
      description: d.description,
      steps: d.steps,
      tips: d.tips,
      equipment: d.equipment,
    });
  }

  quizQuestions.forEach((q, i) => {
    batch.set(db.collection('quizQuestions').doc(`q${String(i + 1).padStart(2, '0')}`), {
      topic: q.skill,
      question: q.question,
      options: q.options,
      correctIndex: q.correct_index,
      explanation: q.explanation,
    });
  });

  await batch.commit();
  console.log(`Uploaded ${drills.length} drills and ${quizQuestions.length} quiz questions.`);
}

main().catch((err) => {
  console.error('Upload failed:', err.message);
  process.exit(1);
});
