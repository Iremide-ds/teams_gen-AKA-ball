import 'package:ball/src/shared/models/player_mentality.dart';

const mentalities = [
  PlayerMentality(
    id: PlayerMentalityId.winner,
    name: 'The Winner',
    description: 'Hates losing, even in friendly matches. Gives maximum effort and takes responsibility when the team is struggling.',
    behaviours: [
      'Gives maximum effort throughout the game',
      'Pushes teammates to maintain intensity',
      'Takes responsibility during difficult moments',
      'Gets frustrated when teammates lack commitment',
    ],
    strengths: [
      'Drives the team competitive spirit',
      'Motivates teammates',
      'Maintains high intensity',
    ],
    weaknesses: [
      'Can become too emotional',
      'May put excessive pressure on teammates',
      'Can struggle to accept defeat',
    ],
  ),
  PlayerMentality(
    id: PlayerMentalityId.showman,
    name: 'The Showman',
    description: 'Loves dribbling, skills, nutmegs and impressive goals. Enjoys entertaining others through individual creativity.',
    behaviours: [
      'Attempts dribbles and skill moves',
      'Looks for opportunities to impress',
      'Attempts difficult passes',
      'Sometimes prioritises style over efficiency',
    ],
    strengths: [
      'Unlocks tight defences',
      'Creates unexpected attacking opportunities',
      'Brings creativity to the team',
    ],
    weaknesses: [
      'Can lose possession unnecessarily',
      'May overcomplicate simple situations',
      'Can prioritise personal glory over teamwork',
    ],
  ),
  PlayerMentality(
    id: PlayerMentalityId.tacticalThinker,
    name: 'The Tactical Thinker',
    description: 'Understands positioning, movement, decision-making and the importance of maintaining team structure.',
    behaviours: [
      'Anticipates situations before receiving the ball',
      'Knows when to press or retreat',
      'Creates passing angles',
      'Maintains positional discipline',
    ],
    strengths: [
      'Improves team organisation',
      'Makes intelligent decisions',
      'Maintains possession',
      'Understands defensive responsibilities',
    ],
    weaknesses: [
      'Can become frustrated with disorganised teammates',
      'May overthink situations',
      'Can be overly cautious',
    ],
  ),
  PlayerMentality(
    id: PlayerMentalityId.ballHog,
    name: 'The Ball Hog',
    description: 'Wants the ball at every opportunity and believes individual ability can solve almost every situation.',
    behaviours: [
      'Frequently demands possession',
      'Holds the ball for too long',
      'Attempts to beat multiple defenders',
      'Ignores teammates in better positions',
    ],
    strengths: [
      'Can create opportunities through individual ability',
      'Takes initiative in attacking situations',
      'Can be difficult to defend against',
    ],
    weaknesses: [
      'Slows down attacking play',
      'Creates unnecessary turnovers',
      'Reduces team involvement',
      'Can frustrate teammates',
    ],
  ),
  PlayerMentality(
    id: PlayerMentalityId.silentAssassin,
    name: 'The Silent Assassin',
    description: 'Quiet, composed and efficient. Makes simple decisions and delivers important contributions without seeking attention.',
    behaviours: [
      'Avoids unnecessary showmanship',
      'Makes simple and intelligent decisions',
      'Remains calm under pressure',
      'Scores important goals',
      'Makes crucial interceptions',
    ],
    strengths: [
      'Consistent performance',
      'Efficient decision-making',
      'Composure under pressure',
      'Dependability',
    ],
    weaknesses: [
      'May communicate too little',
      'Can be overlooked by teammates',
      'May not provide enough vocal leadership',
    ],
  ),
  PlayerMentality(
    id: PlayerMentalityId.workhorse,
    name: 'The Workhorse',
    description: 'Provides constant energy, defensive support and attacking assistance throughout the match.',
    behaviours: [
      'Constantly tracks back',
      'Presses opponents aggressively',
      'Supports attacking movements',
      'Covers for teammates',
      'Maintains a high work rate',
    ],
    strengths: [
      'Provides defensive security',
      'Improves team intensity',
      'Supports transitions',
      'Creates opportunities through pressing',
    ],
    weaknesses: [
      'Can waste energy through uncoordinated pressing',
      'May neglect positional discipline',
      'Can become physically exhausted',
    ],
  ),
  PlayerMentality(
    id: PlayerMentalityId.blamer,
    name: 'The Blamer',
    description: 'Frequently attributes mistakes and poor results to teammates instead of accepting personal responsibility.',
    behaviours: [
      'Blames teammates after conceding goals',
      'Complains about missed passes',
      'Frequently criticises mistakes',
      'Rarely accepts personal responsibility',
    ],
    strengths: [
      'May identify tactical problems',
      'Can notice recurring team mistakes',
    ],
    weaknesses: [
      'Damages team confidence',
      'Creates unnecessary conflict',
      'Reduces team morale',
      'Discourages teammates from taking risks',
    ],
  ),
  PlayerMentality(
    id: PlayerMentalityId.opportunist,
    name: 'The Opportunist',
    description: 'Constantly searches for scoring opportunities by anticipating rebounds, defensive mistakes and spaces near the opposition goal.',
    behaviours: [
      'Makes intelligent attacking runs',
      'Anticipates rebounds',
      'Exploits defensive mistakes',
      'Looks for spaces near the goal',
      'Takes shots whenever opportunities arise',
    ],
    strengths: [
      'Converts small opportunities into goals',
      'Excellent attacking awareness',
      'Good positional instincts',
      'Can score with very few touches',
    ],
    weaknesses: [
      'May neglect defensive responsibilities',
      'Can become isolated',
      'May depend too heavily on teammates creating chances',
    ],
  ),
  PlayerMentality(
    id: PlayerMentalityId.fearfulPlayer,
    name: 'The Fearful Player',
    description: 'Lacks confidence under pressure and often avoids situations that require risk-taking or personal responsibility.',
    behaviours: [
      'Avoids receiving the ball under pressure',
      'Frequently passes backwards or sideways',
      'Hesitates when presented with shooting opportunities',
      'Avoids taking responsibility after mistakes',
    ],
    strengths: [
      'Usually avoids unnecessary risks',
      'Can maintain simple possession',
      'May prioritise defensive safety',
    ],
    weaknesses: [
      'Limits attacking opportunities',
      'Can become predictable',
      'May lose confidence after mistakes',
      'Can make teammates reluctant to pass to them',
    ],
  ),
  PlayerMentality(
    id: PlayerMentalityId.leader,
    name: 'The Leader',
    description: 'Organises, motivates and guides teammates through communication, responsibility and positive influence.',
    behaviours: [
      'Communicates constantly',
      'Encourages teammates after mistakes',
      'Organises defensive positioning',
      'Takes responsibility during difficult moments',
      'Leads by example',
    ],
    strengths: [
      'Improves team cohesion',
      'Maintains team confidence',
      'Encourages accountability',
      'Improves communication',
      'Helps organise the team',
    ],
    weaknesses: [
      'Can become overly controlling',
      'May struggle to trust teammates',
      'Can take on too much responsibility',
    ],
  ),
  PlayerMentality(
    id: PlayerMentalityId.neutral,
    name: 'The Neutral',
    description: 'Does not clearly fit any other mentality. Plays a balanced, adaptable game without a dominant personality trait.',
    behaviours: [
      'Adapts to whatever the team needs',
      'Rarely stands out for flair or intensity',
      'Follows the team structure',
    ],
    strengths: [
      'Fits into any team without friction',
      'Predictable and reliable',
      'Rarely causes conflict',
    ],
    weaknesses: [
      'Seldom changes the game on their own',
      'May lack a distinctive influence on teammates',
    ],
  ),
];

PlayerMentality mentalityById(PlayerMentalityId id) =>
    mentalities.firstWhere((mentality) => mentality.id == id);
