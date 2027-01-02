import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/theme/home_look.dart';
import '../../data/challenge_repository.dart';
import 'challenge_card.dart' show challengeName;

/// What stands under the name of a collection: a line from one of its films,
/// with the film's name. What its maker wrote, for one that people made.
class CollectionLine extends StatelessWidget {
  const CollectionLine(
    this.challenge, {
    super.key,
    required this.size,
    this.centered = false,
  });

  final WatchChallenge challenge;

  /// Of the line's letters; the film's name is a little smaller.
  final double size;
  final bool centered;

  /// Whether there is anything to say: nothing for a collection whose maker
  /// wrote nothing.
  static bool has(WatchChallenge challenge) =>
      challenge.description.isNotEmpty ||
      (challenge.owner == null && challenge.group.isNotEmpty);

  /// Lines and film names keep their own direction in a page that runs from
  /// right to left.
  static String _apart(String text) => '\u2066$text\u2069';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final align = centered ? TextAlign.center : TextAlign.start;
    final plain = HomeLook.text(size, color: HomeLook.body, height: 1.45);
    if (challenge.description.isNotEmpty || challenge.owner != null) {
      return Text(challenge.description, textAlign: align, style: plain);
    }
    final quote = collectionQuotes[challenge.key];
    if (quote == null) {
      return Text(l10n.collectionWatchAll, textAlign: align, style: plain);
    }
    final (filmId, line) = quote;
    final film = challenge.films
        .where((film) => film.filmId == filmId)
        .map((film) => film.title)
        // Its name is right over it already.
        .where((title) => title != challengeName(l10n, challenge))
        .firstOrNull;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: _apart('“$line”'),
            locale: const Locale('en'),
            style: plain.copyWith(
                fontWeight: FontWeight.w500, color: HomeLook.ink),
          ),
          if (film != null)
            TextSpan(
              text: '\u2002 ${_apart(film)}',
              style: HomeLook.text(size - 2,
                  // On wide pages it lies on the colours of a poster.
                  color: HomeLook.body,
                  height: 1.45),
            ),
        ],
      ),
      key: const ValueKey('collection-quote'),
      textAlign: align,
    );
  }
}

/// A line for each of the app's own collections: from the saga, or from a film
/// by or with whoever it is about, with that film's id. Short, and only where
/// the words are certain; the others say "Watch them all."
///
/// They are in the language they are known in, so not in the ARB files.
const collectionQuotes = <String, (String filmId, String line)>{
  // Batman, 1989
  'batman': ('tt0096895', 'I’m Batman.'),
  // Iron Man, 2008
  'marvel': ('tt0371746', 'I am Iron Man.'),
  // Spider-Man, 2002
  'spider_man': ('tt0145487', 'With great power comes great responsibility.'),
  // X-Men: First Class, 2011
  'x_men': ('tt1270798', 'Mutant and proud.'),
  // Superman, 1978
  'superman': ('tt0078346', 'You’ve got me? Who’s got you?'),
  // Suicide Squad, 2016
  'dc_universe': ('tt1386697', 'We’re bad guys. It’s what we do.'),
  // Venom, 2018
  'venom': ('tt1270797', 'We are Venom.'),
  // Harry Potter and the Philosopher's Stone, 2001
  'wizarding': ('tt0241527', 'You’re a wizard, Harry.'),
  // The Hunger Games, 2012
  'hunger_games': ('tt1392170', 'May the odds be ever in your favor.'),
  // Star Wars: Episode IV - A New Hope, 1977
  'star_wars': ('tt0076759', 'May the Force be with you.'),
  // The Lord of the Rings: The Fellowship of the Ring, 2001
  'middle_earth': ('tt0120737', 'You shall not pass!'),
  // Jurassic Park, 1993
  'jurassic': ('tt0107290', 'Life, uh, finds a way.'),
  // The Matrix, 1999
  'matrix': ('tt0133093', 'There is no spoon.'),
  // Back to the Future, 1985
  'back_to_the_future': (
    'tt0088763',
    'Where we’re going, we don’t need roads.'
  ),
  // Avatar, 2009
  'avatar': ('tt0499549', 'I see you.'),
  // Dune, 2021
  'dune': ('tt1160419', 'Fear is the mind-killer.'),
  // The Terminator, 1984
  'terminator': ('tt0088247', 'I’ll be back.'),
  // Aliens, 1986
  'alien': ('tt0090605', 'Game over, man! Game over!'),
  // Predator, 1987
  'predator': ('tt0093773', 'Get to the chopper!'),
  // Rise of the Planet of the Apes, 2011
  'planet_of_the_apes': ('tt1318514', 'Apes together strong.'),
  // Star Trek II: The Wrath of Khan, 1982
  'star_trek': ('tt0084726', 'Live long and prosper.'),
  // Transformers, 2007
  'transformers': ('tt0418279', 'Autobots, roll out!'),
  // Godzilla, 2014
  'monsterverse': ('tt0831387', 'Let them fight.'),
  // Men in Black, 1997
  'men_in_black': ('tt0119654', 'I make this look good.'),
  // Fantastic Beasts and Where to Find Them, 2016
  'fantastic_beasts': ('tt3183660', 'Worrying means you suffer twice.'),
  // Twilight, 2008
  'twilight': ('tt1099212', 'And so the lion fell in love with the lamb.'),
  // The Chronicles of Narnia: The Lion, the Witch and the Wardrobe, 2005
  'narnia': (
    'tt0363771',
    'Once a king or queen of Narnia, always a king or queen of Narnia.'
  ),
  // The Maze Runner, 2014
  'maze_runner': ('tt1790864', 'WCKD is good.'),
  // Divergent, 2014
  'divergent': ('tt1840309', 'Faction before blood.'),
  // RoboCop, 1987
  'robocop': ('tt0093870', 'Dead or alive, you’re coming with me.'),
  // Dr. No, 1962
  'james_bond': ('tt0055928', 'Bond. James Bond.'),
  // The Fast and the Furious, 2001
  'fast_and_furious': ('tt0232500', 'I live my life a quarter mile at a time.'),
  // Mission: Impossible, 1996
  'mission_impossible': (
    'tt0117060',
    'Your mission, should you choose to accept it…'
  ),
  // Pirates of the Caribbean: The Curse of the Black Pearl, 2003
  'pirates': ('tt0325980', 'But why is the rum gone?'),
  // Raiders of the Lost Ark, 1981
  'indiana_jones': ('tt0082971', 'Snakes. Why’d it have to be snakes?'),
  // John Wick, 2014
  'john_wick': ('tt2911666', 'Yeah, I’m thinking I’m back.'),
  // Rocky II, 1979
  'rocky': ('tt0079817', 'Yo, Adrian! I did it!'),
  // First Blood, 1982
  'rambo': ('tt0083944', 'They drew first blood, not me.'),
  // Die Hard, 1988
  'die_hard': ('tt0095016', 'Welcome to the party, pal!'),
  // Mad Max: Fury Road, 2015
  'mad_max': ('tt1392190', 'Oh, what a day! What a lovely day!'),
  // The Bourne Supremacy, 2004
  'bourne': ('tt0372183', 'Get some rest, Pam. You look tired.'),
  // Top Gun, 1986
  'top_gun': ('tt0092099', 'I feel the need… the need for speed!'),
  // Gladiator, 2000
  'gladiator': ('tt0172495', 'Are you not entertained?'),
  // The Mummy, 1999
  'the_mummy': ('tt0120616', 'Death is only the beginning.'),
  // Kingsman: The Secret Service, 2014
  'kingsman': ('tt2802144', 'Manners maketh man.'),
  // The Equalizer, 2014
  'equalizer': (
    'tt0455944',
    'When you pray for rain, you gotta deal with the mud too.'
  ),
  // Taken, 2008
  'taken': ('tt0936501', 'I will find you.'),
  // The Karate Kid, 1984
  'karate_kid': ('tt0087538', 'Wax on, wax off.'),
  // Sherlock Holmes, 2009
  'sherlock_holmes': (
    'tt0988045',
    'Should I answer chronologically or alphabetically?'
  ),
  // Jumanji, 1995
  'jumanji': (
    'tt0113497',
    'In the jungle you must wait until the dice read five or eight.'
  ),
  // Toy Story, 1995
  'toy_story': ('tt0114709', 'To infinity and beyond!'),
  // Shrek, 2001
  'shrek': ('tt0126029', 'Ogres are like onions.'),
  // Despicable Me, 2010
  'despicable_me': ('tt1323594', 'It’s so fluffy I’m gonna die!'),
  // Ice Age, 2002
  'ice_age': ('tt0268380', 'That’s what you do in a herd.'),
  // How to Train Your Dragon, 2010
  'how_to_train_your_dragon': ('tt0892769', 'We have dragons.'),
  // Kung Fu Panda, 2008
  'kung_fu_panda': ('tt0441773', 'There is no secret ingredient.'),
  // Madagascar, 2005
  'madagascar': ('tt0351283', 'Just smile and wave, boys. Smile and wave.'),
  // Cars, 2006
  'cars': ('tt0317219', 'I am speed.'),
  // The Incredibles, 2004
  'incredibles': ('tt0317705', 'No capes!'),
  // Finding Nemo, 2003
  'finding_nemo': ('tt0266543', 'Just keep swimming.'),
  // Monsters, Inc., 2001
  'monsters_inc': ('tt0198781', 'We scare because we care.'),
  // Inside Out, 2015
  'inside_out': ('tt2096673', 'Take her to the moon for me.'),
  // Frozen, 2013
  'frozen': ('tt2294629', 'Some people are worth melting for.'),
  // Moana, 2016
  'moana': ('tt3521164', 'I am Moana of Motunui.'),
  // Zootopia, 2016
  'zootopia': ('tt2948356', 'It’s called a hustle, sweetheart.'),
  // The Super Mario Bros. Movie, 2023
  'super_mario': ('tt6718170', 'Let’s-a go!'),
  // The Conjuring, 2013
  'conjuring': ('tt1457767', 'Wanna play hide and clap?'),
  // Scream, 1996
  'scream': ('tt0117571', 'What’s your favorite scary movie?'),
  // Saw, 2004
  'saw': ('tt0387564', 'I want to play a game.'),
  // Halloween, 1978
  'halloween': ('tt0077651', 'Everyone’s entitled to one good scare.'),
  // A Nightmare on Elm Street, 1984
  'elm_street': ('tt0087800', 'Whatever you do, don’t fall asleep.'),
  // Friday the 13th, 1980
  'friday_the_13th': ('tt0080761', 'You’re all doomed.'),
  // Final Destination, 2000
  'final_destination': ('tt0195714', 'In death there are no accidents.'),
  // Insidious, 2010
  'insidious': (
    'tt1591095',
    'It’s not the house that’s haunted. It’s your son.'
  ),
  // It, 2017
  'it': ('tt1396484', 'You’ll float too.'),
  // A Quiet Place, 2018
  'quiet_place': ('tt6644200', 'Who are we if we can’t protect them?'),
  // 28 Days Later, 2002
  'twenty_eight_days_later': (
    'tt0289043',
    'Staying alive’s as good as it gets.'
  ),
  // The Purge, 2013
  'the_purge': ('tt2184339', 'Blessed be America, a nation reborn.'),
  // Evil Dead II, 1987
  'evil_dead': ('tt0092991', 'Groovy.'),
  // Resident Evil, 2002
  'resident_evil': ('tt0120804', 'You’re all going to die down here.'),
  // The Silence of the Lambs, 1991
  'hannibal': ('tt0102926', 'I’m having an old friend for dinner.'),
  // Child's Play 2, 1990
  'childs_play': ('tt0099253', 'Hi, I’m Chucky. Wanna play?'),
  // Jaws, 1975
  'jaws': ('tt0073195', 'You’re gonna need a bigger boat.'),
  // Home Alone, 1990
  'home_alone': ('tt0099785', 'Keep the change, ya filthy animal.'),
  // The Hangover, 2009
  'hangover': (
    'tt1119646',
    'I tend to think of myself as a one-man wolf pack.'
  ),
  // Rush Hour, 1998
  'rush_hour': (
    'tt0120812',
    'Do you understand the words that are coming out of my mouth?'
  ),
  // Bad Boys II, 2003
  'bad_boys': (
    'tt0172156',
    'We ride together, we die together. Bad boys for life.'
  ),
  // Beverly Hills Cop, 1984
  'beverly_hills_cop': (
    'tt0086960',
    'Disturbing the peace? I got thrown out of a window!'
  ),
  // 22 Jump Street, 2014
  'jump_street': ('tt2294449', 'My name is Jeff.'),
  // Austin Powers: International Man of Mystery, 1997
  'austin_powers': ('tt0118655', 'Yeah, baby!'),
  // American Pie, 1999
  'american_pie': ('tt0163651', 'This one time, at band camp…'),
  // The Naked Gun: From the Files of Police Squad!, 1988
  'naked_gun': ('tt0095705', 'Nothing to see here! Please disperse!'),
  // Night at the Museum, 2006
  'night_at_the_museum': ('tt0477347', 'Hey, Dum-Dum! You give me gum-gum!'),
  // Sonic the Hedgehog, 2020
  'sonic': ('tt3794354', 'Gotta go fast.'),
  // Paddington 2, 2017
  'paddington': (
    'tt4468740',
    'If we’re kind and polite, the world will be right.'
  ),
  // Ghostbusters, 1984
  'ghostbusters': ('tt0087332', 'Don’t cross the streams.'),
  // The Godfather, 1972
  'godfather': ('tt0068646', 'I’m gonna make him an offer he can’t refuse.'),
  // Ocean's Eleven, 2001
  'oceans': ('tt0240772', 'You’re either in or you’re out. Right now.'),
  // Knives Out, 2019
  'knives_out': ('tt8946378', 'It makes no damn sense. Compels me, though.'),
  // The Good, the Bad and the Ugly, 1966
  'dollars_trilogy': ('tt0060196', 'There’s two kinds of people, my friend.'),
  // Before Sunset, 2004
  'before_trilogy': ('tt0381681', 'Baby, you are gonna miss that plane.'),
  // Kill Bill: Vol. 1, 2003
  'kill_bill': ('tt0266697', 'Wiggle your big toe.'),
  // Now You See Me, 2013
  'now_you_see_me': (
    'tt1670345',
    'The closer you think you are, the less you’ll actually see.'
  ),
  // Murder on the Orient Express, 2017
  'hercule_poirot': (
    'tt3402236',
    'There is right, there is wrong. There is nothing in between.'
  ),
  // The Da Vinci Code, 2006
  'da_vinci_code': ('tt0382625', 'So dark the con of man.'),
  // Oldboy, 2003
  'vengeance_trilogy': (
    'tt0364569',
    'Laugh, and the world laughs with you. Weep, and you weep alone.'
  ),
  // Infernal Affairs, 2002
  'infernal_affairs': ('tt0338564', 'Sorry, I’m a cop.'),
  // Pulp Fiction, 1994
  'tarantino': ('tt0110912', 'They call it a Royale with cheese.'),
  // The Prestige, 2006
  'nolan': ('tt0482571', 'Are you watching closely?'),
  // Goodfellas, 1990
  'scorsese': (
    'tt0099685',
    'As far back as I can remember, I always wanted to be a gangster.'
  ),
  // E.T. the Extra-Terrestrial, 1982
  'spielberg': ('tt0083866', 'E.T. phone home.'),
  // The Shining, 1980
  'kubrick': ('tt0081505', 'Here’s Johnny!'),
  // Psycho, 1960
  'hitchcock': ('tt0054215', 'We all go a little mad sometimes.'),
  // Fight Club, 1999
  'fincher': ('tt0137523', 'You do not talk about Fight Club.'),
  // Arrival, 2016
  'villeneuve': (
    'tt2543164',
    'Despite knowing the journey, and where it leads, I embrace it.'
  ),
  // The Grand Budapest Hotel, 2014
  'wes_anderson': ('tt2278388', 'Keep your hands off my lobby boy!'),
  // Spirited Away, 2001
  'miyazaki': (
    'tt0245429',
    'Once you’ve met someone, you never really forget them.'
  ),
  // Gladiator, 2000
  'ridley_scott': ('tt0172495', 'What we do in life echoes in eternity.'),
  // Apocalypse Now, 1979
  'coppola': ('tt0078788', 'I love the smell of napalm in the morning.'),
  // The Big Lebowski, 1998
  'coen_brothers': ('tt0118715', 'The Dude abides.'),
  // Beetlejuice, 1988
  'burton': ('tt0094721', 'It’s showtime!'),
  // There Will Be Blood, 2007
  'pt_anderson': ('tt0469494', 'I drink your milkshake!'),
  // Mulholland Drive, 2001
  'lynch': ('tt0166924', 'No hay banda! There is no band.'),
  // Parasite, 2019
  'bong': (
    'tt6751668',
    'You know what kind of plan never fails? No plan at all.'
  ),
  // The Terminator, 1984
  'cameron': ('tt0088247', 'Come with me if you want to live.'),
  // Ran, 1985
  'kurosawa': ('tt0089881', 'In a mad world, only the mad are sane.'),
  // Lost in Translation, 2003
  'sofia_coppola': (
    'tt0335266',
    'Let’s never come here again because it would never be as much fun.'
  ),
  // Lady Bird, 2017
  'gerwig': (
    'tt4925292',
    'Don’t you think maybe they are the same thing? Love, and attention?'
  ),
  // Chungking Express, 1994
  'wong_kar_wai': (
    'tt0109424',
    'If memories could be canned, would they also have expiry dates?'
  ),
  // Moonlight, 2016
  'a24': (
    'tt4975722',
    'At some point, you gotta decide for yourself who you gonna be.'
  ),
  // Up, 2009
  'pixar': ('tt1049413', 'Adventure is out there!'),
  // Howl's Moving Castle, 2004
  'ghibli': ('tt0347149', 'A heart’s a heavy burden.'),
  // The Lion King, 1994
  'disney': ('tt0110357', 'Remember who you are.'),
  // Shrek 2, 2004
  'dreamworks': ('tt0298148', 'Fear me, if you dare!'),
  // Kubo and the Two Strings, 2016
  'laika': ('tt4302938', 'If you must blink, do it now.'),
  // Whiplash, 2014
  'blumhouse': ('tt2582802', 'Not quite my tempo.'),
  // Perfect Days, 2023
  'neon': ('tt27503384', 'Next time is next time. Now is now.'),
  // Casablanca, 1942
  'warner': ('tt0034583', 'Here’s looking at you, kid.'),
  // Frankenstein, 1931
  'universal': ('tt0021884', 'It’s alive! It’s alive!'),
  // Sunset Blvd., 1950
  'paramount': ('tt0043014', 'I am big. It’s the pictures that got small.'),
  // All About Eve, 1950
  'twentieth_century': (
    'tt0042192',
    'Fasten your seat belts. It’s going to be a bumpy night.'
  ),
  // On the Waterfront, 1954
  'columbia': ('tt0047296', 'I coulda been a contender.'),
  // Good Will Hunting, 1997
  'miramax': ('tt0119217', 'How do you like them apples?'),
  // Little Miss Sunshine, 2006
  'searchlight': ('tt0449059', 'Everyone, just… pretend to be normal.'),
  // Titanic, 1997
  'dicaprio': ('tt0120338', 'I’m the king of the world!'),
  // Taxi Driver, 1976
  'de_niro': ('tt0075314', 'You talkin’ to me?'),
  // Scarface, 1983
  'pacino': ('tt0086250', 'Say hello to my little friend!'),
  // Forrest Gump, 1994
  'hanks': ('tt0109830', 'Life was like a box of chocolates.'),
  // Se7en, 1995
  'pitt': ('tt0114369', 'What’s in the box?'),
  // Training Day, 2001
  'denzel': ('tt0139654', 'It takes a wolf to catch a wolf.'),
  // The Devil Wears Prada, 2006
  'streep': ('tt0458352', 'That’s all.'),
  // Jerry Maguire, 1996
  'cruise': ('tt0116695', 'Show me the money!'),
  // Lost in Translation, 2003
  'johansson': ('tt0335266', 'I just don’t know what I’m supposed to be.'),
  // American Psycho, 2000
  'bale': ('tt0144084', 'I have to return some videotapes.'),
  // Edward Scissorhands, 1990
  'depp': ('tt0099487', 'I’m not finished.'),
  // The Shawshank Redemption, 1994
  'freeman': ('tt0111161', 'Get busy living, or get busy dying.'),
  // Carol, 2015
  'blanchett': (
    'tt2402927',
    'What a strange girl you are. Flung out of space.'
  ),
  // Black Swan, 2010
  'portman': ('tt0947798', 'I just want to be perfect.'),
  // Joker, 2019
  'phoenix': (
    'tt7286456',
    'Is it just me, or is it getting crazier out there?'
  ),
  // Barbie, 2023
  'robbie': ('tt1517268', 'Hi, Barbie!'),
  // La La Land, 2016
  'emma_stone': (
    'tt3783958',
    'People love what other people are passionate about.'
  ),
  // The Notebook, 2004
  'gosling': ('tt0332280', 'It wasn’t over. It still isn’t over.'),
  // Oppenheimer, 2023
  'murphy': ('tt15398776', 'Now I am become Death, the destroyer of worlds.'),
  // The Matrix, 1999
  'reeves': ('tt0133093', 'I know kung fu.'),
  // A Few Good Men, 1992
  'nicholson': ('tt0104257', 'You can’t handle the truth!'),
  // Roman Holiday, 1953
  'audrey_hepburn': ('tt0046250', 'Rome! By all means, Rome.'),
};
