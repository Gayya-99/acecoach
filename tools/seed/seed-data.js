// Learning content uploaded to Firestore by seed.js.
// Drills: 5 skills x 3 levels. Quiz: rules + technique questions.

const drills = [
  // ---------------- SERVE ----------------
  {
    title: 'Toss Consistency Drill', skill: 'serve', level: 'beginner', duration_mins: 15,
    description: 'Builds a repeatable ball toss, the base of every good serve.',
    steps: [
      'Stand in your serving stance behind the baseline.',
      'Place your racket on the ground just in front of your front foot, slightly to your hitting side.',
      'Toss the ball with a straight arm and let it drop without hitting it.',
      'Aim for the ball to land on the racket strings.',
      'Do 3 sets of 10 tosses and count how many land on the racket.',
    ],
    tips: ['Release the ball at about head height.', 'Keep the tossing arm straight and lift from the shoulder.'],
    equipment: 'Racket, balls',
  },
  {
    title: 'Service Box Targets', skill: 'serve', level: 'beginner', duration_mins: 20,
    description: 'Improves accuracy by serving at targets in the service box.',
    steps: [
      'Place a cone or empty ball can in each corner of the deuce service box.',
      'Serve 10 balls aiming at the wide target.',
      'Serve 10 balls aiming at the T (centre) target.',
      'Repeat from the advantage side.',
      'Record how many serves landed in and how many hit near the target.',
    ],
    tips: ['Choose your target before you toss.', 'Accuracy first, power later.'],
    equipment: 'Racket, balls, 4 cones',
  },
  {
    title: 'Second Serve Spin Builder', skill: 'serve', level: 'intermediate', duration_mins: 20,
    description: 'Develops a reliable spin second serve with good net clearance.',
    steps: [
      'Use a continental grip and toss slightly above your head.',
      'Brush up the back of the ball from low to high.',
      'Aim at least one metre over the net and let the spin bring the ball down.',
      'Hit 3 sets of 10 second serves, alternating deuce and advantage sides.',
    ],
    tips: ['Swing fast, but brush up rather than through.', 'A high, safe margin over the net reduces double faults.'],
    equipment: 'Racket, balls',
  },
  {
    title: 'Serve + First Ball', skill: 'serve', level: 'advanced', duration_mins: 30,
    description: 'Links the serve to the next shot so the server takes control of the point.',
    steps: [
      'Serve to a chosen target.',
      'A partner or coach returns the ball to the middle of the court.',
      'Attack the return with a forehand to the open court.',
      'Play the point out and count points won within the first 3 shots.',
      'Play 3 sets of 10 points.',
    ],
    tips: ['Recover quickly after landing from the serve.', 'Plan your serve and first ball together.'],
    equipment: 'Racket, balls, partner',
  },

  // ---------------- FOREHAND ----------------
  {
    title: 'Shadow Swing Forehand', skill: 'forehand', level: 'beginner', duration_mins: 10,
    description: 'Learns the forehand movement without a ball so the technique becomes natural.',
    steps: [
      'Stand side-on with a semi-western or eastern grip.',
      'Turn the shoulders and hips together (unit turn).',
      'Drop the racket below the height of an imaginary ball.',
      'Swing forward and up, with the contact point in front of the body.',
      'Finish with the racket over the opposite shoulder. Repeat 3 sets of 15.',
    ],
    tips: ['Use a mirror or record a video to check your shape.', 'Keep your head still at the contact point.'],
    equipment: 'Racket',
  },
  {
    title: 'Drop-Feed Forehands', skill: 'forehand', level: 'beginner', duration_mins: 15,
    description: 'Practises clean contact by hitting balls you drop yourself.',
    steps: [
      'Stand side-on near the service line.',
      'Drop a ball in front of you on your forehand side.',
      'Let it bounce once and hit it cross-court over the net.',
      'Hit 4 sets of 10 balls, then move back to the baseline.',
    ],
    tips: ['Watch the ball onto the strings.', 'Finish your swing every time.'],
    equipment: 'Racket, balls',
  },
  {
    title: 'Cross-Court Forehand Rally', skill: 'forehand', level: 'intermediate', duration_mins: 20,
    description: 'Builds consistency and depth with cross-court forehands.',
    steps: [
      'Rally forehand to forehand cross-court with a partner.',
      'Aim past the service line to keep the ball deep.',
      'Count the longest rally without a mistake.',
      'Try to beat your record in each of 3 rounds.',
    ],
    tips: ['Cross-court is the safest pattern: the net is lowest in the middle.', 'Use topspin for margin.'],
    equipment: 'Racket, balls, partner',
  },
  {
    title: 'Inside-Out Forehand Attack', skill: 'forehand', level: 'advanced', duration_mins: 25,
    description: 'Teaches running around the backhand to attack with the forehand.',
    steps: [
      'A partner feeds a ball to your backhand side.',
      'Move around the ball with small steps.',
      'Hit an inside-out forehand to the opponent\'s backhand corner.',
      'Recover to the middle after each shot. Hit 3 sets of 10.',
    ],
    tips: ['Move early so the ball stays in front of you.', 'Only run around when you can recover in time.'],
    equipment: 'Racket, balls, partner',
  },

  // ---------------- BACKHAND ----------------
  {
    title: 'Two-Handed Backhand Basics', skill: 'backhand', level: 'beginner', duration_mins: 15,
    description: 'Introduces the two-handed backhand with drop feeds.',
    steps: [
      'Hold the racket with the bottom hand in a continental grip and the top hand in an eastern forehand grip.',
      'Turn your shoulders so your back faces the net slightly.',
      'Drop a ball on your backhand side and swing low to high.',
      'Finish with both hands over the opposite shoulder. Hit 4 sets of 10.',
    ],
    tips: ['The top hand does most of the work, like a forehand.', 'Keep both hands on until after the finish.'],
    equipment: 'Racket, balls',
  },
  {
    title: 'Slice Backhand Control', skill: 'backhand', level: 'intermediate', duration_mins: 20,
    description: 'Develops a low, skidding slice for defence and change of pace.',
    steps: [
      'Use a continental grip and keep the racket face slightly open.',
      'Start the swing high and move high to low through the ball.',
      'Keep the ball low over the net and aim deep.',
      'Rally slice to slice with a partner for 3 rounds of 3 minutes.',
    ],
    tips: ['Lead with the edge of the racket.', 'Stay side-on through the shot.'],
    equipment: 'Racket, balls, partner',
  },
  {
    title: 'Down-the-Line Backhand', skill: 'backhand', level: 'intermediate', duration_mins: 20,
    description: 'Practises changing direction with the backhand.',
    steps: [
      'Rally cross-court backhands with a partner.',
      'On every third ball, hit down the line.',
      'The partner chases and plays the point out.',
      'Play 3 rounds of 8 points.',
    ],
    tips: ['Change direction only on a comfortable ball.', 'Hit slightly later for the line, with good balance.'],
    equipment: 'Racket, balls, partner',
  },
  {
    title: 'Backhand Defence to Offence', skill: 'backhand', level: 'advanced', duration_mins: 25,
    description: 'Learns to turn a defensive backhand into an attacking position.',
    steps: [
      'A partner feeds wide balls to your backhand.',
      'Play a deep defensive slice or high topspin ball.',
      'Recover to the centre and attack the next short ball.',
      'Play 3 sets of 8 balls.',
    ],
    tips: ['Buy time with height when stretched.', 'Read the short ball early.'],
    equipment: 'Racket, balls, partner',
  },

  // ---------------- VOLLEY ----------------
  {
    title: 'Catch-and-Block Volleys', skill: 'volley', level: 'beginner', duration_mins: 15,
    description: 'Teaches a short, firm volley instead of a big swing.',
    steps: [
      'Stand about two metres from the net.',
      'First catch the fed ball with your non-racket hand in front of your body.',
      'Then use a continental grip and block the ball over the net with a short punch.',
      'Do 3 sets of 10 forehand and 10 backhand volleys.',
    ],
    tips: ['No big backswing: the racket stays in front of you.', 'Step forward with the opposite foot.'],
    equipment: 'Racket, balls, partner',
  },
  {
    title: 'Volley-to-Volley Reflexes', skill: 'volley', level: 'intermediate', duration_mins: 15,
    description: 'Improves hand speed and control at the net.',
    steps: [
      'Both players stand at the service line.',
      'Volley the ball back and forth without letting it bounce.',
      'Start slowly, then increase the speed.',
      'Count your longest rally over 3 rounds.',
    ],
    tips: ['Keep the racket head up.', 'Short movements, soft hands.'],
    equipment: 'Racket, balls, partner',
  },
  {
    title: 'Approach and Volley', skill: 'volley', level: 'intermediate', duration_mins: 25,
    description: 'Practises moving forward from a short ball to finish at the net.',
    steps: [
      'A partner feeds a short ball.',
      'Hit an approach shot down the line and move forward.',
      'Split step as the partner hits the passing shot.',
      'Finish the point with a volley. Play 3 sets of 8 points.',
    ],
    tips: ['Follow the direction of your approach shot.', 'Split step before every volley.'],
    equipment: 'Racket, balls, partner',
  },
  {
    title: 'Overhead Smash Series', skill: 'volley', level: 'advanced', duration_mins: 20,
    description: 'Builds a confident overhead to finish high balls.',
    steps: [
      'A partner hits lobs from the baseline.',
      'Turn sideways and point at the ball with the non-racket hand.',
      'Move back with side steps and hit the smash into the open court.',
      'Hit 3 sets of 8 smashes.',
    ],
    tips: ['Turn sideways early.', 'Keep pointing at the ball until you hit it.'],
    equipment: 'Racket, balls, partner',
  },

  // ---------------- FOOTWORK ----------------
  {
    title: 'Split Step Timing', skill: 'footwork', level: 'beginner', duration_mins: 10,
    description: 'Learns to be ready for the next ball with a well-timed split step.',
    steps: [
      'Stand at the baseline in a ready position.',
      'A partner hits balls from the other side.',
      'Do a small hop (split step) just as the partner hits the ball.',
      'Land on the balls of your feet and move to the ball. Repeat 20 times.',
    ],
    tips: ['Time the hop with the opponent\'s contact.', 'Land with your feet shoulder-width apart.'],
    equipment: 'Racket, balls, partner',
  },
  {
    title: 'Spider Run', skill: 'footwork', level: 'beginner', duration_mins: 10,
    description: 'A classic movement drill for speed and changes of direction.',
    steps: [
      'Place five balls on the lines around one half of the court.',
      'Start at the centre mark of the baseline.',
      'Run to each ball, bring it back to the centre one at a time.',
      'Time yourself and repeat 3 times with a rest between runs.',
    ],
    tips: ['Stay low when changing direction.', 'Use small steps when you get close to the ball.'],
    equipment: '5 balls, stopwatch',
  },
  {
    title: 'Side Shuffle and Recover', skill: 'footwork', level: 'intermediate', duration_mins: 15,
    description: 'Practises moving wide and recovering to the middle of the baseline.',
    steps: [
      'Start in the middle of the baseline.',
      'A partner feeds alternately to the forehand and backhand sides.',
      'Shuffle sideways, hit, then shuffle back to the middle.',
      'Do 3 sets of 12 balls.',
    ],
    tips: ['Do not cross your feet when recovering short distances.', 'Recover before the partner hits again.'],
    equipment: 'Racket, balls, partner',
  },
  {
    title: 'Figure-8 Movement Rally', skill: 'footwork', level: 'advanced', duration_mins: 20,
    description: 'Builds endurance and movement with a demanding rally pattern.',
    steps: [
      'Player A hits every ball cross-court.',
      'Player B hits every ball down the line.',
      'Both players move from side to side, creating a figure-8 pattern.',
      'Play 3 rounds of 3 minutes, then swap roles.',
    ],
    tips: ['Keep a steady pace rather than hitting hard.', 'Breathe out as you hit.'],
    equipment: 'Racket, balls, partner',
  },
];

const quizQuestions = [
  // ---------------- RULES ----------------
  { skill: 'rules', question: 'The server wins the first point of a game. What is the score?',
    options: ['15–love', '1–0', '10–0', 'love–15'], correct_index: 0,
    explanation: 'Points are counted love (0), 15, 30, 40, and the server\'s score is called first.' },
  { skill: 'rules', question: 'What is the score called when both players reach 40?',
    options: ['Advantage', 'Deuce', 'Love-all', 'Match point'], correct_index: 1,
    explanation: 'At 40–40 the score is deuce. A player must then win two points in a row to win the game.' },
  { skill: 'rules', question: 'A serve touches the net and then lands in the correct service box. What happens?',
    options: ['It is a fault', 'The receiver wins the point', 'It is a let and that serve is replayed', 'The server wins the point'], correct_index: 2,
    explanation: 'A serve that touches the net and lands in the correct box is a let, and the server replays that serve.' },
  { skill: 'rules', question: 'A ball lands touching the line. Is it in or out?',
    options: ['Out', 'In', 'The point is replayed', 'It depends on the umpire'], correct_index: 1,
    explanation: 'The lines are part of the court, so a ball touching any part of the line is in.' },
  { skill: 'rules', question: 'How many serves does a player get for each point?',
    options: ['One', 'Two', 'Three', 'As many as needed'], correct_index: 1,
    explanation: 'The server has two attempts. Missing both is a double fault and the receiver wins the point.' },
  { skill: 'rules', question: 'In a standard tiebreak, how does a player win?',
    options: ['First to 7 points, winning by 2', 'First to 10 points', 'First to 6 points', 'First to 5 points, winning by 2'], correct_index: 0,
    explanation: 'A standard tiebreak is won by the first player to reach 7 points with a lead of at least 2.' },
  { skill: 'rules', question: 'How high is the net at the centre?',
    options: ['0.914 m (3 ft)', '1.07 m (3.5 ft)', '1.20 m (4 ft)', '0.80 m (2.6 ft)'], correct_index: 0,
    explanation: 'The net is 0.914 m (3 ft) high at the centre and 1.07 m (3.5 ft) at the posts.' },
  { skill: 'rules', question: 'When do players change ends during a set?',
    options: ['After every game', 'After every odd-numbered game', 'Only after each set', 'Every four games'], correct_index: 1,
    explanation: 'Players change ends after the first, third and every following odd game of each set.' },
  { skill: 'rules', question: 'What is a foot fault?',
    options: ['Hitting the ball with your foot', 'Touching the baseline or the court with a foot while serving, before hitting the ball', 'Stepping into the service box when receiving', 'Moving before the opponent serves'], correct_index: 1,
    explanation: 'During the serve, the server must not touch the baseline or the court inside it with either foot before hitting the ball.' },
  { skill: 'rules', question: 'How many games does a player normally need to win a set?',
    options: ['5 games', '6 games with a 2-game lead (or a tiebreak at 6–6)', '7 games always', '10 games'], correct_index: 1,
    explanation: 'A set is won by the first player to win 6 games with a 2-game lead. At 6–6 a tiebreak is usually played.' },

  // ---------------- SERVE ----------------
  { skill: 'serve', question: 'Which grip is recommended for the serve?',
    options: ['Western', 'Semi-western', 'Continental', 'Two-handed'], correct_index: 2,
    explanation: 'The continental grip lets the wrist move freely and allows flat, slice and kick serves.' },
  { skill: 'serve', question: 'Where should the ball toss go for a flat first serve?',
    options: ['Behind your head', 'Slightly in front of you, on your hitting side', 'Far to your non-hitting side', 'Directly above your back foot'], correct_index: 1,
    explanation: 'A toss slightly in front and to the hitting side lets you hit up and forward into the court.' },
  { skill: 'serve', question: 'Why do players use spin on the second serve?',
    options: ['To hit harder', 'Spin brings the ball down into the box, giving a safer margin over the net', 'It is required by the rules', 'To make the ball bounce lower'], correct_index: 1,
    explanation: 'Topspin and slice make the ball dip, so it can clear the net high and still land in.' },

  // ---------------- FOREHAND ----------------
  { skill: 'forehand', question: 'Which grip is common for a modern topspin forehand?',
    options: ['Semi-western', 'Continental', 'Eastern backhand', 'Two-handed backhand grip'], correct_index: 0,
    explanation: 'The semi-western grip makes it easier to brush up the back of the ball for topspin.' },
  { skill: 'forehand', question: 'Where should you make contact on a forehand?',
    options: ['Behind your body', 'Next to your back foot', 'In front of your body', 'Above your head'], correct_index: 2,
    explanation: 'Contact in front of the body gives control and lets your body weight move into the shot.' },
  { skill: 'forehand', question: 'What is the "unit turn"?',
    options: ['Turning the shoulders and hips together early', 'Spinning around after the shot', 'Turning only the wrist', 'Changing grip between shots'], correct_index: 0,
    explanation: 'Turning the upper body as one unit early prepares the racket and stores energy for the swing.' },

  // ---------------- BACKHAND ----------------
  { skill: 'backhand', question: 'What spin does a slice backhand put on the ball?',
    options: ['Topspin', 'Backspin', 'No spin', 'Sidespin only'], correct_index: 1,
    explanation: 'The high-to-low swing of the slice creates backspin, so the ball stays low after the bounce.' },
  { skill: 'backhand', question: 'Why do many beginners learn a two-handed backhand?',
    options: ['It is the only legal backhand', 'The second hand adds stability and control, especially on high balls', 'It needs no footwork', 'It always hits harder'], correct_index: 1,
    explanation: 'Two hands on the racket give extra support, which helps players control the shot, especially on high balls.' },

  // ---------------- VOLLEY ----------------
  { skill: 'volley', question: 'Which grip lets you hit forehand and backhand volleys without changing grip?',
    options: ['Western', 'Continental', 'Semi-western', 'Eastern forehand'], correct_index: 1,
    explanation: 'At the net there is no time to change grip; the continental grip works on both sides.' },
  { skill: 'volley', question: 'What kind of swing should a volley have?',
    options: ['A big, full swing', 'A short punch or block with little backswing', 'A swing from low to high like a forehand', 'No contact, just let the ball hit the racket'], correct_index: 1,
    explanation: 'The ball arrives quickly at the net, so a short, firm punch gives better control than a long swing.' },

  // ---------------- FOOTWORK ----------------
  { skill: 'footwork', question: 'When should you do a split step?',
    options: ['After you hit the ball', 'Just as your opponent hits the ball', 'Only when serving', 'When the ball bounces on your side'], correct_index: 1,
    explanation: 'Timing the hop with the opponent\'s contact lets you push off quickly in any direction.' },
  { skill: 'footwork', question: 'After hitting a shot from the baseline, what should you usually do?',
    options: ['Stay where you hit the ball', 'Recover towards the middle of the baseline', 'Run to the net every time', 'Walk to the side fence'], correct_index: 1,
    explanation: 'Recovering to a central position leaves you best placed to reach the next shot.' },
];

module.exports = { drills, quizQuestions };
