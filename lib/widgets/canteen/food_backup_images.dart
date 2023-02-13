/* 
  WS 22/23
  The open mensa API does not seem to support other languages than german.
  If that changes or internationalization for the menu is implemented, the
  following Map keys won't be valid for other languages and need to be reworked.
  For example use the ID of the dish as key (if it matches for every language)
  or use the i18n identifier.
*/
const foodBackupPicturesRootPath = 'assets/icons/mensa_extra';
const noImageAvailablePath =
    '$foodBackupPicturesRootPath/No_image_available.png';
const foodBackupPictures = <String, String>{
  'Curry Kokos Suppe': '$foodBackupPicturesRootPath/curry-kokos-suppe.jpg',
  'Gemischter Salat': '$foodBackupPicturesRootPath/salat.jpg',
  'Pommes frites': '$foodBackupPicturesRootPath/pommes.jpg',
  'Mediterran Wedges': '$foodBackupPicturesRootPath/wedges.jpg',
  'Tiramisu im Glas': '$foodBackupPicturesRootPath/tiramisu.jpg',
  'Heidelbeerquark': '$foodBackupPicturesRootPath/heidelbeerquark.jpg',
  'Moccapudding - vegan': '$foodBackupPicturesRootPath/pudding_dark.jpg',
};
