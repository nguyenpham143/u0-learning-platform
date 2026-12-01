// Look of the whole app, modelled on Udemy, the reference system of Assignment 1 (spec 9.7).
// Purple, ink, the Live badge and the star colour were measured on the Udemy screenshots of the
// report (btl1/report/figures); the greys and the other badges were chosen to sit with them. No Udemy
// logo, font or image is used; the font stays the system font so the demo needs no network.
// Screens 3.2 and 3.3 get this look through ConfigProvider without importing anything.

export const COLORS = {
  purple: '#6d28d2', // primary buttons and links
  purpleDark: '#5022c3', // hover of primary, link text
  purpleTint: '#f2ecfc', // hover of outlined buttons, selected options
  ink: '#16161d', // headings and body text
  muted: '#595c73', // secondary text
  border: '#9194ac', // inputs and outlined chips
  divider: '#d1d2e0', // lines between rows and cards
  surface: '#f7f9fa', // table header, quiet panels
  star: '#c4710d', // rating stars, measured on Udemy course cards (spec 9.7)
};

// Status badges, after the flat badges of Udemy course cards ("Bestseller" is the teal one).
export const STATUS_BADGE = {
  Draft: { background: '#e9eaf2', color: '#303141' },
  'In Review': { background: '#e8dbfb', color: '#4a1fa8' },
  'Needs Fixes': { background: '#fbe4c9', color: '#7a3d00' },
  Live: { background: '#c2e9eb', color: '#1e616e' },
  Unpublished: { background: '#ffffff', color: '#595c73', border: '#9194ac' },
};

export const theme = {
  token: {
    colorPrimary: COLORS.purple,
    colorLink: COLORS.purpleDark,
    colorLinkHover: COLORS.purple,
    // Darker than antd's default red so the Delete button and error text pass 4.5:1 on white.
    colorError: '#cf1322',
    colorTextBase: COLORS.ink,
    colorTextSecondary: COLORS.muted,
    colorBorder: COLORS.border,
    colorBorderSecondary: COLORS.divider,
    colorBgLayout: '#ffffff',
    borderRadius: 8,
    borderRadiusLG: 12,
    controlHeight: 40,
    fontWeightStrong: 700,
  },
  components: {
    Layout: { headerBg: '#ffffff', headerColor: COLORS.ink, headerHeight: 72, headerPadding: '0 24px', bodyBg: '#ffffff' },
    Menu: {
      itemBg: 'transparent',
      horizontalItemSelectedColor: COLORS.purple,
      horizontalItemHoverColor: COLORS.purple,
      itemColor: COLORS.ink,
      activeBarHeight: 2,
    },
    // Udemy pairs a solid purple button with an outlined purple one, both bold and flat.
    Button: {
      fontWeight: 700,
      primaryShadow: 'none',
      defaultShadow: 'none',
      dangerShadow: 'none',
      defaultColor: COLORS.purple,
      defaultBorderColor: COLORS.purple,
      defaultHoverColor: COLORS.purpleDark,
      defaultHoverBorderColor: COLORS.purpleDark,
      defaultHoverBg: COLORS.purpleTint,
      defaultActiveBg: '#e8dbfb',
      defaultActiveColor: COLORS.purpleDark,
      defaultActiveBorderColor: COLORS.purpleDark,
    },
    Select: { optionSelectedBg: COLORS.purpleTint },
    Table: { headerBg: COLORS.surface, headerColor: COLORS.ink, rowHoverBg: COLORS.surface, borderColor: COLORS.divider },
    Modal: { titleFontSize: 22 },
  },
};
