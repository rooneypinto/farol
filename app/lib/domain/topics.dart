/// Shared topic taxonomy for every language.
///
/// Internal keys are stable, language-neutral identifiers (authored in
/// European Portuguese); the l10n layer maps them to the six display
/// languages. The reference API uses the same list, so every language (and
/// every feed snapshot) offers exactly the same topic choices.
const List<String> canonicalTopics = [
  'Mundo',
  'Política',
  'Economia',
  'Tecnologia',
  'Inteligência Artificial',
  'Ciência',
  'Saúde',
  'Saúde Mental',
  'Ambiente',
  'Cultura',
  'Música',
  'Entretenimento',
  'Jogos',
  'História',
  'LGBTQ',
  'Sociedade',
  'Desporto',
];

const Set<String> canonicalTopicSet = {
  'Mundo',
  'Política',
  'Economia',
  'Tecnologia',
  'Inteligência Artificial',
  'Ciência',
  'Saúde',
  'Saúde Mental',
  'Ambiente',
  'Cultura',
  'Música',
  'Entretenimento',
  'Jogos',
  'História',
  'LGBTQ',
  'Sociedade',
  'Desporto',
};

/// Topics that existed before the 17-topic taxonomy. Existing preferences get
/// these new keys added on load so new stories are not silently filtered out.
const Set<String> topicsAddedInCurrentEdition = {
  'Inteligência Artificial',
  'Saúde Mental',
  'Música',
  'Entretenimento',
  'Jogos',
  'História',
  'LGBTQ',
};

/// The ten-topic default from earlier releases. A stored preference that
/// still contains all of these is treated as the old "everything selected"
/// default and gets the new topics added on load.
const Set<String> legacyDefaultTopics = {
  'Mundo',
  'Política',
  'Economia',
  'Tecnologia',
  'Ciência',
  'Saúde',
  'Ambiente',
  'Cultura',
  'Sociedade',
  'Desporto',
};
