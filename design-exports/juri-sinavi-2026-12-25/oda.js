// Oda ve jüri yer tutucuları. Bilerek tek renkli ve yüzsüz: son görüntü sanılmasın.
const Oda = (() => {
  const duvar = `<rect width="360" height="640" fill="#CFC3CE"/><rect y="392" width="360" height="248" fill="#B7A7B6"/><rect y="388" width="360" height="5" fill="#A895A7"/>`;
  const A = `<svg viewBox="0 0 360 640" preserveAspectRatio="xMidYMid slice" aria-hidden="true">${duvar}
    <g class="govde"><path d="M80 452C80 356 116 326 160 312h40c44 14 80 44 80 140z" fill="#4A3450"/><path d="M158 312l22 46 22-46-8-10h-28z" fill="#EADFE8"/><path d="M158 312l-14 14 30 70 6-38zM202 312l14 14-30 70-6-38z" fill="#3A2741"/>
      <g class="bas"><path d="M180 158c-42 0-56 32-54 68 1 24-4 42-10 54 16 10 34 8 42 2h44c8 6 26 8 42-2-6-12-11-30-10-54 2-36-12-68-54-68z" fill="#5C4460"/><rect x="164" y="262" width="32" height="50" rx="12" fill="#92788F"/><path d="M144 214c0-24 14-38 36-38s36 14 36 38c0 34-14 64-36 64s-36-30-36-64z" fill="#A88EA5"/><path d="M144 216c2-26 12-38 40-40 20 0 32 14 32 38-18-4-32-12-40-24-6 14-18 22-32 26z" fill="#5C4460"/><g fill="none" stroke="#3A2741" stroke-width="3"><circle cx="164" cy="226" r="12"/><circle cx="196" cy="226" r="12"/><path d="M176 225h8"/></g></g></g>
    <path d="M52 446h250l12 16H40z" fill="#7C6479"/><path d="M40 462h274v178H40z" fill="#6A5268"/>
    <path d="M128 448h62l6 11h-74z" fill="#F1E8EF"/><path d="M206 449h44l7 9h-46z" fill="#E2D5E0"/>
    <g class="kol"><path d="M282 452c-8-30-30-34-52-22l-40 14 4 12 88-2z" fill="#4A3450"/><path d="M196 442c-10-2-20 2-22 8 6 6 16 6 24 4z" fill="#A88EA5"/><path d="M178 456l-9-22" stroke="#2A1930" stroke-width="3" stroke-linecap="round"/></g></svg>`;
  const P = `<svg viewBox="0 0 360 640" preserveAspectRatio="xMidYMid slice" aria-hidden="true">${duvar}
    <g class="govde"><path d="M76 460C76 352 114 324 160 310h40c46 14 84 42 84 150z" fill="#7A4A6B"/><path d="M160 310l20 24 20-24-6-8h-28z" fill="#EADFE8"/>
      <g class="bas"><rect x="162" y="258" width="36" height="52" rx="12" fill="#92788F"/><path d="M142 208c0-28 14-44 38-44s38 16 38 44c0 38-14 68-38 68s-38-30-38-68z" fill="#A88EA5"/><path d="M144 230c4 34 18 48 36 48s32-14 36-48c-8 14-20 18-36 18s-28-4-36-18z" fill="#5A4159"/><path d="M138 212c-4-40 16-58 44-58 26 0 44 18 40 58-6-10-8-20-10-28-20 4-44 4-62-2-4 10-8 20-12 30z" fill="#46304A"/></g></g>
    <path d="M118 376h124l10 58H108z" fill="#3A2741"/><path d="M130 384h48v42h-54zM182 384h48l6 42h-54z" fill="#F1E8EF"/>
    <path d="M56 430h262v18H56z" fill="#33213A"/><path d="M64 448h246v192H64z" fill="#241429"/><path d="M64 448h246v6H64z" fill="#4E3A55"/></svg>`;
  const kapi = `<svg viewBox="0 0 390 560" preserveAspectRatio="xMidYMax slice" aria-hidden="true"><rect width="390" height="560" fill="#CFC3CE"/><rect y="498" width="390" height="62" fill="#9C889B"/><rect y="492" width="390" height="8" fill="#A895A7"/>
    <path d="M84 96h222v402H84z" fill="#6A5268"/><path d="M96 108h198v390H96z" fill="#F6EBDD"/><g class="kanat"><path d="M96 108h198v390H96z" fill="#8A6E86"/><path d="M122 136h146v150H122z" fill="#E6DAE4"/><path d="M122 136h146v150z" fill="#F1E8EF"/><path d="M122 314h146v156H122z" fill="#7C6079"/><path d="M150 176h90v62h-90z" fill="#fff"/><text x="195" y="202" text-anchor="middle" font-family="Manrope" font-weight="800" font-size="13" fill="#3A2741">Müzik sınavı</text><text x="195" y="222" text-anchor="middle" font-family="Inter" font-size="12" fill="#5C4460">Sessiz olalım</text><circle cx="276" cy="306" r="8" fill="#EADFE8"/></g>
    <path d="M330 434h60v10h-60zM336 444h7v54h-7zM330 380h60v44h-60z" fill="#7C6479"/></svg>`;
  return { A, P, kapi };
})();
