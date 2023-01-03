/* 
  WS 22/23
  The open mensa API does not seem to support other languages than german.
  If that changes or internationalization for the menu is implemented, the
  following Map keys won't be valid for other languages and need to be reworked.
  For example use the ID of the dish as key (if it matches for every language)
  or use the i18n identifier.
*/
const FoodBackupPicturesRootPath = 'assets/icons/mensa_extra';
const NoImageAvailablePath =
    '$FoodBackupPicturesRootPath/No_image_available.png';
const FoodBackupPictures = <String, String>{
  'Curry Kokos Suppe': '$FoodBackupPicturesRootPath/curry-kokos-suppe.jpg',
  'Gemischter Salat': '$FoodBackupPicturesRootPath/salat.jpg',
  'Pommes frites': '$FoodBackupPicturesRootPath/pommes.jpg',
  'Mediterran Wedges': '$FoodBackupPicturesRootPath/wedges.jpg',
  'Tiramisu im Glas': '$FoodBackupPicturesRootPath/tiramisu.jpg',
  'Heidelbeerquark': '$FoodBackupPicturesRootPath/heidelbeerquark.jpg',
  'Moccapudding - vegan': '$FoodBackupPicturesRootPath/pudding_dark.jpg',
};
