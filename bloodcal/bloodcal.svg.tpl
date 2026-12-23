<svg xmlns:xlink="http://www.w3.org/1999/xlink" xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">
  <title>BloodCal</title>
  <defs>
    <linearGradient id="cover" x2="1" y2="1">
      <stop stop-color="{{ icon_main }}"/>
      <stop offset="1" stop-color="{{ icon_main_end }}"/>
    </linearGradient>
    <path id="sheet" d="M94 86H418Q464 86 464 132V348L360 452H94Q48 452 48 406V132Q48 86 94 86Z"/>
    <path id="drop" d="M244 206C220 250 166 290 166 337A78 78 0 0 0 322 337C322 290 268 250 244 206Z"/>
  </defs>
  <use xlink:href="#sheet" y="18" fill="{{ icon_shadow }}"/>
  <use xlink:href="#sheet" y="9" fill="{{ icon_edge }}"/>
  <use xlink:href="#sheet" fill="{{ icon_paper }}"/>
  <path d="M48 187V122Q48 76 94 76H418Q464 76 464 122V187Z" fill="{{ icon_shadow }}" transform="translate(0 7)" opacity=".35"/>
  <path d="M48 187V122Q48 76 94 76H418Q464 76 464 122V187Z" fill="url(#cover)"/>
  <g fill="{{ icon_shadow }}">
    <circle cx="149" cy="122" r="32"/><circle cx="363" cy="122" r="32"/>
  </g>
  <g stroke="{{ icon_paper }}" stroke-width="36" stroke-linecap="round">
    <path d="M149 53V119M363 53V119"/>
  </g>
  <use xlink:href="#drop" y="8" fill="{{ icon_shadow }}" opacity=".22"/>
  <use xlink:href="#drop" fill="{{ icon_red }}"/>
  <path d="M202 334Q202 368 235 377" fill="none" stroke="{{ icon_paper }}" stroke-linecap="round" stroke-width="17"/>
  <path d="M360 452V382Q360 348 394 348H464Z" fill="url(#cover)"/>
</svg>
