unit NeoUI.Maps.Marker;

interface

uses
   System.Generics.Collections,
   System.SysUtils,
   System.Classes,
   System.UITypes,
   System.Types,
   System.Math,
   System.Math.Vectors,
   System.Rtti,
   FMX.Types,
   FMX.Graphics,
   System.Skia,
   FMX.Skia,
   NeoUI.Interfaces,
   NeoUI.WidgetBase,
   NeoUI.CoreControl,
   NeoUI.CoreIcon,
   NeoUI.Text,
   NeoUI.PhysicalMotion,
   NeoUI.MotionScheme,
   NeoUI.Ani,
   NeoUI.Theme,
   NeoUI.SvgWidget,
   NeoUI.Core;

const
   { Acidente (Carro Danificado / Colis�o) }
   ICO_PATH_ACCIDENT  = 'm8.33,4.95l4.455-.495.495-4.455,2.885,2.885,2.885-2.885.495,4.455,4.455.495-2.583,2.583c-.683-.344-1.45-.533-2.25-.533h-6.333'+
                        'c-.714,0-1.401.151-2.026.427l-2.477-2.477Zm-1.806,6.947l-3.913.83h0s0,0,0,0l-.415-1.957c-.141-.663-.206-1.333-.195-2.003'+
                        'l1.737-.368.207.978c.1.471.515.793.978.793.069,0,.138-.007.208-.021.54-.115.885-.646.771-1.186l-.207-.978,2.345-.497'+
                        '-1.687-1.687-4.089.867.478-2.539c.075-.398.379-.709.775-.793,0,0,6.414-1.344,6.483-1.344.324,0,.632.158.822.433l.152.22'+
                        '.26-2.342c-.588-.287-1.266-.379-1.937-.236L3.101,1.379C1.912,1.631.999,2.565.775,3.759L.189,6.871'+
                        'c-.27,1.436-.253,2.887.05,4.315l.829,3.913,1.957-.415.414,1.956,2.704-.572c.157-1.05.444-2.076.857-3.067l.55-1.32-1.026.218h0Zm16.63,1.872'+
                        'c.562,1.347.846,2.77.846,4.23v4h-2v2h-4v-2h-4v2h-4v-2h-2v-4c0-1.461.285-2.884.846-4.23l1.218-2.923'+
                        'c.467-1.122,1.554-1.846,2.769-1.846h6.333c1.215,0,2.302.725,2.77,1.847l1.218,2.923Zm-12.237.23h10.167l-.994-2.384'+
                        'c-.156-.374-.519-.616-.923-.616h-6.333c-.405,0-.768.242-.923.615l-.994,2.385Zm11.083,4c0-.679-.075-1.347-.224-2h-1.776'+
                        'v1c0,.553-.448,1-1,1s-1-.447-1-1v-1h-4v1c0,.553-.448,1-1,1s-1-.447-1-1v-1h-1.776c-.149.653-.224,1.321-.224,2v2h12v-2Z';

   { Capivara Detalhada (Path Customizado) }
   ICO_PATH_FAUNA     = 'M79.529,135.682C94.729,145.095 124.067,142.473 133.967,141.18C133.074,133.569 145.609,109.82 137.499,127.208'+
                        'C128.553,146.388 135.739,178.748 142.545,190.256C161.091,190.329 174.506,190.256 174.506,190.256'+
                        'C174.506,190.256 173.836,180.882 171.189,177.291C168.375,173.472 159.581,171.261 157.621,167.341'+
                        'C155.661,163.421 155.812,155.28 155.812,155.28L210.688,93.47C210.688,93.47 233.303,95.379 239.936,93.771'+
                        'C247.059,92.045 247.125,80.575 248.647,72.442C249.591,67.395 249.293,50.507 206.467,41.308'+
                        'C203.116,35.371 191.944,30.805 189.582,33.167C187.22,35.529 181.139,38.393 192.295,55.479'+
                        'C196.392,61.752 186.882,45.255 186.882,45.255C186.882,45.255 164.695,56.82 152.797,56.082'+
                        'C129.226,54.62 88.775,19.498 34,59.398C28.775,63.204 17.24,77.39 17.417,88.645C17.768,111.008 30.03,119.752 30.985,128.445'+
                        'C31.518,133.296 24.352,137.139 23.145,140.808C22.139,143.869 22.408,147.526 23.748,150.456'+
                        'C27.517,158.697 45.759,190.256 45.759,190.256C45.759,190.256 73.147,191.462 78.021,189.352'+
                        'C81.735,187.744 77.671,180.638 75.006,177.592C71.84,173.974 62.464,172.347 59.026,167.642'+
                        'C54.252,161.11 54.039,148.192 61.739,144.727C67.77,142.014 86.464,143.22 83.147,113.671'+
                        'M219.461,58.792C226.119,58.81 226.138,67.669 219.545,67.694C212.461,67.526 212.528,58.492 219.461,58.792Z';

   { Homem Trabalhando }
   ICO_PATH_MAINT     = 'm9 3c.026-1.484.873-1.993 2-2 1.123.007 1.975.547 2 2-.028 1.513-.873 1.993-2 2-1.123-.007-1.972-.491-2-2zm-.606 14.002'+
                        'c-.827.046-1.46.754-1.415 1.581.072 1.312-.064 2.399-.108 2.702-.119.819.449 1.58 1.27 1.699.803.122 1.584-.446 1.699'+
                        '-1.27.069-.477.221-1.752.136-3.298-.045-.826-.737-1.447-1.581-1.415zm-3.441-1.936c-.79-.241-1.631.199-1.876.991-.744 '+
                        '2.41-1.511 4.003-1.901 4.738-.389.731-.111 1.64.62 2.028.717.385 1.637.118 2.028-.62.441-.828 1.303-2.614 2.12-5.262.244'+
                        '-.791-.199-1.631-.991-1.876zm18.026 6.237c-.015-.068-.372-1.708-1.944-4.361-1.521-2.569-2.74-3.675-2.874-3.793-.379-.33'+
                        '-.941-.33-1.32 0-.108.095-.922.844-2.026 2.464l-4.923-3.156c.361-.535.717-1.122 1.008-1.721.32.456.573.902.668 1.208.242'+
                        '.798 1.106 1.234 1.876.989.791-.244 1.234-1.084.989-1.876-.42-1.359-2.297-4.214-4.434-4.926-.237-.08-.889-.105-.999-.105'+
                        '-.323-.018-1.519.002-2.331.987-.684.829-1.139 1.587-1.581 2.365l-1.779-1.14c-.698-.447-1.625-.244-2.072.453s-.244 1.625.453 '+
                        '2.072l11.587 7.428c-.984 1.904-1.244 3.056-1.256 3.112-.105.5.183.999.668 1.157.067.022 1.688.54 4.811.54s4.743-.518 '+
                        '4.811-.54c.485-.158.773-.657.668-1.157z';

   { Deslizamento }
   ICO_PATH_LANDSLIDE = 'M11 12L8 8H2V22H22L16 14L11 12M12.53 14.77L6 16.95L4 16.28V14.39L6 15.06L9.95 13.74L12.53 14.77M7 10L8.57 12.09L6 12.95L4 12.28V10'+
                        'H7M4 20V18.39L6 19.06L15.03 16.05L18 20H4M17 6V1L12 0L9 2V6L12 8L17 6M11 3.07L12.42 2.12L15 2.64V4.65L12.23 5.76L11 4.93V3.07M18.5 7'+
                        'L16 9V12L18.5 14L23 12V8L18.5 7M21 10.7L18.8 11.68L18 11.04V9.96L19 9.16L21 9.6V10.7Z';

   { Alagamento }

   ICO_PATH_FLOOD      = 'M 4.903 25.045 C 5.693 25.871 6.971 25.871 7.761 25.045 L 8.835 23.919 L 12.914 28.191 C 14.316 27.528 15.842 27.192 17.382 27.208 '+
                         'C 19.618 27.185 21.805 27.893 23.637 29.238 C 27.406 26.531 32.376 26.531 36.145 29.238 C 37.498 28.259 39.042 27.615 40.665 27.352 '+
                         'C 41.236 25.933 41.697 24.468 42.046 22.972 C 42.474 20.534 41.454 18.679 40.662 17.495 C 39.317 15.576 37.817 13.785 36.176 12.139 '+
                         'C 34.605 10.427 32.896 8.86 31.065 7.457 C 29.934 6.61 28.166 5.55 25.838 5.99 C 24.528 6.237 21.747 7.336 19.37 8.414 '+
                         'C 19.374 7.52 19.059 6.658 18.487 5.994 C 18.312 5.81 18.132 5.626 17.948 5.451 C 17.171 4.661 15.935 4.661 15.159 5.451 '+
                         'C 14.851 5.752 14.524 6.088 14.144 6.515 C 13.37 7.359 13.37 8.693 14.144 9.536 L 14.756 10.186 L 14.838 10.272 '+
                         'C 14.668 10.297 14.504 10.325 14.341 10.362 C 12.638 10.727 11.085 11.631 9.89 12.951 L 3.035 20.112 C 2.247 20.939 2.247 22.28 3.035 23.106 '+
                         'L 4.903 25.045 Z M 13.942 16.383 L 14.627 15.663 C 15.356 14.9 16.574 15.066 17.095 15.996 L 19.027 19.456 C 19.637 20.551 18.887 21.929 17.677 21.935 '+
                         'C 17.258 21.937 16.856 21.764 16.56 21.453 L 13.942 18.712 C 13.328 18.068 13.328 17.024 13.942 16.383 Z M 44.444 33.282 '+
                         'C 44.444 34.466 43.529 35.424 42.401 35.424 C 41.668 35.403 40.954 35.659 40.387 36.146 C 37.845 38.035 34.442 38.035 31.901 36.146 '+
                         'C 30.716 35.184 29.061 35.184 27.878 36.146 C 25.337 38.037 21.933 38.037 19.391 36.146 C 18.825 35.66 18.113 35.404 17.382 35.424 '+
                         'C 16.651 35.404 15.938 35.66 15.372 36.146 C 14.145 37.09 12.655 37.588 11.132 37.564 C 9.609 37.588 8.12 37.09 6.891 36.146 '+
                         'C 6.326 35.659 5.612 35.403 4.882 35.424 C 3.309 35.5 2.251 33.764 2.974 32.301 C 3.34 31.559 4.085 31.108 4.882 31.147 '+
                         'C 6.406 31.123 7.894 31.622 9.122 32.564 C 9.688 33.05 10.401 33.307 11.132 33.287 C 11.862 33.307 12.576 33.05 13.141 32.564 '+
                         'C 14.37 31.622 15.859 31.123 17.382 31.147 C 18.906 31.123 20.395 31.622 21.623 32.564 C 22.806 33.526 24.46 33.526 25.642 32.564 '+
                         'C 28.183 30.674 31.588 30.674 34.128 32.564 C 35.312 33.527 36.968 33.527 38.151 32.564 C 39.381 31.621 40.872 31.122 42.397 31.147 '+
                         'C 43.525 31.144 44.442 32.1 44.444 33.282 Z M 44.444 42.583 C 44.439 43.762 43.526 44.716 42.401 44.716 C 41.668 44.696 40.954 44.951 40.387 45.438 '+
                         'C 37.845 47.327 34.442 47.327 31.901 45.438 C 30.716 44.477 29.061 44.477 27.878 45.438 C 25.337 47.329 21.933 47.329 19.391 45.438 '+
                         'C 18.825 44.952 18.113 44.696 17.382 44.716 C 16.651 44.696 15.938 44.952 15.372 45.438 C 14.145 46.383 12.655 46.88 11.132 46.858 '+
                         'C 9.609 46.88 8.12 46.383 6.891 45.438 C 6.326 44.952 5.612 44.696 4.882 44.716 C 3.309 44.791 2.251 43.056 2.974 41.593 '+
                         'C 3.34 40.85 4.085 40.4 4.882 40.438 C 6.406 40.415 7.894 40.914 9.122 41.856 C 9.688 42.343 10.401 42.599 11.132 42.579 '+
                         'C 11.862 42.599 12.576 42.343 13.141 41.856 C 14.37 40.914 15.859 40.415 17.382 40.438 C 18.906 40.415 20.395 40.914 21.623 41.856 '+
                         'C 22.806 42.818 24.46 42.818 25.642 41.856 C 28.183 39.966 31.588 39.966 34.128 41.856 C 35.312 42.819 36.968 42.819 38.151 41.856 '+
                         'C 39.381 40.913 40.872 40.414 42.397 40.438 C 43.53 40.435 44.449 41.401 44.444 42.588 L 44.444 42.583 Z';

   { Buraco (Premium) }
   ICO_PATH_POTHOLE   = 'M 82.323 355.236 L 398.945 355.236 L 398.945 304.294 L 369.724 304.294 L 363.769 329.728 L 310.997 342.48 '+
                        'L 289.004 304.211 L 82.324 304.293 L 82.323 355.236 ZM 303 161 C 303 169.285 296.284 176 287.999 176 '+
                        'C 279.716 176 273 169.285 273 161 C 273 152.716 279.716 146 287.999 146 C 296.284 146 303 152.716 303 161 Z'+
                        'M 354.015 198.07 L 340.631 146.121 C 338.154 136.185 331.147 127.141 315.95 125.236 L 240.853 116.168 '+
                        'L 212.65 112.767 C 197.499 111.003 188.449 118.112 183.502 127.152 L 157.569 174.358 C 149.633 174.399 '+
                        '134.684 181.684 132.564 198.664 L 124.574 261.786 L 143.755 264.101 L 141.206 284.249 '+
                        'C 138.011 309.091 174.043 313.141 177.143 288.586 L 179.69 268.441 L 244.476 276.258 L 309.104 284.063 '+
                        'L 306.557 304.208 C 303.516 328.772 339.482 333.405 342.648 308.57 L 345.198 288.422 L 364.381 290.737 '+
                        'L 372.373 227.615 C 374.46 210.633 361.768 200.006 354.019 198.07 L 354.015 198.07 Z M 185.819 213.57 '+
                        'C 184.664 222.783 176.269 229.375 167.107 228.242 C 157.912 227.155 151.422 218.77 152.618 209.559 '+
                        'C 153.761 200.278 162.149 193.681 171.33 194.868 C 180.508 195.903 187.001 204.296 185.819 213.57 Z '+
                        'M 316.19 193.031 C 314.954 186.245 310.381 180.422 301.991 179.413 L 269.948 175.532 '+
                        'C 262.089 174.581 255.908 178.775 252.93 185.394 L 178.085 176.361 L 197.853 139.107 '+
                        'C 200.343 133.782 203.625 130.154 210.19 130.847 L 261.926 137.101 L 262.079 137.117 L 313.981 143.382 '+
                        'C 320.429 144.258 322.71 148.554 323.881 154.323 L 333.764 195.155 L 316.19 193.031 Z '+
                        'M 350.204 233.42 C 348.979 242.624 340.588 249.205 331.49 248.087 C 322.229 246.997 315.726 238.603 '+
                        '316.844 229.388 C 318.068 220.118 326.464 213.52 335.718 214.716 C 344.825 215.739 351.319 224.13 350.204 233.42 Z';

   { Defeito na Pista (Premium) }
   ICO_PATH_DEFECT    = 'M61,59.73,54.82,38.24a1,1,0,0,0-.66-.68,1,1,0,0,0-.92.17l-7.17,5.73,3.77-5.92a1,1,0,0,0-.45-1.46l-5.17-2.22,7.34-4.28A1,1,0,0,0,52,28.44'+
                        'L45,3.73A1,1,0,0,0,44,3H20a1,1,0,0,0-1,.73L13.37,23.56a1,1,0,0,0,.32,1,1,1,0,0,0,1.09.13l4.88-2.44-6.4,7a1,1,0,0,0-.18,1.06L15.7,36.5,9.16,39.56'+
                        'a1,1,0,0,0-.54.63L3,59.73a1,1,0,0,0,.16.87A1,1,0,0,0,4,61H60a1,1,0,0,0,.8-.4A1,1,0,0,0,61,59.73ZM5.33,59l5.09-17.83,7-3.26a1,1,0,0,0,.5-1.3'+
                        'L15.17,30.2l9.57-10.53a1,1,0,0,0-1.19-1.56l-7.63,3.81L20.75,5h22.5l6.64,23.24-8.39,4.9a1,1,0,0,0-.5.92,1,1,0,0,0,.61.86l5.91,2.54-6.36,10'+
                        'a1,1,0,0,0,1.46,1.32l10.69-8.55L58.67,59Z' +
                        'M32,8a1,1,0,0,0-1,1v5a1,1,0,0,0,2,0V9A1,1,0,0,0,32,8Z' +
                        'M32,48a1,1,0,0,0-1,1v5a1,1,0,0,0,2,0V49A1,1,0,0,0,32,48Z' +
                        'M32,38a1,1,0,0,0-1,1v5a1,1,0,0,0,2,0V39A1,1,0,0,0,32,38Z' +
                        'M32,18a1,1,0,0,0-1,1v5a1,1,0,0,0,2,0V19A1,1,0,0,0,32,18Z' +
                        'M32,28a1,1,0,0,0-1,1v5a1,1,0,0,0,2,0V29A1,1,0,0,0,32,28Z';
   { Via Interditada (Premium) }
   ICO_PATH_CLOSED    = 'm23 22h-.226l-4.11-11.816c-.246-.708-.915-1.184-1.665-1.184s-1.418.476-1.664 1.183l-4.11 11.817h-.226c-.552 0-1 .448-1 1s.448'+
                        ' 1 1 1h12c.552 0 1-.448 1-1s-.448-1-1-1zm-6-10.514.874 2.514h-1.749l.874-2.514zm-1.57 4.514h3.14l.696 2h-4.531l.696-2zm-2.087 6 .696-2h5.922l.696 2z'+
                        'm9.657-22c-.552 0-1 .448-1 1v1h-20v-1c0-.552-.448-1-1-1s-1 .448-1 1v18c0 .552.448 1 1 1s1-.448'+
                        ' 1-1v-6h9.5c.552 0 1-.448 1-1s-.448-1-1-1h-1.586l7-7h4.172l-2.043 2.043c-.391.391-.391 1.023 0 1.414.195.195.451.293.707.293s.512-.098'+
                        '.707-.293l1.543-1.543v8.086c0 .552.448 1 1 1s1-.448 1-1v-13c0-.552-.448-1-1-1zm-21 4h5.086l-5.086 5.086zm5.086 7h-4.172l7-7h4.172z';

   { Objetos na Pista (Premium) }
   ICO_PATH_OBJECT    = 'M22.344,13.324c-.532-1.388-1.888-2.32-3.373-2.32l-3.963-.003h-.005c-.968,0-1.91,.397-2.586,1.09l-2.39,2.449c-.663,.679-1.028,1.575-1.028,2.524v1.416'+
                        'c0,.908,.338,1.777,.953,2.446l1.75,1.904c.682,.743,1.652,1.169,2.662,1.169h4.866c1.31,0,2.52-.711,3.158-1.854l1.154-2.071c.523-.938,.602-2.052,.217'+
                        '-3.053l-1.416-3.697Zm-.548,5.777l-1.154,2.069c-.285,.512-.826,.829-1.411,.829h-4.866c-.451,0-.884-.19-1.189-.522l-1.75-1.904c-.274-.299-.426-.687-.426'+
                        '-1.093v-1.416c0-.424,.163-.824,.459-1.128l2.39-2.449c.302-.31,.722-.486,1.155-.486h.002l3.964,.003c.663,0,1.269,.417,1.506,1.036l1.416,3.697c.172,.447,'+
                        '.136,.944-.097,1.364ZM11,7.541v-2.405'+
                        'c0-1.124-.549-2.181-1.468-2.827L7.144,.629c-1.14-.801-2.639-.841-3.82-.104L1.625,1.587c-1.018,.635-1.625,1.731-1.625,2.932v2.981c0,1.447,.914,2.753,'+
                        '2.275,3.248l2.88,1.047c1.144,.418,2.452,.195,3.393-.593l1.208-1.006c.791-.659,1.244-1.627,1.244-2.655Zm-2,0c0,.434-.191,.841-.523,1.118l-1.209,1.007'+
                        'c-.396,.33-.943,.427-1.429,.25l-2.879-1.047c-.574-.209-.959-.759-.959-1.369v-2.981c0-.506,.255-.968,.685-1.235l1.699-1.062c.497-.31,1.129-.294,1.609,'+
                        '.045l2.388,1.68c.387,.272,.619,.717,.619,1.19v2.405Zm7.037,.309c.547,.721,1.413,1.15,2.317,1.15h1.607c.771,0,1.498-.299,2.045-.841h0l1.13-1.119c.787'+
                        '-.779,1.062-1.917,.719-2.968l-.674-2.067c-.392-1.199-1.503-2.005-2.764-2.005h-2.489c-.887,0-1.715,.397-2.271,1.091l-1.021,1.277c-.833,1.04-.853,2.51'+
                        '-.046,3.573l1.446,1.908Zm.162-4.231l1.021-1.277c.174-.217,.432-.341,.709-.341h2.489c.394,0,.741,.252,.863,.625l.674,2.067c.107,.328,.021,.683-.225,'+
                        '.926l-1.13,1.119c-.171,.169-.398,.263-.639,.263h-1.607c-.282,0-.553-.135-.723-.359l-1.446-1.908c-.251-.331-.246-.79,.014-1.114ZM4.827,16.594c-.495'+
                        '-.716-1.431-.982-2.225-.627l-1.522,.673c-.656,.29-1.08,.94-1.08,1.658v1.271c0,.688,.399,1.327,1.016,1.628l1.265,.618c.743,.367,1.651,.181,2.19-.467'+
                        'l1.108-1.33c.52-.622,.561-1.523,.1-2.191l-.852-1.232Zm-1.798,3.36l-1.029-.503v-1.031l1.27-.562,.682,.988-.923,1.108Zm14.971-.954c0,.553-.448,1-1,1h-2'+
                        'c-.265,0-.52-.105-.707-.293l-1-1c-.391-.391-.391-1.023,0-1.414s1.023-.391,1.414,0l.707,.707h1.586c.552,0,1,.447,1,1Z';

   { �cones de M�dia (24x24) }
   ICO_PATH_AUDIO     = 'm19,8v8c0,.553-.447,1-1,1s-1-.447-1-1v-8c0-.553.447-1,1-1s1,.447,1,1ZM14,0c-.553,0-1,.447-1,1v22c0,.553.447,1,1,1s1-.447,1-1V1c0-.553-.447-1-1-1Zm8,4'+
                        'c-.553,0-1,.447-1,1v14c0,.553.447,1,1,1s1-.447,1-1V5c0-.553-.447-1-1-1Zm-12,0c-.553,0-1,.447-1,1v14c0,.553.447,1,1,1s1-.447,1-1V5c0-.553-.447-1-1-1Z'+
                        'm-4,3c-.553,0-1,.447-1,1v8c0,.553.447,1,1,1s1-.447,1-1v-8c0-.553-.447-1-1-1Zm-4,2c-.553,0-1,.447-1,1v4c0,.553.447,1,1,1s1-.447,1-1v-4c0-.553-.447-1-1-1Z';
   ICO_PATH_PHOTO     = 'M19.5,0H4.5A4.505,4.505,0,0,0,0,4.5v15A4.505,4.505,0,0,0,4.5,24h15A4.505,4.505,0,0,0,24,19.5V4.5A4.505,4.505,0,0,0,19.5,0ZM4.5,3h15A1.5,1.5,0,0,1,21,4.5'+
                        'v15a1.492,1.492,0,0,1-.44,1.06l-8.732-8.732a4,4,0,0,0-5.656,0L3,15V4.5A1.5,1.5,0,0,1,4.5,3Z';
   ICO_PATH_VIDEO     = 'm9,4c0,2.209-1.791,4-4,4S1,6.209,1,4,2.791,0,5,0s4,1.791,4,4ZM14,0c-2.209,0-4,1.791-4,4s1.791,4,4,4,4-1.791,4-4S16.209,0,14,0Zm5,14v6c0,2.209-1.791,4-4,4'+
                        'H4c-2.209,0-4-1.791-4-4v-6c0-2.209,1.791-4,4-4h11c2.209,0,4,1.791,4,4Zm2.765-2.114l-.765.765v7.75l.765.765c.825.825,2.235.241,2.235-.926v-7.429c0-1.166'+
                        '-1.41-1.75-2.235-.926Z';
   ICO_PATH_HOME      = 'M23.121,9.069,15.536,1.483a5.008,5.008,0,0,0-7.072,0L.879,9.069A2.978,2.978,0,0,0,0,11.19v9.817a3,3,0,0,0,3,3H21a3,3,0,0,0,3-3V11.19A2.978,2.978,0,0,0,23.121,9.069ZM15,22.007H9V18.073a3,3,0,0,1,6,0Zm7-1a1,1,0,0,1-1,1H17V18.073a5,5,0,0,0-10,0v3.934H3a1,1,0,0,1-1-1V11.19a1.008,1.008,0,0,1,.293-.707L9.878,2.9a3.008,3.008,0,0,1,4.244,0l7.585,7.586A1.008,1.008,0,0,1,22,11.19Z';

type
   TNeoMapMarkerWidget = class;

   { Enumerado para os tipos de marcadores NeoUI }
   TNeoMapMarkerType = (Simple, Accident, Fauna, Maintenance, Landslide, Flood, Pothole, RoadDefect, ObjectOnRoad, RoadClosed, Home, Audio, Photo, Video, Custom);

   { Builder para configura��o fluente do Badge no Marcador }
   TNeoMapMarkerWidgetBadgeBuilder = class
   private
      FMarker : TNeoMapMarkerWidget;
      FBadge  : TNeoBadge;
   public
      constructor Create(aMarker : TNeoMapMarkerWidget; aBadge : TNeoBadge);
      function Value(const aValue : String)  : TNeoMapMarkerWidgetBadgeBuilder; overload;
      function Value(const aValue : Integer) : TNeoMapMarkerWidgetBadgeBuilder; overload;
      function Color(const aColor : TAlphaColor) : TNeoMapMarkerWidgetBadgeBuilder;
      function Done : TNeoMapMarkerWidget;
   end;

   { TNeoMapMarkerWidget - Marcador de Mapa Inteligente }
   TNeoMapMarkerWidget = class(TNeoClickableWidget, INeoPhysicalMotionListener)
   private
      FMarkerColor : TAlphaColor;
      FShadowColor : TAlphaColor;
      FCenterColor : TAlphaColor;

      { Icon Styling }
      FIconFillColor       : TAlphaColor;
      FIconStrokeColor     : TAlphaColor;
      FIconStrokeThickness : Single;

      FToFrame             : String;
      FCommand             : String;
      FPayload             : TValue;

      FMarkerType  : TNeoMapMarkerType;
      FBadge       : TNeoBadge;
      FFillCenter  : Boolean;
      FPaint       : ISkPaint;

      { Motores de Movimento e Anima��o }
      FPulserID    : Integer;
      FPulseScale  : Single;
      FIsElevated  : Boolean;
      FIsPulsating : Boolean;

      { Motores de Movimento e Anima��o }
      FElevator       : INeoPhysicalMotion;
      FSpringX        : INeoPhysicalMotion;
      FSpringY        : INeoPhysicalMotion;
      FSquashX        : Single;
      FSquashY        : Single;
      FUpdatingSpring : Boolean;
      FIsClicking     : Boolean;
      FPaintingSnapshot : Boolean;

      function  GetBadge : TNeoBadge;
      procedure UpdateTransform;

      procedure OnSpringXChanged(const aValue: Single);
      procedure OnSpringYChanged(const aValue: Single);

      { INeoPhysicalMotionListener }
      procedure OnSpringPhysicsChanged(const aValue: Single);
      procedure OnSpringPhysicsStopped;
   protected
      procedure Resize; Override;
      procedure PaintBackground(const aCanvas: ISkCanvas); override;
      procedure PaintInternal(const aCanvas: ISkCanvas); virtual;
      procedure MouseDown(const aButton: TMouseButton; const aShift: TShiftState; const aX, aY: Single); override;
      procedure MouseUp(const aButton: TMouseButton; const aShift: TShiftState; const aX, aY: Single); override;
      procedure DoClick(const aX, aY: Single); override;
      procedure SetPropX(const aValue: Single); override;
      procedure SetPropY(const aValue: Single); override;
    public
      constructor Create; override;
      destructor  Destroy; override;
      procedure PaintImage(const aCanvas: ISkCanvas); override;

      { API Fluente - Marker }
      function MarkerColor(const aValue : TAlphaColor) : TNeoMapMarkerWidget;
      function ShadowColor(const aValue : TAlphaColor) : TNeoMapMarkerWidget;
      function CenterColor(const aValue : TAlphaColor) : TNeoMapMarkerWidget;

      { API Fluente - Icon Styling }
      function IconFillColor      (const aValue : TAlphaColor) : TNeoMapMarkerWidget;
      function IconStrokeColor    (const aValue : TAlphaColor) : TNeoMapMarkerWidget;
      function IconStrokeThickness(const aValue : Single)      : TNeoMapMarkerWidget;

      { Aliases }
      function IconColor(const aValue : TAlphaColor) : TNeoMapMarkerWidget; inline;

      { Mensageria PubSub }
      function SendMessageOnClick   (const aToFrame, aCommand : String; const aPayload : TValue) : TNeoMapMarkerWidget;
      function PublishMessageOnClick(const aCommand : String; const aPayload : TValue) : TNeoMapMarkerWidget;

      procedure ExecuteClick;
      procedure SnapTo(const aX, aY: Single);

      { Fluent Types }
      function MarkerSimple          : TNeoMapMarkerWidget;
      function MarkerAccident        : TNeoMapMarkerWidget;
      function MarkerFauna           : TNeoMapMarkerWidget;
      function MarkerMaintenance     : TNeoMapMarkerWidget;
      function MarkerLandslide       : TNeoMapMarkerWidget;
      function MarkerFlood           : TNeoMapMarkerWidget;
      function MarkerPothole         : TNeoMapMarkerWidget;
      function MarkerRoadDefect      : TNeoMapMarkerWidget;
      function MarkerObjectOnRoad    : TNeoMapMarkerWidget;
      function MarkerRoadClosed      : TNeoMapMarkerWidget;
      function MarkerHome            : TNeoMapMarkerWidget;
      function MarkerAudio           : TNeoMapMarkerWidget;
      function MarkerPhoto           : TNeoMapMarkerWidget;
      function MarkerVideo           : TNeoMapMarkerWidget;
      function MarkerCustom          : TNeoMapMarkerWidget;

      function Elevate(const aValue : Boolean = True) : TNeoMapMarkerWidget;
      function Pulsate(const aValue : Boolean = True) : TNeoMapMarkerWidget;
      function Badge : TNeoMapMarkerWidgetBadgeBuilder;

   end;

implementation

Uses
   NeoUI.PubSub;

type
   { Cache est�tico de caminhos para evitar parsing recorrente de SVG }
   TNeoMapMarkerGeometry = class
   public
      class var PinPath      : ISkPath;
      class var IconPaths    : TDictionary<TNeoMapMarkerType, ISkPath>;
      class procedure Initialize;
      class procedure Finalize;
      class function GetIconScale(const aType: TNeoMapMarkerType): Single;
      class function GetIconViewBox(const aType: TNeoMapMarkerType): TRectF;
   end;

type
   TNeoMapMarkerSpringXAdapter = class(TInterfacedObject, INeoPhysicalMotionListener)
   private
      FMarker : TNeoMapMarkerWidget;
   public
      constructor Create(aMarker : TNeoMapMarkerWidget);
      procedure OnSpringPhysicsChanged(const aValue: Single);
      procedure OnSpringPhysicsStopped;
   end;

   TNeoMapMarkerSpringYAdapter = class(TInterfacedObject, INeoPhysicalMotionListener)
   private
      FMarker : TNeoMapMarkerWidget;
   public
      constructor Create(aMarker : TNeoMapMarkerWidget);
      procedure OnSpringPhysicsChanged(const aValue: Single);
      procedure OnSpringPhysicsStopped;
   end;

{ TNeoMapMarkerGeometry }

class procedure TNeoMapMarkerGeometry.Initialize;
begin
  IconPaths := TDictionary<TNeoMapMarkerType, ISkPath>.Create;
  
  { Pin Base (O "Corpo" do Marcador) }
  PinPath := TSkPath.Create('M50,0 C22.38,0 0,22.38 0,50 C0,75 35,105 50,120 C65,105 100,75 100,50 C100,22.38 77.62,0 50,0 Z ' +
                                  'M50,82 C67.67,82 82,67.67 82,50 C82,32.33 67.67,18 50,18 C32.33,18 18,32.33 18,50 C18,67.67 32.33,82 50,82 Z');
                                  
  { �cones Internos }
  IconPaths.Add(Accident,     TSkPath.Create(ICO_PATH_ACCIDENT));
  IconPaths.Add(Fauna,        TSkPath.Create(ICO_PATH_FAUNA));
  IconPaths.Add(Maintenance,  TSkPath.Create(ICO_PATH_MAINT));
  IconPaths.Add(Landslide,    TSkPath.Create(ICO_PATH_LANDSLIDE));
  IconPaths.Add(Flood,        TSkPath.Create(ICO_PATH_FLOOD));
  IconPaths.Add(Pothole,      TSkPath.Create(ICO_PATH_POTHOLE));
  IconPaths.Add(RoadDefect,   TSkPath.Create(ICO_PATH_DEFECT));
  IconPaths.Add(ObjectOnRoad, TSkPath.Create(ICO_PATH_OBJECT));
  IconPaths.Add(RoadClosed,   TSkPath.Create(ICO_PATH_CLOSED));
  IconPaths.Add(Home,         TSkPath.Create(ICO_PATH_HOME));
  IconPaths.Add(Audio,        TSkPath.Create(ICO_PATH_AUDIO));
  IconPaths.Add(Photo,        TSkPath.Create(ICO_PATH_PHOTO));
  IconPaths.Add(Video,        TSkPath.Create(ICO_PATH_VIDEO));
end;

class procedure TNeoMapMarkerGeometry.Finalize;
begin
  PinPath := nil;
  IconPaths.Free;
end;

class function TNeoMapMarkerGeometry.GetIconScale(const aType: TNeoMapMarkerType): Single;
begin
  Result := 1.0;
end;

class function TNeoMapMarkerGeometry.GetIconViewBox(const aType: TNeoMapMarkerType): TRectF;
begin
  case aType of
     Accident,
     Maintenance,
     Landslide,
     ObjectOnRoad,
     RoadClosed,
     Home,
     Audio,
     Photo,
     Video       : Result := RectF(-1.3, -1.3, 26.6, 26.6);
     Fauna       : Result := RectF(0,    0, 260, 210);
     Flood       : Result := RectF(0,    0,  48,  48);
     Pothole     : Result := RectF(80, 110, 400, 360);
     RoadDefect  : Result := RectF(0,    0,  64,  64);
  else
     Result := RectF(0, 0, 100, 100);
     end;
end;

{ TNeoMapMarkerSpringXAdapter }

constructor TNeoMapMarkerSpringXAdapter.Create(aMarker: TNeoMapMarkerWidget);
begin
  inherited Create;
  FMarker := aMarker;
end;

procedure TNeoMapMarkerSpringXAdapter.OnSpringPhysicsChanged(const aValue: Single);
begin
  FMarker.OnSpringXChanged(aValue);
end;

procedure TNeoMapMarkerSpringXAdapter.OnSpringPhysicsStopped;
begin
end;

{ TNeoMapMarkerSpringYAdapter }

constructor TNeoMapMarkerSpringYAdapter.Create(aMarker: TNeoMapMarkerWidget);
begin
  inherited Create;
  FMarker := aMarker;
end;

procedure TNeoMapMarkerSpringYAdapter.OnSpringPhysicsChanged(const aValue: Single);
begin
  FMarker.OnSpringYChanged(aValue);
end;

procedure TNeoMapMarkerSpringYAdapter.OnSpringPhysicsStopped;
begin
end;

{ Constantes de caminhos SVG para os �cones internos }
type
   TBadgeCracker = Class(TNeoBadge);

{ TNeoMapMarkerWidgetBadgeBuilder }

constructor TNeoMapMarkerWidgetBadgeBuilder.Create(aMarker : TNeoMapMarkerWidget; aBadge : TNeoBadge);
begin
inherited Create;
FMarker := aMarker;
FBadge  := aBadge;
end;

function TNeoMapMarkerWidgetBadgeBuilder.Value(const aValue : String) : TNeoMapMarkerWidgetBadgeBuilder;
begin
FBadge.Caption(aValue);
FBadge.Visible(aValue <> '');
Result := Self;
end;

function TNeoMapMarkerWidgetBadgeBuilder.Value(const aValue : Integer) : TNeoMapMarkerWidgetBadgeBuilder;
begin
if aValue <= 0 then Result := Value('')
else Result := Value(IntToStr(aValue));
end;

function TNeoMapMarkerWidgetBadgeBuilder.Color(const aColor : TAlphaColor) : TNeoMapMarkerWidgetBadgeBuilder;
begin
FBadge.Background.Color(aColor).Done;
Result := Self;
end;

function TNeoMapMarkerWidgetBadgeBuilder.Done : TNeoMapMarkerWidget;
begin
Result := FMarker;
Free;
end;

{ TNeoMapMarkerWidget }

constructor TNeoMapMarkerWidget.Create;
begin
inherited;
FPaint               := TSkPaint.Create;
FPaint.AntiAlias     := True;
PropWidth            := 40;
PropHeight           := 50;
FPulseScale          := 1.0;
FFillCenter          := False;
FMarkerType          := TNeoMapMarkerType.Simple;
FIconFillColor       := TAlphaColors.White;
FIconStrokeColor     := TAlphaColors.Null;
FIconStrokeThickness := 1.0;

FMarkerColor := $FFFF5252; // Vermelho vibrante
FShadowColor := $33000000; // Sombra suave (20% Opacity)
FCenterColor := TAlphaColors.White;

{ Mola de Eleva��o }
FElevator    := TNeoSpringMotion.Create(Self);
FElevator.Reset(1.0);

{ Molas de Posicionamento (Elastic Catch-up) }
FSpringX := TNeoSpringMotion.Create(TNeoMapMarkerSpringXAdapter.Create(Self));
FSpringX.Setup(500.0, 35.0, 1.0);

FSpringY := TNeoSpringMotion.Create(TNeoMapMarkerSpringYAdapter.Create(Self));
FSpringY.Setup(500.0, 35.0, 1.0);

FSquashX := 1.0;
FSquashY := 1.0;

InvalidateControl;
end;

destructor TNeoMapMarkerWidget.Destroy;
begin
if FPulserID <> 0 then TNeoAnimator.CancelAnimation(FPulserID);
if FSpringX <> nil then FSpringX.Stop;
if FSpringY <> nil then FSpringY.Stop;
FSpringX := nil;
FSpringY := nil;
FElevator := nil;
FPaint := nil;
inherited;
end;

function TNeoMapMarkerWidget.GetBadge : TNeoBadge;
begin
if FBadge = Nil then
   begin
   FBadge := TNeoBadge.Create;
   FBadge.PropParent := Self;
   FBadge
      .HorizontalAlign.TrailingEdge
      .VerticalAlign.TrailingEdge
      .MidOnBorder(False)
      .Visible(False);
   end;
Result := FBadge;
end;

procedure TNeoMapMarkerWidget.Resize;
begin
inherited;
if FBadge <> Nil then TBadgeCracker(FBadge).Resize;
InvalidateControl;
end;

procedure TNeoMapMarkerWidget.PaintBackground(const aCanvas: ISkCanvas);
var
  LGlobalScale : Single;
begin
{ Aplicamos a escala da anima��o de eleva��o/pulsar globalmente aqui }
if FPaintingSnapshot then
   LGlobalScale := 1.0
else
   LGlobalScale := FElevator.Position * FPulseScale;

aCanvas.Save;
try
   { Pivot na base do marcador (0.5, 0.96) }
   aCanvas.Concat(TMatrix.CreateTranslation(PropWidth / 2, PropHeight * 0.96));
   aCanvas.Concat(TMatrix.CreateScaling(LGlobalScale, LGlobalScale));
   aCanvas.Concat(TMatrix.CreateTranslation(-(PropWidth / 2), -(PropHeight * 0.96)));

   { Chama a pintura interna protegida }
   PaintInternal(aCanvas);
finally
   aCanvas.Restore;
   end;
end;

procedure TNeoMapMarkerWidget.PaintInternal(const aCanvas: ISkCanvas);
var
  LMatrix : TMatrix;
  LIcon   : ISkPath;
  LVBox   : TRectF;
  LScale  : Single;
  LHeight : Single;
  LShadowAlpha : Single;
  LColors : TArray<TAlphaColor>;
begin
{ Ajuste de escala interna para o canvas 100x125 padr�o dos nossos paths }
LScale := Min(PropWidth / 100, PropHeight / 125);
aCanvas.Scale(LScale, LScale);

{ C�lculo de din�mica baseado na eleva��o (FElevator.Position varia de 1.0 a 1.15) }
if FPaintingSnapshot then
   begin
   LHeight      := 0;
   LShadowAlpha := 0.5;
   end
else
   begin
   LHeight      := (FElevator.Position - 1.0) * 100; // Offset visual de altura
   LShadowAlpha := 0.5 / FElevator.Position;        // Sombra clareia quando sobe (Base 0.5)
   end;

{ 1. Desenho da Sombra Realista (Gradiente Radial) }
aCanvas.Save;
try
   { A sombra expande levemente e fica mais difusa quando o marcador sobe }
   { Escalar a partir do centro (50) para n�o deslocar lateralmente }
   aCanvas.Translate(50, 118);
   aCanvas.Scale(FElevator.Position, 1.0);
   aCanvas.Translate(-50, -118);

   FPaint.Shader := TSkShader.MakeGradientRadial(
      PointF(50, 118), 45,
      [ TNeoColors.WithAlpha(TAlphaColors.Black, LShadowAlpha), TAlphaColors.Null ],
      nil, TSkTileMode.Clamp);
   FPaint.Style  := TSkPaintStyle.Fill;
   aCanvas.DrawOval(RectF(5, 110, 95, 126), FPaint);
finally
   FPaint.Shader := nil;
   aCanvas.Restore;
   end;

{ 2. Desenho do Corpo do Pin com Gradiente e Borda }
aCanvas.Save;
try
   { Aplica a eleva��o visual no eixo Y }
   aCanvas.Translate(0, -LHeight);

   { Squash and Stretch: Ancorado na base do pin (50, 120) }
   aCanvas.Translate(50, 120);
   if FPaintingSnapshot then
      aCanvas.Scale(1.0, 1.0)
   else
      aCanvas.Scale(FSquashX, FSquashY);
   aCanvas.Translate(-50, -120);

   { Gradiente do Pin (Cima para Baixo) }
   LColors := [
      TNeoColors.Blend(TAlphaColors.White, FMarkerColor, 0.15), // Topo mais claro
      FMarkerColor,                                           // Centro
      TNeoColors.Blend(TAlphaColors.Black, FMarkerColor, 0.15)  // Base mais escura
   ];
   FPaint.Shader := TSkShader.MakeGradientLinear(PointF(50, 0), PointF(50, 120), LColors, nil, TSkTileMode.Clamp);
   FPaint.Style  := TSkPaintStyle.Fill;
   aCanvas.DrawPath(TNeoMapMarkerGeometry.PinPath, FPaint);
   FPaint.Shader := nil;

   { Borda de Contraste (Muito importante para mapas de sat�lite) }
   FPaint.Color       := TNeoColors.WithAlpha(TAlphaColors.White, 180);
   FPaint.Style       := TSkPaintStyle.Stroke;
   FPaint.StrokeWidth := 1.5;
   aCanvas.DrawPath(TNeoMapMarkerGeometry.PinPath, FPaint);

   { 3. Desenho do �cone ou Orbe Central }
   if (FMarkerType = TNeoMapMarkerType.Simple) or FFillCenter then
      begin
      { Efeito Glossy no centro se for simples }
      FPaint.Style := TSkPaintStyle.Fill;
      FPaint.Color := FCenterColor;
      aCanvas.DrawCircle(50, 50, 32, FPaint);

      { Reflexo de Vidro }
      FPaint.Color := TNeoColors.WithAlpha(TAlphaColors.White, 100);
      aCanvas.DrawCircle(40, 40, 12, FPaint);
      end;

   if TNeoMapMarkerGeometry.IconPaths.TryGetValue(FMarkerType, LIcon) then
      begin
      FPaint.Color       := FIconFillColor;
      FPaint.Style       := TSkPaintStyle.Fill;
      FPaint.StrokeWidth := FIconStrokeThickness;
      LVBox := TNeoMapMarkerGeometry.GetIconViewBox(FMarkerType);
      aCanvas.Save;
      try
         { Posicionamento do �cone dentro do Pin }
         LMatrix := TMatrix.CreateTranslation(-LVBox.Left, -LVBox.Top);
         LMatrix := LMatrix * TMatrix.CreateScaling(56 / LVBox.Width, 56 / LVBox.Height);
         LMatrix := LMatrix * TMatrix.CreateTranslation(22, 22);
         aCanvas.Concat(LMatrix);
         aCanvas.DrawPath(LIcon, FPaint);
         { Stroke do �cone }
         if (FIconStrokeColor <> TAlphaColors.Null) and (FIconStrokeThickness > 0) then
            begin
            FPaint.Style := TSkPaintStyle.Stroke;
            FPaint.Color := FIconStrokeColor;
            aCanvas.DrawPath(LIcon, FPaint);
            end;
      finally
         aCanvas.Restore;
         end;
      end;
finally
   aCanvas.Restore;
   end;
end;

procedure TNeoMapMarkerWidget.PaintImage(const aCanvas: ISkCanvas);
begin
  FPaintingSnapshot := True;
  try
    inherited PaintImage(aCanvas);
  finally
    FPaintingSnapshot := False;
  end;
end;

procedure TNeoMapMarkerWidget.SetPropX(const aValue: Single);
begin
{ Se o delta for muito grande (> 50px), snapa imediatamente para evitar lag de culling }
if (Abs(aValue - FSpringX.Position) > 50) and (not FUpdatingSpring) then
   begin
   inherited;
   FSpringX.Reset(aValue);
   end
else if (Abs(aValue - FSpringX.Position) > 1) and (not FUpdatingSpring) then
   begin
   FSpringX.AnimateTo(aValue);
   end
else
   begin
   inherited;
   if not FUpdatingSpring then FSpringX.Reset(aValue);
   end;
end;

procedure TNeoMapMarkerWidget.SetPropY(const aValue: Single);
begin
{ Se o delta for muito grande (> 50px), snapa imediatamente para evitar lag de culling }
if (Abs(aValue - FSpringY.Position) > 50) and (not FUpdatingSpring) then
   begin
   inherited;
   FSpringY.Reset(aValue);
   end
else
if (Abs(aValue - FSpringY.Position) > 1) and (not FUpdatingSpring) then
   begin
   FSpringY.AnimateTo(aValue);
   end
else
   begin
   inherited;
   if not FUpdatingSpring then FSpringY.Reset(aValue);
   end;
end;

procedure TNeoMapMarkerWidget.SnapTo(const aX, aY: Single);
begin
if Assigned(FSpringX) then FSpringX.Stop;
if Assigned(FSpringY) then FSpringY.Stop;
FUpdatingSpring := True;
try
   PropX := aX;
   PropY := aY;
finally
   FUpdatingSpring := False;
  end;
if Assigned(FSpringX) then FSpringX.Reset(aX);
if Assigned(FSpringY) then FSpringY.Reset(aY);
end;

procedure TNeoMapMarkerWidget.OnSpringXChanged(const aValue: Single);
begin
FUpdatingSpring := True;
try
   PropX := aValue;
finally
   FUpdatingSpring := False;
   end;
end;

procedure TNeoMapMarkerWidget.OnSpringYChanged(const aValue: Single);
begin
FUpdatingSpring := True;
try
   PropY := aValue;
finally
   FUpdatingSpring := False;
end;
end;

procedure TNeoMapMarkerWidget.UpdateTransform;
begin
InvalidateControl;
end;

function TNeoMapMarkerWidget.MarkerColor(const aValue : TAlphaColor) : TNeoMapMarkerWidget;
begin
Result := Self;
if FMarkerColor <> aValue then
   begin
   FMarkerColor := aValue;
   InvalidateControl;
   end;
end;

function TNeoMapMarkerWidget.ShadowColor(const aValue : TAlphaColor) : TNeoMapMarkerWidget;
begin
Result := Self;
if FShadowColor <> aValue then
   begin
   FShadowColor := aValue;
   InvalidateControl;
   end;
end;

function TNeoMapMarkerWidget.CenterColor(const aValue : TAlphaColor) : TNeoMapMarkerWidget;
begin
Result := Self;
FFillCenter  := aValue <> TAlphaColors.Null;
FCenterColor := aValue;
InvalidateControl;
end;

function TNeoMapMarkerWidget.IconFillColor(const aValue : TAlphaColor) : TNeoMapMarkerWidget;
begin
Result := Self;
if FIconFillColor <> aValue then
   begin
   FIconFillColor := aValue;
   InvalidateControl;
   end;
end;

function TNeoMapMarkerWidget.IconStrokeColor(const aValue : TAlphaColor) : TNeoMapMarkerWidget;
begin
Result := Self;
if FIconStrokeColor <> aValue then
   begin
   FIconStrokeColor := aValue;
   InvalidateControl;
   end;
end;

function TNeoMapMarkerWidget.IconStrokeThickness(const aValue : Single) : TNeoMapMarkerWidget;
begin
Result := Self;
if FIconStrokeThickness <> aValue then
   begin
   FIconStrokeThickness := aValue;
   InvalidateControl;
   end;
end;

function TNeoMapMarkerWidget.IconColor(const aValue : TAlphaColor) : TNeoMapMarkerWidget;
begin
Result := IconFillColor(aValue);
end;

function TNeoMapMarkerWidget.SendMessageOnClick(const aToFrame, aCommand: String; const aPayload: TValue): TNeoMapMarkerWidget;
begin
FToFrame := aToFrame;
FCommand := aCommand;
FPayload := aPayload;
Result   := Self;
end;

function TNeoMapMarkerWidget.PublishMessageOnClick(const aCommand: String; const aPayload: TValue): TNeoMapMarkerWidget;
begin
FToFrame := '';
FCommand := aCommand;
FPayload := aPayload;
Result   := Self;
end;

procedure TNeoMapMarkerWidget.DoClick(const aX, aY: Single);
begin
ExecuteClick;
end;

procedure TNeoMapMarkerWidget.ExecuteClick;
var
  LFrame : INeoFrame;
  LObj   : TObject;
begin
if FIsClicking then Exit;
FIsClicking := True;
try
   if FCommand <> '' then
      begin
      if FToFrame <> '' then
         begin
         { Mensagem Direcionada }
         LObj := PropParent;
         while (LObj <> nil) do
            begin
            if Supports(LObj, INeoFrame, LFrame) then Break;
            if LObj is TNeoCoreControl then LObj := TNeoCoreControl(LObj).Parent
            else LObj := nil;
            end;

         if LFrame <> nil then
            LFrame.SendMessage(FToFrame, FCommand, FPayload);
         end
      else
         begin
         { Broadcast }
         TNeoMessageBus.Current.Publish(FCommand, FPayload);
         end;
      end;

   { Notifica os handlers fluentes de OnClick da base }
   inherited DoClick(0, 0);
finally
   FIsClicking := False;
end;
end;

function TNeoMapMarkerWidget.MarkerSimple : TNeoMapMarkerWidget;
begin
FMarkerType := Simple;
InvalidateControl;
Result := Self;
end;

function TNeoMapMarkerWidget.MarkerAccident : TNeoMapMarkerWidget;
begin
FMarkerType := Accident;
InvalidateControl;
Result := Self;
end;

function TNeoMapMarkerWidget.MarkerFauna : TNeoMapMarkerWidget;
begin
FMarkerType := Fauna;
InvalidateControl;
Result := Self;
end;

function TNeoMapMarkerWidget.MarkerMaintenance : TNeoMapMarkerWidget;
begin
FMarkerType := Maintenance;
InvalidateControl;
Result := Self;
end;

function TNeoMapMarkerWidget.MarkerLandslide : TNeoMapMarkerWidget;
begin
FMarkerType := Landslide;
InvalidateControl;
Result := Self;
end;

function TNeoMapMarkerWidget.MarkerFlood : TNeoMapMarkerWidget;
begin
FMarkerType := Flood;
InvalidateControl;
Result := Self;
end;

function TNeoMapMarkerWidget.MarkerPothole : TNeoMapMarkerWidget;
begin
FMarkerType := Pothole;
InvalidateControl;
Result := Self;
end;

function TNeoMapMarkerWidget.MarkerRoadDefect : TNeoMapMarkerWidget;
begin
FMarkerType := RoadDefect;
InvalidateControl;
Result := Self;
end;

function TNeoMapMarkerWidget.MarkerObjectOnRoad : TNeoMapMarkerWidget;
begin
FMarkerType := ObjectOnRoad;
InvalidateControl;
Result := Self;
end;

function TNeoMapMarkerWidget.MarkerRoadClosed : TNeoMapMarkerWidget;
begin
FMarkerType := RoadClosed;
InvalidateControl;
Result := Self;
end;

function TNeoMapMarkerWidget.MarkerHome : TNeoMapMarkerWidget;
begin
FMarkerType := Home;
InvalidateControl;
Result := Self;
end;

function TNeoMapMarkerWidget.MarkerAudio : TNeoMapMarkerWidget;
begin
FMarkerType := Audio;
InvalidateControl;
Result := Self;
end;

function TNeoMapMarkerWidget.MarkerPhoto : TNeoMapMarkerWidget;
begin
FMarkerType := Photo;
InvalidateControl;
Result := Self;
end;

function TNeoMapMarkerWidget.MarkerVideo : TNeoMapMarkerWidget;
begin
FMarkerType := Video;
InvalidateControl;
Result := Self;
end;

function TNeoMapMarkerWidget.MarkerCustom : TNeoMapMarkerWidget;
begin
FMarkerType := Custom;
InvalidateControl;
Result := Self;
end;

function TNeoMapMarkerWidget.Elevate(const aValue : Boolean) : TNeoMapMarkerWidget;
begin
Result := Self;
FIsElevated := aValue;
if FIsElevated then FElevator.AnimateTo(1.15)
else FElevator.AnimateTo(1.0);
end;

function TNeoMapMarkerWidget.Pulsate(const aValue : Boolean) : TNeoMapMarkerWidget;
begin
Result := Self;
if FIsPulsating = aValue then Exit;
FIsPulsating := aValue;

if FIsPulsating then
   begin
   FPulserID := TNeoAnimator.Setup
      .StartFrom(Single(1.0))
      .FinishAt(Single(0.92))
      .Duration(0.6)
      .Loop(True)
      .Reverse(True)
      .AnimateFloat(
         procedure(aIt : Integer; aVal : Single)
            begin
            FPulseScale := aVal;
            UpdateTransform;
            end)
      .Start;
   end
else
   begin
   if FPulserID <> 0 then TNeoAnimator.CancelAnimation(FPulserID);
   FPulserID   := 0;
   FPulseScale := 1.0;
   UpdateTransform;
   end;
end;

function TNeoMapMarkerWidget.Badge : TNeoMapMarkerWidgetBadgeBuilder;
begin
Result := TNeoMapMarkerWidgetBadgeBuilder.Create(Self, GetBadge);
end;

procedure TNeoMapMarkerWidget.MouseDown(const aButton: TMouseButton; const aShift: TShiftState; const aX, aY: Single);
begin
inherited;
{ Achata o marcador para acumular energia (Squash) }
TNeoAnimator.Setup
   .StartFrom(1.0)
   .FinishAt(0.7)
   .Duration(0.15)
   .AniType.EaseOut
   .Interpolation.Exponential
   .AnimateFloat(procedure(aI: Integer; aProgress: Single)
      begin
      FSquashY := aProgress;
      FSquashX := 2.0 - aProgress; // Estica proporcionalmente
      InvalidateControl;
      end)
   .Start;
end;

procedure TNeoMapMarkerWidget.MouseUp(const aButton: TMouseButton; const aShift: TShiftState; const aX, aY: Single);
begin
inherited;
{ Fase 1: O Pulo Inicial (Dispara para cima) }
TNeoAnimator.Setup
   .StartFrom(1.0)
   .FinishAt(1.35)
   .Duration(0.2)
   .AniType.EaseOut
   .Interpolation.Quadratic
   .AnimateFloat(procedure(aI: Integer; aProgress: Single)
      begin
      FElevator.Reset(aProgress);
      { Recupera a escala X/Y durante o pulo (Manual Lerp: FSquashY + (1.0 - FSquashY) * 0.5) }
      FSquashY := FSquashY + (1.0 - FSquashY) * 0.5; 
      FSquashX := 2.0 - FSquashY;
      InvalidateControl;
      end)
   .OnFinish(procedure
      begin
      { Fase 2: O Quique (Cai e pula como uma bola) }
      TNeoAnimator.Setup
         .StartFrom(FElevator.Position)
         .FinishAt(1.0)
         .Duration(0.6)
         .AniType.EaseOut
         .Interpolation.Bounce
         .AnimateFloat(procedure(aI: Integer; aProgress: Single)
            begin
            FElevator.Reset(aProgress);
            { Pequeno efeito de impacto na escala quando est� perto do ch�o }
            if aProgress < 1.05 then
               begin
               FSquashY := aProgress;
               FSquashX := 2.0 - aProgress;
               end;
            InvalidateControl;
            end)
         .Start;
      end)
   .Start;
end;

procedure TNeoMapMarkerWidget.OnSpringPhysicsChanged(const aValue: Single);
begin
InvalidateControl;
end;

procedure TNeoMapMarkerWidget.OnSpringPhysicsStopped;
begin
InvalidateControl;
end;

initialization
  TNeoMapMarkerGeometry.Initialize;
finalization
  TNeoMapMarkerGeometry.Finalize;
end.
