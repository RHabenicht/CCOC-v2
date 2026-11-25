unit ccoc_consts;

interface

uses Messages;

resourcestring

  NuYen = '¥';

  // XML parsing errors
  SNotParsable =        'Can only parse ''%s'' elements';

  // Validating
  SValid       =        '< Valid >';

  // Datatrail
  SGenerator   =        'CCOC for Matrix';
  SHomepage    =        'http://ccoc.sf.net/';
  SEmail       =        'sf_yourshadow@bezeqint.net';

const
  SFormCaption = 'CCOC - Version %d.%d (%s) - [ %s %s]';
  CMajorVersion = 1;
  CMinorVersion = 61;
  SReleaseDate = '24/6/2004';

  // Consts relating to painting
  PanelSpacing = 15;
  ItemSpacing = 15;
  LeftMargin = 7;
  PanelMarginX = 7;
  PanelMarginY = 8;
  PanelWidth   = 230;
  ControlWidth = PanelWidth div 2 - LeftMargin;

  // Used when deleting in Edit Pages
  IM_REMOVEITEM = WM_USER + 1;

  NewLine = #13#10;

  SUntitled = 'untitled';
  SDataChanged =        'The data in the %s file has changed.'+NewLine+NewLine+
                        'Do you want to save the changes ?';

  SiffVersion  =        1.3;

  // COM/OLE
  SUnrecognizedType =    'Unrecognized type: %s';
  STypeNotSet =          'Type has to be set first';
  STypeSet =             'Type has already been set';
  SUnsupportedDataType = 'Unsupported data type';

  // Consts related to terminal construction tasks
  esPlus = -1000;
  esMinus = -1001;
  esMultiply = -1002;
  esDivide = -1003;
  esMPCP = -1004;
  esRating = -1005;

  tuHours = 0;
  tuDays = 1;
  tuMonths = 2;

  ctDesignMod = 0;
  ctSoftRating = 1;
  ctMulti = 2;
  ctTimeUnit = 3;
  ctTime = 4;
  ctTest = 5;
  ctTgt = 6;
  ctTgt2 = 7;
  ctParts = 8;
  ctTools = 9;
  tiDesign = 0;
  tiPlan = 1;
  tiSoftware = 2;
  tiCook = 3;
  tiInstall = 4;
  tiLoadSoftware = 5;

implementation

end.
