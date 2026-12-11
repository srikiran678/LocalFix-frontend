import { useEffect, useRef, useState } from "react";
import L from "leaflet";
import "leaflet/dist/leaflet.css";

type Screen =
  | "welcome"
  | "role"
  | "login"
  | "location"
  | "home"
  | "services"
  | "technicians"
  | "map"
  | "technician"
  | "booking"
  | "confirmed"
  | "bookings"
  | "review"
  | "safety"
  | "notifications"
  | "profile"
  | "profile-detail"
  | "tech-register"
  | "verification"
  | "tech-dashboard"
  | "requests"
  | "jobs";

type IconName =
  | "arrow"
  | "back"
  | "bell"
  | "bolt"
  | "briefcase"
  | "calendar"
  | "camera"
  | "check"
  | "chevron"
  | "clock"
  | "close"
  | "filter"
  | "home"
  | "location"
  | "mail"
  | "menu"
  | "phone"
  | "search"
  | "shield"
  | "star"
  | "tools"
  | "user"
  | "whatsapp";

const paths: Record<IconName, React.ReactNode> = {
  home: <><path d="m3 10 9-7 9 7" /><path d="M5 9v11h14V9M9 20v-6h6v6" /></>,
  search: <><circle cx="11" cy="11" r="7" /><path d="m20 20-4-4" /></>,
  calendar: <><rect x="3" y="5" width="18" height="16" rx="2" /><path d="M16 3v4M8 3v4M3 10h18" /></>,
  bell: <><path d="M18 8a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9" /><path d="M10 21h4" /></>,
  user: <><circle cx="12" cy="8" r="4" /><path d="M4 21a8 8 0 0 1 16 0" /></>,
  location: <><path d="M20 10c0 5-8 11-8 11S4 15 4 10a8 8 0 1 1 16 0Z" /><circle cx="12" cy="10" r="2.5" /></>,
  chevron: <path d="m9 18 6-6-6-6" />,
  arrow: <path d="M5 12h14m-5-5 5 5-5 5" />,
  back: <path d="m15 18-6-6 6-6" />,
  star: <path d="m12 2.5 3 6.1 6.7 1-4.8 4.7 1.1 6.7-6-3.2L6 21l1.1-6.7-4.8-4.7 6.7-1Z" />,
  shield: <><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10Z" /><path d="m9 12 2 2 4-4" /></>,
  clock: <><circle cx="12" cy="12" r="9" /><path d="M12 7v5l3 2" /></>,
  filter: <path d="M4 6h16M7 12h10M10 18h4" />,
  phone: <path d="M8 3H5a2 2 0 0 0-2 2c0 9 7 16 16 16a2 2 0 0 0 2-2v-3l-4-1-2 3c-4-2-7-5-9-9l3-2Z" />,
  whatsapp: <><path d="M5 19l-2 3 4-1a9 9 0 1 0-2-2Z" /><path d="M9 8c1 4 3 6 7 7" /></>,
  camera: <><path d="M4 7h4l2-3h4l2 3h4v13H4Z" /><circle cx="12" cy="13" r="4" /></>,
  check: <path d="m5 12 4 4L19 6" />,
  close: <path d="m6 6 12 12M18 6 6 18" />,
  tools: <><path d="m14 7 3-3 3 3-3 3M4 20l9-9" /><path d="m5 4 15 15M8 7 5 4 3 6l3 3" /></>,
  bolt: <path d="m13 2-8 12h7l-1 8 8-12h-7Z" />,
  briefcase: <><rect x="3" y="7" width="18" height="13" rx="2" /><path d="M9 7V4h6v3M3 12h18" /></>,
  mail: <><rect x="3" y="5" width="18" height="14" rx="2" /><path d="m3 7 9 6 9-6" /></>,
  menu: <path d="M4 7h16M4 12h16M4 17h16" />,
};

function Icon({ name, size = 22, className = "" }: { name: IconName; size?: number; className?: string }) {
  return <svg className={className} width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">{paths[name]}</svg>;
}

const categories = [
  { name: "Electrician", icon: "⚡", tone: "bg-amber-50 text-amber-700" },
  { name: "Plumber", icon: "◉", tone: "bg-blue-50 text-blue-700" },
  { name: "AC Repair", icon: "❄", tone: "bg-cyan-50 text-cyan-700" },
  { name: "Carpenter", icon: "⌁", tone: "bg-orange-50 text-orange-700" },
  { name: "Painter", icon: "◒", tone: "bg-violet-50 text-violet-700" },
  { name: "Appliances", icon: "▣", tone: "bg-rose-50 text-rose-700" },
  { name: "RO Service", icon: "◇", tone: "bg-sky-50 text-sky-700" },
  { name: "Cleaning", icon: "✦", tone: "bg-emerald-50 text-emerald-700" },
  { name: "Mechanic", icon: "◈", tone: "bg-slate-100 text-slate-700" },
  { name: "Other", icon: "•••", tone: "bg-teal-50 text-teal-700" },
];

const techs = [
  { name: "Ravi Kumar", job: "Electrician", exp: "8 years", rating: "4.9", reviews: "124", distance: "1.2 km", price: "₹299", photo: "RK", available: true },
  { name: "Suresh Babu", job: "Electrician", exp: "6 years", rating: "4.8", reviews: "89", distance: "2.4 km", price: "₹249", photo: "SB", available: true },
  { name: "Imran Shaikh", job: "Electrician", exp: "11 years", rating: "4.7", reviews: "156", distance: "3.1 km", price: "On inspection", photo: "IS", available: false },
];

function Logo({ compact = false }: { compact?: boolean }) {
  if (!compact) {
    return <img src="/assets/localfix-lockup.svg" alt="LocalFix" className="h-28 w-36 rounded-2xl object-contain" />;
  }
  return <div className="flex items-center gap-2.5"><img src="/assets/localfix-icon.svg" alt="" className="h-10 w-9 rounded-xl object-cover" /><span className="text-xl font-bold tracking-tight text-slate-900">LocalFix</span></div>;
}

function SplashLoader() {
  return <div className="flex h-full flex-col items-center justify-center bg-[#efebdb] px-8 text-center">
    <div className="brand-pulse relative"><span className="brand-ring" /><img src="/assets/localfix-logo.svg" alt="LocalFix" className="relative h-44 w-44 rounded-[32px] object-contain" /></div>
    <p className="mt-5 text-[11px] font-semibold uppercase tracking-[.2em] text-slate-500">Reliable help, close to home</p>
    <div className="mt-10 flex items-center gap-1.5" aria-label="Loading"><span className="loading-dot" /><span className="loading-dot delay-1" /><span className="loading-dot delay-2" /></div>
  </div>;
}

function LoadingOverlay() {
  return <div className="loading-overlay" aria-live="polite" aria-label="Loading">
    <div className="rounded-2xl bg-white p-4 shadow-xl"><img src="/assets/localfix-icon.svg" alt="" className="h-10 w-9 rounded-xl" /></div>
    <span className="mt-3 text-xs font-semibold text-slate-600">Finding the best match…</span>
  </div>;
}

function StatusBar() {
  return <div className="status-bar flex h-7 shrink-0 items-center justify-between px-6 text-[11px] font-semibold text-slate-700"><span>9:41</span><div className="flex items-center gap-1.5"><span className="h-2 w-3 rounded-[2px] border border-current" /><span className="h-2.5 w-3.5 rounded-[2px] bg-current" /></div></div>;
}

function Header({ title, back, right }: { title: string; back?: () => void; right?: React.ReactNode }) {
  return <header className="flex h-14 shrink-0 items-center gap-2.5 border-b border-slate-100 bg-white px-4">{back ? <button onClick={back} className="tap -ml-1 shrink-0" aria-label="Go back"><Icon name="back" /></button> : <Logo compact />}{back && title && <img src="/assets/localfix-icon.svg" alt="" className="h-7 w-6 shrink-0 rounded-md object-cover" />}{title ? <h1 className="min-w-0 flex-1 truncate text-lg font-bold text-slate-900">{title}</h1> : <div className="min-w-0 flex-1"><Logo compact /></div>}{right}</header>;
}

function Button({ children, onClick, variant = "primary", icon, disabled = false }: { children: React.ReactNode; onClick?: () => void; variant?: "primary" | "outline" | "soft" | "danger"; icon?: IconName; disabled?: boolean }) {
  const styles = { primary: "bg-teal-700 text-white shadow-sm shadow-teal-900/20 hover:bg-teal-800", outline: "border border-slate-200 bg-white text-slate-800 hover:bg-slate-50", soft: "bg-teal-50 text-teal-800 hover:bg-teal-100", danger: "bg-red-50 text-red-700 hover:bg-red-100" };
  return <button disabled={disabled} onClick={onClick} className={`flex min-h-12 w-full items-center justify-center gap-2 rounded-[14px] px-5 text-[15px] font-semibold transition active:scale-[.99] disabled:opacity-50 ${styles[variant]}`}>{icon && <Icon name={icon} size={19} />}{children}</button>;
}

function BottomNav({ active, tech, go }: { active: string; tech?: boolean; go: (s: Screen) => void }) {
  const customerItems: [string, IconName, Screen][] = [["Home", "home", "home"], ["Services", "search", "services"], ["Bookings", "calendar", "bookings"], ["Alerts", "bell", "notifications"], ["Profile", "user", "profile"]];
  const techItems: [string, IconName, Screen][] = [["Dashboard", "home", "tech-dashboard"], ["Requests", "bell", "requests"], ["My Jobs", "briefcase", "jobs"], ["Alerts", "mail", "notifications"], ["Profile", "user", "profile"]];
  return <nav className="nav-shadow grid h-[72px] shrink-0 grid-cols-5 bg-white px-1 pb-2">{(tech ? techItems : customerItems).map(([label, icon, screen]) => <button key={label} onClick={() => go(screen)} className={`relative flex flex-col items-center justify-center gap-1 text-[10px] font-semibold ${active === screen ? "text-teal-700" : "text-slate-400"}`}><span className={`rounded-xl px-3 py-1 ${active === screen ? "bg-teal-50" : ""}`}><Icon name={icon} size={20} /></span>{label}{label === "Requests" && <i className="absolute right-[27%] top-2.5 h-2 w-2 rounded-full bg-red-500 ring-2 ring-white" />}</button>)}</nav>;
}

function Welcome({ go }: { go: (s: Screen) => void }) {
  const [slide, setSlide] = useState(0);
  const data = [
    { title: "Trusted help, right nearby.", body: "Discover skilled local professionals, carefully reviewed for quality.", art: "nearby" },
    { title: "Book in a few simple taps.", body: "Tell us what you need, choose a time and stay updated throughout.", art: "book" },
    { title: "Get it done with confidence.", body: "Clear communication, real ratings and support when you need it.", art: "done" },
  ];
  return <div className="flex h-full flex-col bg-[#F8FAFC] px-6 pb-8">
    <div className="flex h-16 items-center justify-between"><Logo compact /><button onClick={() => go("role")} className="text-sm font-semibold text-slate-500">Skip</button></div>
    <div className="flex flex-1 flex-col justify-center">
      <div className="relative mx-auto mb-10 grid aspect-square w-[86%] place-items-center overflow-hidden rounded-[38px] bg-teal-50">
        <div className="absolute -right-10 -top-10 h-40 w-40 rounded-full border-[28px] border-white/50" />
        <div className="relative grid h-40 w-40 place-items-center rounded-full bg-white shadow-xl shadow-teal-900/10">
          {slide === 0 && <div className="grid h-36 w-40 place-items-center rounded-[28px] bg-[#efebdb] shadow-lg"><Logo /></div>}
          {slide === 1 && <div className="w-28 rounded-2xl bg-white p-3 shadow-lg"><div className="mb-3 h-3 w-16 rounded bg-teal-100" /><div className="mb-2 h-2 w-full rounded bg-slate-100" /><div className="mb-4 h-2 w-3/4 rounded bg-slate-100" /><div className="h-8 rounded-lg bg-teal-700" /></div>}
          {slide === 2 && <div className="grid h-24 w-24 place-items-center rounded-full bg-teal-700 text-white shadow-xl"><Icon name="check" size={48} /></div>}
        </div>
      </div>
      <p className="mb-3 text-center text-[28px] font-bold leading-[1.15] tracking-tight text-slate-900">{data[slide].title}</p>
      <p className="mx-auto max-w-[310px] text-center text-[15px] leading-6 text-slate-500">{data[slide].body}</p>
    </div>
    <div className="mb-7 flex justify-center gap-2">{data.map((_, i) => <span key={i} className={`h-2 rounded-full transition-all ${i === slide ? "w-7 bg-teal-700" : "w-2 bg-slate-200"}`} />)}</div>
    <Button onClick={() => slide < 2 ? setSlide(slide + 1) : go("role")}>{slide < 2 ? "Continue" : "Get started"} <Icon name="arrow" size={18} /></Button>
  </div>;
}

function Role({ go, setRole }: { go: (s: Screen) => void; setRole: (r: "customer" | "tech") => void }) {
  return <div className="flex h-full flex-col bg-white px-5 pb-7"><div className="pt-7"><Logo compact /></div><div className="mt-12"><p className="eyebrow">LET’S GET STARTED</p><h1 className="mt-2 text-[30px] font-bold leading-tight tracking-tight text-slate-900">How will you use<br />LocalFix?</h1><p className="mt-3 text-[15px] leading-6 text-slate-500">Choose your role. You can change this later from your profile.</p></div>
    <div className="mt-8 space-y-4">
      <button onClick={() => { setRole("customer"); go("login"); }} className="role-card group"><span className="role-icon"><Icon name="user" size={28} /></span><span className="flex-1 text-left"><b>Continue as Customer</b><small>Find, compare and book trusted local professionals.</small></span><Icon name="chevron" className="text-slate-300 group-hover:text-teal-700" /></button>
      <button onClick={() => { setRole("tech"); go("tech-register"); }} className="role-card group"><span className="role-icon"><Icon name="tools" size={28} /></span><span className="flex-1 text-left"><b>Join as Technician</b><small>Grow your business and manage service requests.</small></span><Icon name="chevron" className="text-slate-300 group-hover:text-teal-700" /></button>
    </div>
    <div className="mt-auto rounded-2xl bg-slate-50 p-4 text-center text-xs leading-5 text-slate-500"><Icon name="shield" size={17} className="mr-1 inline text-teal-700" /> Your information is private and protected.</div>
  </div>;
}

function Login({ go }: { go: (s: Screen) => void }) {
  const [otp, setOtp] = useState(false);
  const [phone, setPhone] = useState("98765 43210");
  const [code, setCode] = useState(["", "", "", ""]);
  const otpRefs = useRef<Array<HTMLInputElement | null>>([]);
  const phoneValid = phone.replace(/\D/g, "").length === 10;
  const otpValid = code.every((digit) => /^\d$/.test(digit));
  const updateOtp = (index: number, value: string) => {
    const digits = value.replace(/\D/g, "");
    if (!digits) {
      const next = [...code];
      next[index] = "";
      setCode(next);
      return;
    }
    const next = [...code];
    digits.slice(0, 4 - index).split("").forEach((digit, offset) => {
      next[index + offset] = digit;
    });
    setCode(next);
    const nextIndex = Math.min(index + digits.length, 3);
    otpRefs.current[nextIndex]?.focus();
    otpRefs.current[nextIndex]?.select();
  };
  const pasteOtp = (value: string) => {
    const digits = value.replace(/\D/g, "").slice(0, 4);
    if (!digits) return;
    const next = ["", "", "", ""];
    digits.split("").forEach((digit, index) => {
      next[index] = digit;
    });
    setCode(next);
    const finalIndex = Math.min(digits.length, 4) - 1;
    otpRefs.current[finalIndex]?.focus();
  };
  return <div className="h-full bg-white"><Header title="" back={() => go("role")} /><div className="px-5 pt-6"><p className="eyebrow">WELCOME TO LOCALFIX</p><h1 className="mt-2 text-[28px] font-bold text-slate-900">{otp ? "Verify your number" : "Sign in to continue"}</h1><p className="mt-2 text-sm leading-6 text-slate-500">{otp ? "Enter the 4-digit code sent to +91 98765 43210" : "We'll send a one-time code to your phone."}</p>
    {!otp ? <><label className="field-label">Phone number</label><div className="field"><span className="border-r border-slate-200 pr-3 font-semibold">+91</span><input aria-label="Phone number" inputMode="tel" autoComplete="tel-national" maxLength={12} value={phone} onChange={(e) => setPhone(e.target.value.replace(/[^\d ]/g, ""))} /></div>{!phoneValid && <p className="mt-2 text-xs text-red-600">Enter a valid 10-digit mobile number.</p>}<div className="mt-5"><Button disabled={!phoneValid} onClick={() => setOtp(true)}>Send OTP</Button></div><div className="divider"><span>or continue with</span></div><Button variant="outline"><span className="text-lg font-bold text-blue-600">G</span> Google</Button></> :
    <><div className="my-8 flex justify-between gap-3" onPaste={(e) => { e.preventDefault(); pasteOtp(e.clipboardData.getData("text")); }}>{code.map((n, i) => <input key={i} ref={(element) => { otpRefs.current[i] = element; }} aria-label={`OTP digit ${i + 1}`} inputMode="numeric" autoComplete={i === 0 ? "one-time-code" : "off"} maxLength={i === 0 ? 4 : 1} className="h-14 w-full rounded-xl border border-slate-200 bg-slate-50 text-center text-xl font-bold outline-none focus:border-teal-700 focus:bg-white" value={n} onFocus={(e) => e.currentTarget.select()} onChange={(e) => updateOtp(i, e.target.value)} onKeyDown={(e) => { if (e.key === "Backspace" && !code[i] && i > 0) { otpRefs.current[i - 1]?.focus(); } if (e.key === "ArrowLeft" && i > 0) otpRefs.current[i - 1]?.focus(); if (e.key === "ArrowRight" && i < 3) otpRefs.current[i + 1]?.focus(); }} />)}</div><Button disabled={!otpValid} onClick={() => go("location")}>Verify & continue</Button><p className="mt-3 text-center text-[11px] leading-5 text-slate-400">For this prototype, enter any four digits. Production verification must happen on the server.</p><button className="mt-3 w-full text-center text-sm font-semibold text-teal-700">Resend code in 00:24</button></>}
    <p className="mt-8 text-center text-xs leading-5 text-slate-400">By continuing, you agree to LocalFix's <u>Terms of Service</u> and <u>Privacy Policy</u>.</p></div></div>;
}

function Location({ go }: { go: (s: Screen) => void }) {
  return <div className="h-full bg-white"><Header title="Set your location" back={() => go("login")} /><div className="px-5 pt-6"><div className="mx-auto mb-7 grid h-28 w-28 place-items-center rounded-full bg-teal-50 text-teal-700"><Icon name="location" size={48} /></div><h2 className="text-center text-2xl font-bold text-slate-900">Services near you</h2><p className="mx-auto mt-2 max-w-xs text-center text-sm leading-6 text-slate-500">Allow location access to find technicians available in your area. We never share your exact location publicly.</p><div className="mt-7"><Button onClick={() => go("home")} icon="location">Use my current location</Button></div><div className="divider"><span>or select manually</span></div><div className="field"><Icon name="search" size={19} className="text-slate-400" /><input aria-label="Search city or area" placeholder="Search city or area" /></div><button onClick={() => go("home")} className="mt-4 flex w-full items-center gap-3 rounded-xl border border-slate-200 p-4 text-left"><span className="grid h-10 w-10 place-items-center rounded-full bg-teal-50 text-teal-700"><Icon name="location" size={20} /></span><span className="flex-1"><b className="block text-sm text-slate-900">Nellore, Andhra Pradesh</b><small className="text-xs text-slate-500">Magunta Layout, 524003</small></span><Icon name="chevron" className="text-slate-300" /></button></div></div>;
}

function SearchBar({ onClick, placeholder = "What service do you need?" }: { onClick?: () => void; placeholder?: string }) {
  return <button onClick={onClick} className="flex h-12 w-full items-center gap-3 rounded-2xl border border-slate-200 bg-white px-4 text-left text-sm text-slate-400 shadow-sm shadow-slate-200/40"><Icon name="search" size={19} /><span className="flex-1">{placeholder}</span></button>;
}

function Home({ go }: { go: (s: Screen) => void }) {
  return <div className="flex h-full flex-col bg-[#F8FAFC]"><div className="flex-1 overflow-y-auto">
    <div className="rounded-b-[28px] bg-white px-5 pb-5"><div className="flex items-center justify-between pt-3"><Logo compact /><button onClick={() => go("notifications")} className="tap relative"><Icon name="bell" /><span className="absolute right-2 top-2 h-2 w-2 rounded-full bg-red-500 ring-2 ring-white" /></button></div><div className="mt-4"><p className="text-xs text-slate-500">Good morning,</p><h1 className="text-xl font-bold text-slate-900">Ananya <span className="text-lg">👋</span></h1></div><button className="mb-4 mt-2 flex items-center gap-1.5 text-xs font-semibold text-teal-700"><Icon name="location" size={15} /> Magunta Layout, Nellore <Icon name="chevron" size={14} /></button><SearchBar onClick={() => go("services")} /></div>
    <main className="px-5 pb-7 pt-6"><SectionTitle title="What do you need?" action="See all" onClick={() => go("services")} /><div className="mt-4 grid grid-cols-5 gap-x-2 gap-y-5">{categories.slice(0, 10).map((c) => <button key={c.name} onClick={() => go("technicians")} className="flex min-w-0 flex-col items-center gap-2"><span className={`grid h-12 w-12 place-items-center rounded-2xl text-lg font-bold ${c.tone}`}>{c.icon}</span><span className="text-center text-[10px] font-medium leading-tight text-slate-600">{c.name}</span></button>)}</div>
      <button onClick={() => go("map")} className="relative mt-7 w-full overflow-hidden rounded-[20px] bg-teal-800 p-5 text-left text-white shadow-lg shadow-teal-900/10"><div className="relative z-10 w-3/4"><span className="rounded-full bg-white/15 px-2.5 py-1 text-[10px] font-semibold">LIVE NEARBY</span><h3 className="mt-3 text-lg font-bold">Scan for professionals near you</h3><p className="mt-1 text-xs leading-5 text-teal-100">Explore available technicians across Nellore.</p></div><div className="absolute -bottom-8 -right-5 h-32 w-32 rounded-full bg-teal-600" /><Icon name="location" size={48} className="absolute bottom-5 right-5 text-white/90" /></button>
      <SectionTitle title="Top professionals nearby" action="View all" onClick={() => go("technicians")} className="mt-7" /><div className="mt-4 flex gap-3 overflow-x-auto pb-2">{techs.slice(0, 2).map((t) => <button key={t.name} onClick={() => go("technician")} className="min-w-[250px] rounded-2xl border border-slate-100 bg-white p-4 text-left shadow-sm"><div className="flex gap-3"><Avatar initials={t.photo} /><div><b className="block text-sm text-slate-900">{t.name}</b><span className="text-xs text-slate-500">{t.job} · {t.exp}</span><Rating value={t.rating} /></div></div><div className="mt-3 flex items-center justify-between border-t border-slate-100 pt-3 text-xs"><span className="font-medium text-green-600">● Available today</span><span className="text-slate-500">{t.distance}</span></div></button>)}</div>
      <SectionTitle title="Recent booking" action="Track" onClick={() => go("bookings")} className="mt-6" /><div className="mt-4 rounded-2xl bg-white p-4 shadow-sm"><div className="flex items-center gap-3"><span className="grid h-11 w-11 place-items-center rounded-xl bg-amber-50 text-amber-700"><Icon name="bolt" /></span><div className="flex-1"><b className="block text-sm">Switchboard repair</b><span className="text-xs text-slate-500">Tomorrow, 10:30 AM</span></div><Badge text="Accepted" tone="green" /></div></div>
    </main></div><BottomNav active="home" go={go} /></div>;
}

function SectionTitle({ title, action, onClick, className = "" }: { title: string; action?: string; onClick?: () => void; className?: string }) {
  return <div className={`flex items-center justify-between ${className}`}><h2 className="text-[17px] font-bold text-slate-900">{title}</h2>{action && <button onClick={onClick} className="text-xs font-semibold text-teal-700">{action}</button>}</div>;
}
function Avatar({ initials, large = false }: { initials: string; large?: boolean }) { return <span className={`grid shrink-0 place-items-center rounded-2xl bg-gradient-to-br from-teal-100 to-cyan-50 font-bold text-teal-800 ${large ? "h-24 w-24 text-2xl" : "h-12 w-12 text-sm"}`}>{initials}</span>; }
function Rating({ value }: { value: string }) { return <span className="mt-1 flex items-center gap-1 text-xs font-semibold text-slate-700"><Icon name="star" size={13} className="fill-amber-400 stroke-amber-400" /> {value}</span>; }
function Badge({ text, tone = "teal" }: { text: string; tone?: "teal" | "green" | "amber" | "red" | "slate" }) {
  const tones = { teal: "bg-teal-50 text-teal-700", green: "bg-green-50 text-green-700", amber: "bg-amber-50 text-amber-700", red: "bg-red-50 text-red-700", slate: "bg-slate-100 text-slate-600" };
  return <span className={`rounded-full px-2.5 py-1 text-[10px] font-bold ${tones[tone]}`}>{text}</span>;
}

function Services({ go }: { go: (s: Screen) => void }) {
  return <div className="flex h-full flex-col bg-[#F8FAFC]"><Header title="All services" right={<button className="tap"><Icon name="filter" /></button>} /><div className="flex-1 overflow-y-auto px-5 py-4"><SearchBar placeholder="Search services" /><p className="mb-3 mt-6 text-xs font-bold uppercase tracking-wider text-slate-400">10 services in Nellore</p><div className="grid grid-cols-2 gap-3">{categories.map((c, i) => <button key={c.name} onClick={() => go("technicians")} className="relative rounded-2xl border border-slate-100 bg-white p-4 text-left shadow-sm"><span className={`mb-4 grid h-12 w-12 place-items-center rounded-2xl text-lg font-bold ${c.tone}`}>{c.icon}</span><b className="block text-sm text-slate-900">{c.name}</b><span className="mt-1 block text-[11px] text-slate-500">{i % 3 + 12} professionals nearby</span>{i < 3 && <span className="absolute right-3 top-3 rounded-full bg-amber-50 px-2 py-1 text-[9px] font-bold text-amber-700">POPULAR</span>}</button>)}</div></div><BottomNav active="services" go={go} /></div>;
}

function Technicians({ go }: { go: (s: Screen) => void }) {
  return <div className="h-full bg-[#F8FAFC]"><Header title="Electricians" back={() => go("home")} right={<button onClick={() => go("map")} className="flex items-center gap-1.5 rounded-xl bg-teal-50 px-3 py-2 text-xs font-bold text-teal-700"><Icon name="location" size={16} /> Map</button>} /><div className="px-4 py-4"><SearchBar placeholder="Search by name or service" /><div className="no-scrollbar my-4 flex gap-2 overflow-x-auto"><button className="chip active">Available now</button><button className="chip">Within 3 km</button><button className="chip">Top rated</button><button className="chip">Price</button></div><div className="mb-3 flex items-center justify-between"><span className="text-xs text-slate-500">18 professionals found</span><button className="text-xs font-semibold text-teal-700">Sort: Recommended⌄</button></div><div className="space-y-3">{techs.map((t) => <button key={t.name} onClick={() => go("technician")} className="w-full rounded-2xl border border-slate-100 bg-white p-4 text-left shadow-sm"><div className="flex gap-3"><div className="relative"><Avatar initials={t.photo} /><span className={`absolute -bottom-0.5 -right-0.5 h-3.5 w-3.5 rounded-full border-2 border-white ${t.available ? "bg-green-500" : "bg-slate-300"}`} /></div><div className="min-w-0 flex-1"><div className="flex items-center gap-1.5"><b className="truncate text-sm">{t.name}</b><Icon name="shield" size={15} className="text-teal-700" /></div><span className="text-xs text-slate-500">{t.job} · {t.exp}</span><div className="mt-2 flex items-center gap-3 text-[11px]"><span className="flex items-center gap-1 font-semibold"><Icon name="star" size={12} className="fill-amber-400 stroke-amber-400" /> {t.rating} <i className="font-normal not-italic text-slate-400">({t.reviews})</i></span><span className="text-slate-500">{t.distance}</span></div></div><Icon name="chevron" size={18} className="text-slate-300" /></div><div className="mt-3 flex items-center justify-between border-t border-slate-100 pt-3"><span className={`text-xs font-medium ${t.available ? "text-green-600" : "text-slate-400"}`}>{t.available ? "Available today" : "Next available tomorrow"}</span><span className="text-xs text-slate-500">Starts at <b className="text-slate-900">{t.price}</b></span></div></button>)}</div></div></div>;
}

function TechnicianSkeleton() {
  return <div className="space-y-3 px-4 py-4">{[1, 2, 3].map((item) => <div key={item} className="rounded-2xl bg-white p-4 shadow-sm"><div className="flex gap-3"><span className="skeleton h-12 w-12 shrink-0 rounded-2xl" /><div className="flex-1 space-y-2"><span className="skeleton block h-3 w-28 rounded" /><span className="skeleton block h-2.5 w-36 rounded" /><span className="skeleton block h-2.5 w-20 rounded" /></div></div><span className="skeleton mt-4 block h-9 w-full rounded-xl" /></div>)}</div>;
}

const mapTechnicians = [
  { name: "Ravi Kumar", job: "Electrician", rating: "4.9", distance: "1.2 km", initials: "RK", lat: 14.4426, lng: 79.9865, available: true },
  { name: "Suresh Babu", job: "Electrician", rating: "4.8", distance: "2.4 km", initials: "SB", lat: 14.4512, lng: 79.9778, available: true },
  { name: "M. Lakshmi", job: "AC Repair", rating: "4.9", distance: "2.8 km", initials: "ML", lat: 14.4321, lng: 79.9965, available: true },
  { name: "Imran Shaikh", job: "Plumber", rating: "4.7", distance: "3.1 km", initials: "IS", lat: 14.4607, lng: 79.9842, available: false },
  { name: "Venkatesh N.", job: "Mechanic", rating: "4.8", distance: "4.2 km", initials: "VN", lat: 14.4384, lng: 80.0041, available: true },
];

function PreciseNelloreMap({ technicians, selected, zoom, userLocation, onSelect }: { technicians: typeof mapTechnicians; selected: number; zoom: number; userLocation: [number, number]; onSelect: (index: number) => void }) {
  const containerRef = useRef<HTMLDivElement>(null);
  const mapRef = useRef<L.Map | null>(null);
  const markersRef = useRef<L.LayerGroup | null>(null);
  const locationMarkerRef = useRef<L.Marker | null>(null);

  useEffect(() => {
    if (!containerRef.current || mapRef.current) return;
    const map = L.map(containerRef.current, {
      center: userLocation,
      zoom,
      zoomControl: false,
      attributionControl: false,
      minZoom: 11,
      maxZoom: 18,
      dragging: true,
      touchZoom: true,
      doubleClickZoom: true,
      scrollWheelZoom: true,
      keyboard: true,
      bounceAtZoomLimits: false,
    });
    const mapTilerKey = import.meta.env.VITE_MAPTILER_API_KEY?.trim();
    const tiles = mapTilerKey
      ? L.tileLayer(`https://api.maptiler.com/maps/streets-v2-light/{z}/{x}/{y}.png?key=${encodeURIComponent(mapTilerKey)}`, {
          maxZoom: 20,
          attribution: "© MapTiler © OpenStreetMap contributors",
        })
      : L.tileLayer("https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png", {
          subdomains: "abcd",
          maxZoom: 20,
          attribution: "© OpenStreetMap contributors © CARTO",
        });
    tiles.addTo(map);
    markersRef.current = L.layerGroup().addTo(map);
    mapRef.current = map;
    window.setTimeout(() => map.invalidateSize(), 0);
    return () => {
      map.remove();
      mapRef.current = null;
    };
  }, []);

  useEffect(() => {
    mapRef.current?.setZoom(zoom);
  }, [zoom]);

  useEffect(() => {
    const map = mapRef.current;
    if (!map) return;
    locationMarkerRef.current?.remove();
    const customerIcon = L.divIcon({
      className: "customer-map-marker",
      html: "<div><span>YOU</span></div>",
      iconSize: [44, 44],
      iconAnchor: [22, 22],
    });
    locationMarkerRef.current = L.marker(userLocation, { icon: customerIcon, keyboard: true, title: "Your customer location", zIndexOffset: 1000 }).addTo(map).bindTooltip("Your location", { direction: "top", offset: [0, -22] });
    map.panTo(userLocation, { animate: true, duration: 0.5 });
  }, [userLocation]);

  useEffect(() => {
    const layer = markersRef.current;
    if (!layer) return;
    layer.clearLayers();
    technicians.forEach((tech, index) => {
      const isSelected = index === selected;
      const icon = L.divIcon({
        className: "technician-map-marker",
        html: `<div class="${isSelected ? "selected" : ""}"><span>${tech.initials}</span><i class="${tech.available ? "online" : ""}"></i></div>`,
        iconSize: [isSelected ? 52 : 44, isSelected ? 52 : 44],
        iconAnchor: [isSelected ? 26 : 22, isSelected ? 52 : 44],
      });
      L.marker([tech.lat, tech.lng], { icon, keyboard: true, title: `${tech.name}, ${tech.job}` }).on("click", () => onSelect(index)).addTo(layer);
    });
  }, [technicians, selected, onSelect]);

  return <div ref={containerRef} className="absolute inset-0 z-0" aria-label="Interactive map of nearby technicians in Nellore" />;
}

function MapDiscovery({ go }: { go: (s: Screen) => void }) {
  const [zoom, setZoom] = useState(14);
  const [service, setService] = useState("All");
  const [selected, setSelected] = useState(0);
  const [scanning, setScanning] = useState(true);
  const [userLocation, setUserLocation] = useState<[number, number]>([14.4378, 79.985]);
  const [locationState, setLocationState] = useState<"idle" | "locating" | "denied">("idle");
  const filtered = mapTechnicians
    .filter((t) => service === "All" || t.job === service)
    .filter((tech, index, list) => list.findIndex((item) => item.lat === tech.lat && item.lng === tech.lng) === index);
  const active = filtered[selected] || filtered[0];
  const locateUser = () => {
    if (!navigator.geolocation) {
      setLocationState("denied");
      return;
    }
    setLocationState("locating");
    navigator.geolocation.getCurrentPosition(
      ({ coords }) => {
        setUserLocation([coords.latitude, coords.longitude]);
        setZoom(16);
        setLocationState("idle");
      },
      () => setLocationState("denied"),
      { enableHighAccuracy: true, timeout: 8000, maximumAge: 30000 },
    );
  };
  const selectService = (value: string) => {
    setService(value);
    setSelected(0);
    setScanning(true);
    window.setTimeout(() => setScanning(false), 1400);
  };
  return <div className="relative h-full overflow-hidden bg-[#dce9df]">
    <div className="absolute inset-0 overflow-hidden bg-[#f4f7f6]"><PreciseNelloreMap technicians={filtered} selected={selected} zoom={zoom} userLocation={userLocation} onSelect={(index) => { setSelected(index); setScanning(false); }} /></div>
    <div className="absolute left-0 right-0 top-0 z-30 px-4 pt-3">
      <div className="flex items-center gap-3"><button onClick={() => go("technicians")} className="tap shrink-0 bg-white shadow-lg"><Icon name="back" /></button><div className="flex h-12 flex-1 items-center gap-2 rounded-2xl bg-white px-3 shadow-lg"><img src="/assets/localfix-icon.svg" alt="LocalFix" className="h-7 w-6 rounded-md object-cover" /><input className="w-full bg-transparent text-sm outline-none" placeholder="Search technicians in Nellore" /><button onClick={() => setScanning(true)} className="text-teal-700"><Icon name="filter" size={19} /></button></div></div>
      <div className="no-scrollbar mt-3 flex gap-2 overflow-x-auto pb-1">{["All", "Electrician", "Plumber", "AC Repair", "Mechanic"].map((x) => <button key={x} onClick={() => selectService(x)} className={`whitespace-nowrap rounded-full px-4 py-2 text-xs font-bold shadow-md ${service === x ? "bg-teal-700 text-white" : "bg-white text-slate-700"}`}>{x}</button>)}</div>
      {locationState === "denied" && <p className="mx-auto mt-2 w-fit rounded-full bg-white px-3 py-1.5 text-[10px] font-semibold text-slate-600 shadow">Location unavailable · showing Magunta Layout</p>}
    </div>
    <div className="absolute left-4 top-[31%] z-30 rounded-xl bg-white/95 p-2.5 shadow-lg backdrop-blur-sm"><div className="flex items-center gap-2 text-[9px] font-semibold text-slate-600"><span className="grid h-5 w-5 place-items-center rounded-full border-2 border-white bg-blue-600 text-[6px] font-bold text-white shadow">YOU</span>Customer</div><div className="mt-2 flex items-center gap-2 text-[9px] font-semibold text-slate-600"><span className="grid h-5 w-5 rotate-[-45deg] place-items-center rounded-[50%_50%_50%_20%] border-2 border-teal-700 bg-white"><i className="rotate-45 text-[7px] not-italic font-bold text-teal-700">RK</i></span>Technician</div></div>
    <div className="absolute right-4 top-[38%] z-30 overflow-hidden rounded-xl bg-white shadow-lg"><button onClick={() => setZoom(Math.min(18, zoom + 1))} className="grid h-11 w-11 place-items-center border-b border-slate-100 text-xl font-semibold" aria-label="Zoom in">+</button><button onClick={() => setZoom(Math.max(11, zoom - 1))} className="grid h-11 w-11 place-items-center border-b border-slate-100 text-xl font-semibold" aria-label="Zoom out">−</button><button onClick={locateUser} className={`grid h-11 w-11 place-items-center text-blue-600 ${locationState === "locating" ? "animate-pulse" : ""}`} aria-label="Use my precise location"><Icon name="location" size={19} /></button></div>
    <button onClick={() => { setScanning(true); window.setTimeout(() => setScanning(false), 1800); }} className="map-scan-button absolute bottom-[204px] left-1/2 z-30 flex -translate-x-1/2 items-center gap-2 rounded-full bg-teal-700 px-4 py-2.5 text-xs font-bold text-white shadow-lg shadow-teal-900/20"><span className={scanning ? "animate-spin" : ""}><Icon name="location" size={16} /></span>{scanning ? "Scanning Nellore…" : `Scan this area · ${filtered.length} found`}</button>
    <div className="map-sheet absolute bottom-0 left-0 right-0 z-30 rounded-t-[28px] bg-white px-5 pb-5 pt-3 shadow-[0_-10px_40px_rgba(15,23,42,.16)]">
      <div className="mx-auto mb-4 h-1 w-10 rounded-full bg-slate-200" />
      {active ? <><div className="flex items-center gap-3"><div className="relative"><Avatar initials={active.initials} /><span className={`absolute -bottom-0.5 -right-0.5 h-3.5 w-3.5 rounded-full border-2 border-white ${active.available ? "bg-green-500" : "bg-slate-400"}`} /></div><div className="min-w-0 flex-1"><div className="flex items-center gap-1.5"><b className="truncate text-sm">{active.name}</b><Icon name="shield" size={14} className="text-teal-700" /></div><p className="text-xs text-slate-500">{active.job} · {active.distance} away</p><span className="mt-1 flex items-center gap-1 text-[11px] font-bold"><Icon name="star" size={12} className="fill-amber-400 stroke-amber-400" /> {active.rating} <i className={`ml-2 font-medium not-italic ${active.available ? "text-green-600" : "text-slate-400"}`}>{active.available ? "Available now" : "Unavailable"}</i></span></div><button onClick={() => go("technician")} className="grid h-10 w-10 place-items-center rounded-xl bg-teal-50 text-teal-700"><Icon name="chevron" /></button></div><div className="mt-4 grid grid-cols-[1fr_1.4fr] gap-3"><Button variant="outline" icon="phone">Call</Button><Button onClick={() => go("technician")}>View profile</Button></div></> : <Empty title="No professionals found" body="Try another service or scan a wider area." />}
      <p className="mt-3 text-center text-[8px] text-slate-400">{import.meta.env.VITE_MAPTILER_API_KEY ? "Map © MapTiler · © OpenStreetMap contributors" : "Map © OpenStreetMap contributors · © CARTO"}</p>
    </div>
  </div>;
}

function Technician({ go }: { go: (s: Screen) => void }) {
  const [saved, setSaved] = useState(false);
  return <div className="flex h-full flex-col bg-[#F8FAFC]"><div className="flex-1 overflow-y-auto"><Header title="Professional profile" back={() => go("technicians")} right={<button onClick={() => setSaved(!saved)} className={`tap text-lg font-bold ${saved ? "bg-rose-50 text-rose-600" : ""}`} aria-label={saved ? "Remove from saved" : "Save professional"}>{saved ? "♥" : "♡"}</button>} /><div className="bg-white px-5 pb-5 pt-6"><div className="flex gap-4"><div className="relative"><Avatar initials="RK" large /><span className="absolute -bottom-1 -right-1 grid h-7 w-7 place-items-center rounded-full bg-teal-700 text-white ring-4 ring-white"><Icon name="check" size={15} /></span></div><div className="pt-1"><h1 className="text-xl font-bold text-slate-900">Ravi Kumar</h1><p className="text-sm text-slate-500">Electrician · 8 years</p><div className="mt-2 flex items-center gap-2"><Rating value="4.9" /><span className="mt-1 text-xs text-slate-400">124 reviews</span></div><Badge text="LocalFix approved" tone="teal" /></div></div><div className="mt-5 grid grid-cols-3 divide-x divide-slate-100 rounded-2xl bg-slate-50 py-3 text-center"><Stat value="342" label="Jobs done" /><Stat value="1.2 km" label="Distance" /><Stat value="98%" label="On time" /></div></div>
    <div className="space-y-3 px-5 py-5"><InfoCard title="About"><p className="text-sm leading-6 text-slate-600">Residential electrician specialising in wiring, switchboards, fans and appliance installation across Nellore.</p></InfoCard><InfoCard title="Services offered"><div className="flex flex-wrap gap-2">{["Wiring repair", "Fan installation", "Switchboards", "Inverter service"].map(x => <span className="chip" key={x}>{x}</span>)}</div></InfoCard><InfoCard title="Availability & pricing"><div className="flex items-center justify-between text-sm"><span className="text-green-600">● Available today</span><b>From ₹299</b></div><p className="mt-2 text-xs text-slate-500">Final estimate shared after inspection.</p></InfoCard><InfoCard title="Recent work"><div className="grid grid-cols-3 gap-2">{[1,2,3].map(i => <div key={i} className={`aspect-square rounded-xl ${i === 1 ? "bg-amber-100" : i === 2 ? "bg-slate-200" : "bg-teal-100"} grid place-items-center text-slate-500`}><Icon name="tools" /></div>)}</div></InfoCard><InfoCard title="Customer reviews"><div className="flex justify-between"><div><b className="text-sm">K. Priya</b><Rating value="5.0" /></div><span className="text-[10px] text-slate-400">2 days ago</span></div><p className="mt-2 text-xs leading-5 text-slate-600">Quick, professional and explained the repair clearly.</p></InfoCard></div></div>
    <div className="grid grid-cols-[1fr_1.4fr] gap-3 border-t border-slate-100 bg-white p-4 pb-5"><Button variant="outline" icon="phone">Call</Button><Button onClick={() => go("booking")} icon="calendar">Book service</Button></div></div>;
}
function Stat({ value, label }: { value: string; label: string }) { return <div><b className="block text-sm text-slate-900">{value}</b><span className="text-[10px] text-slate-500">{label}</span></div>; }
function InfoCard({ title, children }: { title: string; children: React.ReactNode }) { return <section className="rounded-2xl bg-white p-4 shadow-sm"><h2 className="mb-3 text-[15px] font-bold text-slate-900">{title}</h2>{children}</section>; }

function Booking({ go }: { go: (s: Screen) => void }) {
  const [step, setStep] = useState(1);
  const labels = ["Service", "Details", "Schedule", "Review"];
  return <div className="flex h-full flex-col bg-[#F8FAFC]"><Header title="Book a service" back={() => step > 1 ? setStep(step - 1) : go("technician")} /><div className="bg-white px-5 py-4"><div className="flex items-center">{labels.map((x, i) => <div key={x} className="flex flex-1 items-center last:flex-none"><div className="flex flex-col items-center gap-1"><span className={`grid h-7 w-7 place-items-center rounded-full text-xs font-bold ${i + 1 <= step ? "bg-teal-700 text-white" : "bg-slate-100 text-slate-400"}`}>{i + 1 < step ? <Icon name="check" size={14} /> : i + 1}</span><span className={`text-[9px] ${i + 1 <= step ? "text-teal-700" : "text-slate-400"}`}>{x}</span></div>{i < 3 && <span className={`mb-4 h-0.5 flex-1 ${i + 1 < step ? "bg-teal-700" : "bg-slate-100"}`} />}</div>)}</div></div>
    <div className="flex-1 overflow-y-auto px-5 py-6">
      {step === 1 && <><h2 className="form-title">What can we help with?</h2><p className="form-sub">Choose the service you need from Ravi.</p><div className="mt-6 space-y-3">{["Switchboard repair", "Fan installation / repair", "Home wiring issue", "Appliance installation"].map((x, i) => <label key={x} className={`flex cursor-pointer items-center gap-3 rounded-2xl border p-4 ${i === 0 ? "border-teal-700 bg-teal-50/50" : "border-slate-200 bg-white"}`}><input type="radio" name="service" defaultChecked={i === 0} className="accent-teal-700" /><span className="text-sm font-medium">{x}</span></label>)}</div></>}
      {step === 2 && <><h2 className="form-title">Tell us what happened</h2><p className="form-sub">A little detail helps Ravi arrive prepared.</p><label className="field-label">Describe the issue</label><textarea className="min-h-32 w-full resize-none rounded-2xl border border-slate-200 bg-white p-4 text-sm outline-none focus:border-teal-700" defaultValue="The main switchboard is making a buzzing sound and one switch feels warm." /><label className="field-label">Add photos <span className="font-normal text-slate-400">(optional)</span></label><button className="grid h-24 w-24 place-items-center rounded-2xl border border-dashed border-slate-300 bg-white text-slate-400"><span className="flex flex-col items-center gap-1 text-[10px]"><Icon name="camera" />Add photo</span></button></>}
      {step === 3 && <><h2 className="form-title">Choose a convenient time</h2><p className="form-sub">Ravi will confirm or suggest another slot.</p><label className="field-label">Service location</label><div className="rounded-2xl border border-slate-200 bg-white p-4"><b className="text-sm">Home</b><p className="mt-1 text-xs leading-5 text-slate-500">22/4, Magunta Layout, Nellore 524003</p></div><label className="field-label">Preferred date</label><div className="grid grid-cols-3 gap-2">{["Today\n12 Jun", "Tomorrow\n13 Jun", "Friday\n14 Jun"].map((x,i) => <button key={x} className={`whitespace-pre-line rounded-xl border py-3 text-xs leading-5 ${i===1 ? "border-teal-700 bg-teal-50 font-semibold text-teal-800" : "border-slate-200 bg-white text-slate-500"}`}>{x}</button>)}</div><label className="field-label">Preferred time</label><div className="grid grid-cols-3 gap-2">{["9:00 AM","10:30 AM","12:00 PM","2:30 PM","4:00 PM","6:00 PM"].map((x,i) => <button key={x} className={`rounded-xl border py-3 text-xs ${i===1 ? "border-teal-700 bg-teal-50 font-semibold text-teal-800" : "border-slate-200 bg-white"}`}>{x}</button>)}</div></>}
      {step === 4 && <><h2 className="form-title">Review your request</h2><p className="form-sub">Check the details before sending it to Ravi.</p><div className="mt-6 rounded-2xl bg-white p-4 shadow-sm"><div className="flex items-center gap-3 border-b border-slate-100 pb-4"><Avatar initials="RK" /><div><b className="text-sm">Ravi Kumar</b><p className="text-xs text-slate-500">Electrician · 4.9 ★</p></div></div><ReviewRow label="Service" value="Switchboard repair" /><ReviewRow label="When" value="Tomorrow, 10:30 AM" /><ReviewRow label="Address" value="Magunta Layout, Nellore" /><ReviewRow label="Visit estimate" value="Starts at ₹299" /></div><div className="mt-4 rounded-2xl bg-blue-50 p-4 text-xs leading-5 text-blue-800"><b>Good to know</b><br />This sends a booking request. You won't be charged until you agree on the final estimate.</div></>}
    </div><div className="border-t border-slate-100 bg-white p-4 pb-5"><Button onClick={() => step < 4 ? setStep(step + 1) : go("confirmed")}>{step < 4 ? "Continue" : "Submit booking request"}</Button></div></div>;
}
function ReviewRow({ label, value }: { label: string; value: string }) { return <div className="flex justify-between gap-4 border-b border-slate-100 py-3 last:border-0 last:pb-0"><span className="text-xs text-slate-500">{label}</span><b className="text-right text-xs text-slate-800">{value}</b></div>; }

function Confirmed({ go }: { go: (s: Screen) => void }) {
  return <div className="flex h-full flex-col bg-white px-5 pb-7 pt-6 text-center"><div className="flex justify-center"><Logo compact /></div><div className="mx-auto mt-8 grid h-24 w-24 place-items-center rounded-full bg-green-50 text-green-600"><div className="grid h-16 w-16 place-items-center rounded-full bg-green-100"><Icon name="check" size={38} /></div></div><h1 className="mt-7 text-[26px] font-bold text-slate-900">Request sent!</h1><p className="mx-auto mt-3 max-w-xs text-sm leading-6 text-slate-500">Ravi has received your booking request. We'll notify you when he responds.</p><div className="mt-8 rounded-2xl bg-slate-50 p-4 text-left"><div className="flex justify-between"><span className="text-xs text-slate-500">Booking ID</span><b className="text-xs">#LF-2406128</b></div><div className="mt-4 flex items-center gap-3"><span className="grid h-10 w-10 place-items-center rounded-xl bg-amber-50 text-amber-700"><Icon name="bolt" size={19} /></span><div><b className="block text-sm">Switchboard repair</b><span className="text-xs text-slate-500">Tomorrow · 10:30 AM</span></div></div></div><div className="mt-auto space-y-3"><Button onClick={() => go("bookings")}>Track booking</Button><Button variant="outline" onClick={() => go("home")}>Back to home</Button></div></div>;
}

function Bookings({ go }: { go: (s: Screen) => void }) {
  const [tab, setTab] = useState("Upcoming");
  return <div className="flex h-full flex-col bg-[#F8FAFC]"><Header title="My bookings" /><div className="no-scrollbar flex gap-5 overflow-x-auto border-b border-slate-100 bg-white px-5">{["Upcoming","In progress","Completed","Cancelled"].map(x => <button key={x} onClick={() => setTab(x)} className={`whitespace-nowrap border-b-2 py-3 text-xs font-semibold ${tab === x ? "border-teal-700 text-teal-700" : "border-transparent text-slate-400"}`}>{x}</button>)}</div><div className="flex-1 overflow-y-auto px-5 py-5">{tab === "Cancelled" ? <Empty title="No cancelled bookings" body="That's a good thing. Any cancelled requests will appear here." /> : <div className="rounded-2xl bg-white p-4 shadow-sm"><div className="flex items-start justify-between"><div className="flex gap-3"><span className="grid h-11 w-11 place-items-center rounded-xl bg-amber-50 text-amber-700"><Icon name="bolt" /></span><div><b className="block text-sm">Switchboard repair</b><span className="text-xs text-slate-500">Booking #LF-2406128</span></div></div><Badge text={tab === "Completed" ? "Completed" : tab === "In progress" ? "In progress" : "Accepted"} tone={tab === "Completed" ? "slate" : "green"} /></div><div className="my-4 border-t border-slate-100" /><p className="flex items-center gap-2 text-xs text-slate-600"><Icon name="calendar" size={16} /> Tomorrow, 13 June · 10:30 AM</p><p className="mt-2 flex items-center gap-2 text-xs text-slate-600"><Icon name="user" size={16} /> Ravi Kumar · Electrician</p>{tab === "Completed" ? <div className="mt-4"><Button variant="soft" onClick={() => go("review")}>Rate your experience</Button></div> : <div className="mt-4 grid grid-cols-2 gap-3"><Button variant="outline" onClick={() => go("technician")}>View details</Button><Button icon="phone">Contact</Button></div>}</div>}</div><BottomNav active="bookings" go={go} /></div>;
}

function ReviewScreen({ go }: { go: (s: Screen) => void }) {
  const [rating, setRating] = useState(0);
  const [submitted, setSubmitted] = useState(false);
  if (submitted) return <div className="flex h-full flex-col items-center justify-center bg-white px-6 text-center"><div className="mb-8"><Logo compact /></div><span className="grid h-20 w-20 place-items-center rounded-full bg-green-50 text-green-600"><Icon name="check" size={38} /></span><h1 className="mt-6 text-2xl font-bold">Thanks for your feedback</h1><p className="mt-2 text-sm leading-6 text-slate-500">Your review helps neighbors choose with confidence.</p><div className="mt-8 w-full"><Button onClick={() => go("bookings")}>Back to bookings</Button></div></div>;
  return <div className="flex h-full flex-col bg-[#F8FAFC]"><Header title="Rate your service" back={() => go("bookings")} /><div className="flex-1 overflow-y-auto px-5 py-6"><div className="flex flex-col items-center rounded-2xl bg-white p-5 shadow-sm"><Avatar initials="RK" large /><h2 className="mt-3 font-bold">Ravi Kumar</h2><p className="text-xs text-slate-500">Switchboard repair · Completed</p><div className="mt-5 flex gap-2">{[1,2,3,4,5].map((star) => <button key={star} onClick={() => setRating(star)} aria-label={`${star} stars`} className={`text-3xl ${star <= rating ? "text-amber-400" : "text-slate-200"}`}>★</button>)}</div><p className="mt-2 text-xs text-slate-500">{rating ? ["","Poor","Fair","Good","Very good","Excellent"][rating] : "Tap to rate"}</p></div><label className="field-label">What went well?</label><div className="flex flex-wrap gap-2">{["Quality work","On time","Good communication","Fair pricing"].map((x) => <button key={x} className="chip focus:border-teal-700 focus:bg-teal-50">{x}</button>)}</div><label className="field-label">Write a review <span className="font-normal text-slate-400">(optional)</span></label><textarea maxLength={500} className="min-h-28 w-full rounded-2xl border border-slate-200 bg-white p-4 text-sm outline-none focus:border-teal-700" placeholder="Share details without including private information." /></div><div className="border-t border-slate-100 bg-white p-4"><Button disabled={rating === 0} onClick={() => setSubmitted(true)}>Submit review</Button></div></div>;
}

function SafetyCenter({ go }: { go: (s: Screen) => void }) {
  const [shareLocation, setShareLocation] = useState(false);
  return <div className="flex h-full flex-col bg-[#F8FAFC]"><Header title="Safety & privacy" back={() => go("profile")} /><div className="flex-1 overflow-y-auto px-5 py-5"><div className="rounded-2xl bg-teal-800 p-5 text-white"><Icon name="shield" size={30} /><h2 className="mt-3 text-lg font-bold">Your safety comes first</h2><p className="mt-2 text-xs leading-5 text-teal-100">Control what you share and get help during an active booking.</p></div><SectionTitle title="During a service" className="mt-6" /><div className="mt-3 overflow-hidden rounded-2xl bg-white shadow-sm"><button className="flex min-h-16 w-full items-center gap-3 border-b border-slate-100 px-4 text-left"><span className="grid h-9 w-9 place-items-center rounded-xl bg-red-50 text-red-600"><Icon name="phone" size={18} /></span><span className="flex-1"><b className="block text-sm">Emergency assistance</b><small className="text-xs text-slate-500">Call 112 or contact LocalFix support</small></span><Icon name="chevron" size={17} /></button><div className="flex min-h-16 items-center gap-3 px-4"><span className="grid h-9 w-9 place-items-center rounded-xl bg-blue-50 text-blue-600"><Icon name="location" size={18} /></span><span className="flex-1"><b className="block text-sm">Share live booking status</b><small className="text-xs text-slate-500">Off by default; you stay in control</small></span><button role="switch" aria-checked={shareLocation} onClick={() => setShareLocation(!shareLocation)} className={`relative h-7 w-12 rounded-full ${shareLocation ? "bg-teal-700" : "bg-slate-200"}`}><span className={`absolute top-1 h-5 w-5 rounded-full bg-white shadow transition ${shareLocation ? "left-6" : "left-1"}`} /></button></div></div><SectionTitle title="Privacy controls" className="mt-6" /><div className="mt-3 rounded-2xl bg-white p-4 shadow-sm"><p className="text-xs leading-5 text-slate-600">Technicians only see the service address after accepting your request. Identity documents and precise home addresses are never public.</p><div className="my-4 border-t border-slate-100" /><button className="flex w-full items-center text-sm font-semibold text-teal-700">Review permissions <Icon name="chevron" size={17} className="ml-auto" /></button></div><div className="mt-4 rounded-2xl border border-amber-100 bg-amber-50 p-4 text-xs leading-5 text-amber-900"><b>Report a concern</b><br />Use booking support to report unsafe behavior, pricing disputes, or an identity mismatch.</div></div></div>;
}
function Empty({ title, body }: { title: string; body: string }) { return <div className="flex h-72 flex-col items-center justify-center text-center"><span className="mb-4 grid h-16 w-16 place-items-center rounded-full bg-slate-100 text-slate-400"><Icon name="calendar" size={28} /></span><b className="text-sm">{title}</b><p className="mt-2 max-w-xs text-xs leading-5 text-slate-500">{body}</p></div>; }

function Notifications({ go, tech }: { go: (s: Screen) => void; tech: boolean }) {
  const items = tech ? [["New booking request","Ananya needs a switchboard repair tomorrow.","2 min","teal"],["Verification approved","Your profile is now visible to customers.","Yesterday","green"],["New 5-star review","Priya rated your AC repair service.","Mon","amber"]] : [["Booking accepted","Ravi accepted your request for tomorrow at 10:30 AM.","2 min","green"],["Technician on the way","Suresh is heading to your location.","Yesterday","teal"],["Share your feedback","How was your appliance repair with Manoj?","Mon","amber"]];
  return <div className="flex h-full flex-col bg-[#F8FAFC]"><Header title="Notifications" right={<button className="text-xs font-semibold text-teal-700">Mark all read</button>} /><div className="flex-1 overflow-y-auto p-5"><p className="mb-3 text-xs font-bold uppercase tracking-wider text-slate-400">Recent</p><div className="space-y-3">{items.map(([a,b,c,d]) => <button key={a} className="flex w-full gap-3 rounded-2xl bg-white p-4 text-left shadow-sm"><span className={`grid h-10 w-10 shrink-0 place-items-center rounded-full ${d === "green" ? "bg-green-50 text-green-600" : d === "amber" ? "bg-amber-50 text-amber-600" : "bg-teal-50 text-teal-700"}`}><Icon name={d === "green" ? "check" : d === "amber" ? "star" : "bell"} size={19} /></span><span className="flex-1"><b className="block text-sm">{a}</b><small className="mt-1 block text-xs leading-5 text-slate-500">{b}</small><i className="mt-2 block text-[10px] not-italic text-slate-400">{c}</i></span><span className="mt-1 h-2 w-2 rounded-full bg-teal-600" /></button>)}</div></div><BottomNav active="notifications" tech={tech} go={go} /></div>;
}

function Profile({ go, tech, setRole, openDetail }: { go: (s: Screen) => void; tech: boolean; setRole: (r: "customer" | "tech") => void; openDetail: (section: string) => void }) {
  const menu = tech ? ["Edit professional profile","Availability & service areas","Verification documents","Safety center","Help & support","Privacy & security"] : ["Saved professionals","Saved addresses","My reviews","Payment methods","Notification preferences","Safety center","Help & support","Privacy & security"];
  return <div className="flex h-full flex-col bg-[#F8FAFC]"><Header title="Profile" /><div className="flex-1 overflow-y-auto"><div className="bg-white px-5 py-5"><div className="flex items-center gap-4"><Avatar initials={tech ? "RK" : "AN"} large /><div><h2 className="text-lg font-bold">{tech ? "Ravi Kumar" : "Ananya Reddy"}</h2><p className="text-xs text-slate-500">+91 ••••• 43210</p>{tech && <div className="mt-2"><Badge text="LocalFix approved" /></div>}</div></div></div><div className="mt-3 bg-white px-5">{menu.map((x,i) => <button key={x} onClick={() => x === "Safety center" ? go("safety") : openDetail(x)} className="flex min-h-14 w-full items-center border-b border-slate-100 text-left last:border-0"><span className="grid h-8 w-8 place-items-center rounded-lg bg-slate-50 text-slate-500"><Icon name={x === "Safety center" ? "shield" : i === 0 ? "user" : i === 1 ? "location" : "menu"} size={17} /></span><span className="ml-3 flex-1 text-sm font-medium">{x}</span><Icon name="chevron" size={17} className="text-slate-300" /></button>)}</div><button onClick={() => { setRole("customer"); go("role"); }} className="mx-5 mt-4 flex h-12 w-[calc(100%-40px)] items-center justify-center rounded-xl bg-red-50 text-sm font-semibold text-red-600">Log out</button><p className="mt-5 text-center text-[10px] text-slate-400">LocalFix v1.0.0</p></div><BottomNav active="profile" tech={tech} go={go} /></div>;
}

function ToggleRow({ title, body, initial = true }: { title: string; body: string; initial?: boolean }) {
  const [enabled, setEnabled] = useState(initial);
  return <div className="flex min-h-16 items-center gap-3 border-b border-slate-100 py-3 last:border-0"><span className="flex-1"><b className="block text-sm">{title}</b><small className="mt-1 block text-xs leading-4 text-slate-500">{body}</small></span><button role="switch" aria-checked={enabled} onClick={() => setEnabled(!enabled)} className={`relative h-7 w-12 shrink-0 rounded-full transition ${enabled ? "bg-teal-700" : "bg-slate-200"}`}><span className={`absolute top-1 h-5 w-5 rounded-full bg-white shadow transition ${enabled ? "left-6" : "left-1"}`} /></button></div>;
}

function ProfileDetail({ section, tech, go }: { section: string; tech: boolean; go: (s: Screen) => void }) {
  const [editing, setEditing] = useState(false);
  const [saved, setSaved] = useState(false);
  const [addresses, setAddresses] = useState([
    { label: "Home", address: "22/4, Magunta Layout, Nellore 524003" },
    { label: "Parents' home", address: "Ramalingapuram, Nellore 524003" },
  ]);
  const [upi, setUpi] = useState("");
  const [message, setMessage] = useState("");
  const notify = (text: string) => {
    setMessage(text);
    window.setTimeout(() => setMessage(""), 1800);
  };
  const addAddress = () => {
    setAddresses([...addresses, { label: "Work", address: "Mini Bypass Road, Nellore 524004" }]);
    setEditing(false);
    notify("Address saved");
  };
  return <div className="flex h-full flex-col bg-[#F8FAFC]"><Header title={section} back={() => go("profile")} /><div className="relative flex-1 overflow-y-auto px-5 py-5">
    {message && <div className="sticky top-0 z-20 mb-3 rounded-xl bg-slate-900 px-4 py-3 text-center text-xs font-semibold text-white shadow-lg">{message}</div>}
    {section === "Saved professionals" && <><p className="mb-4 text-xs text-slate-500">Professionals you save appear here for faster booking.</p><button onClick={() => go("technician")} className="w-full rounded-2xl bg-white p-4 text-left shadow-sm"><div className="flex items-center gap-3"><Avatar initials="RK" /><span className="flex-1"><b className="block text-sm">Ravi Kumar</b><small className="text-xs text-slate-500">Electrician · 4.9 ★ · 1.2 km</small></span><span className="text-lg text-rose-500">♥</span></div><div className="mt-3 border-t border-slate-100 pt-3 text-xs font-semibold text-teal-700">View profile and book again</div></button></>}
    {section === "Saved addresses" && <><div className="space-y-3">{addresses.map((item, index) => <div key={`${item.label}-${index}`} className="rounded-2xl bg-white p-4 shadow-sm"><div className="flex gap-3"><span className="grid h-9 w-9 shrink-0 place-items-center rounded-xl bg-teal-50 text-teal-700"><Icon name="location" size={18} /></span><span className="flex-1"><b className="block text-sm">{item.label}</b><small className="mt-1 block text-xs leading-5 text-slate-500">{item.address}</small></span><button onClick={() => notify(`${item.label} selected`)} className="text-xs font-semibold text-teal-700">Use</button></div></div>)}</div>{editing ? <div className="mt-4 rounded-2xl bg-white p-4 shadow-sm"><Input label="Address label" value="Work" /><Input label="Full address" value="Mini Bypass Road, Nellore 524004" /><Button onClick={addAddress}>Save address</Button></div> : <div className="mt-4"><Button variant="outline" onClick={() => setEditing(true)}>+ Add new address</Button></div>}</>}
    {section === "My reviews" && <><div className="rounded-2xl bg-white p-4 shadow-sm"><div className="flex items-center gap-3"><Avatar initials="RK" /><span className="flex-1"><b className="block text-sm">Ravi Kumar</b><small className="text-xs text-slate-500">Switchboard repair · 12 June</small></span><Badge text="COMPLETED" tone="green" /></div><div className="mt-3 flex text-amber-400">★★★★★</div><p className="mt-2 text-xs leading-5 text-slate-600">Quick, professional, and explained the repair clearly.</p><button onClick={() => go("review")} className="mt-3 text-xs font-semibold text-teal-700">Edit review</button></div></>}
    {section === "Payment methods" && <><div className="rounded-2xl bg-white p-4 shadow-sm"><div className="flex items-center gap-3"><span className="grid h-10 w-10 place-items-center rounded-xl bg-blue-50 text-blue-600 font-bold">₹</span><span className="flex-1"><b className="block text-sm">Pay after service</b><small className="text-xs text-slate-500">Cash or UPI directly to the professional</small></span><Badge text="DEFAULT" /></div></div><div className="mt-4 rounded-2xl bg-white p-4 shadow-sm"><label className="field-label !mt-0">Add UPI ID</label><div className="field"><input value={upi} onChange={(e) => setUpi(e.target.value.replace(/[^a-zA-Z0-9@._-]/g, ""))} placeholder="name@bank" aria-label="UPI ID" /></div><div className="mt-3"><Button disabled={!upi.includes("@")} onClick={() => { setSaved(true); notify("UPI ID saved"); }}>Save UPI ID</Button></div>{saved && <p className="mt-2 text-center text-xs text-green-600">Payment method saved securely.</p>}</div></>}
    {section === "Notification preferences" && <div className="rounded-2xl bg-white px-4 shadow-sm"><ToggleRow title="Booking updates" body="Requests, acceptance, arrival and completion" /><ToggleRow title="Messages and calls" body="Communication from your matched professional" /><ToggleRow title="Offers and tips" body="Helpful service reminders and local offers" initial={false} /><ToggleRow title="Account and security" body="Important sign-in and privacy alerts" /></div>}
    {section === "Help & support" && <><div className="grid grid-cols-2 gap-3">{[["phone","Call support"],["mail","Message us"]].map(([icon,label]) => <button key={label} onClick={() => notify(`${label} opened`)} className="rounded-2xl bg-white p-5 text-center text-xs font-semibold shadow-sm"><span className="mx-auto mb-3 grid h-10 w-10 place-items-center rounded-xl bg-teal-50 text-teal-700"><Icon name={icon as IconName} size={19} /></span>{label}</button>)}</div><SectionTitle title="Frequently asked questions" className="mt-6" /><div className="mt-3 overflow-hidden rounded-2xl bg-white px-4 shadow-sm">{["How do bookings work?","How are professionals approved?","How do I cancel a booking?","How do I report an issue?"].map((q) => <button key={q} onClick={() => notify("Help article opened")} className="flex min-h-14 w-full items-center border-b border-slate-100 text-left text-sm font-medium last:border-0">{q}<Icon name="chevron" size={17} className="ml-auto text-slate-300" /></button>)}</div></>}
    {section === "Privacy & security" && <><div className="rounded-2xl bg-white px-4 shadow-sm"><ToggleRow title="Location access" body="Used only to show nearby services" /><ToggleRow title="Profile visibility" body={tech ? "Show approved profile to customers" : "Share your name only after booking"} /><ToggleRow title="Personalized suggestions" body="Use booking history for relevant services" initial={false} /></div><div className="mt-4 space-y-3"><Button variant="outline" onClick={() => notify("Privacy report requested")}>Download my data</Button><Button variant="danger" onClick={() => notify("Account deletion requires confirmation")}>Request account deletion</Button></div></>}
    {section === "Edit professional profile" && <><div className="rounded-2xl bg-white p-4 shadow-sm"><Input label="Professional name" value="Ravi Kumar" /><Input label="Primary service" value="Electrician" /><Input label="Experience" value="8 years" /><label className="field-label">Service description</label><textarea className="min-h-24 w-full rounded-xl border border-slate-200 p-3 text-sm" defaultValue="Residential electrician serving Nellore homes and small businesses." /><div className="mt-4"><Button onClick={() => notify("Profile changes saved")}>Save changes</Button></div></div></>}
    {section === "Availability & service areas" && <><div className="rounded-2xl bg-white px-4 shadow-sm"><ToggleRow title="Accept new requests" body="Customers can send you booking requests" /><ToggleRow title="Monday – Saturday" body="8:00 AM to 7:00 PM" /><ToggleRow title="Sunday" body="Unavailable" initial={false} /></div><div className="mt-4 rounded-2xl bg-white p-4 shadow-sm"><Input label="Primary service area" value="Nellore · within 8 km" /><Button onClick={() => notify("Availability updated")}>Update availability</Button></div></>}
    {section === "Verification documents" && <><div className="rounded-2xl bg-white p-4 shadow-sm">{[["Identity check","Approved","green"],["Address check","Approved","green"],["Professional certificate","Under review","amber"],["Police verification","Not submitted","slate"]].map(([label,status,tone]) => <div key={label} className="flex items-center border-b border-slate-100 py-4 last:border-0"><span className="flex-1 text-sm font-medium">{label}</span><Badge text={status} tone={tone as "green" | "amber" | "slate"} /></div>)}</div><p className="mt-4 rounded-xl bg-blue-50 p-3 text-xs leading-5 text-blue-800">Approved identity details are locked. Contact support to correct legal information.</p><div className="mt-4"><Button variant="outline" onClick={() => notify("Document upload opened")}>Upload requested document</Button></div></>}
  </div></div>;
}

function TechRegister({ go }: { go: (s: Screen) => void }) {
  const [step, setStep] = useState(1);
  return <div className="flex h-full flex-col bg-[#F8FAFC]"><Header title={step === 1 ? "Create professional profile" : "Professional details"} back={() => step === 2 ? setStep(1) : go("role")} /><div className="flex-1 overflow-y-auto px-5 py-5"><p className="text-xs font-bold text-teal-700">STEP {step} OF 2</p><h2 className="mt-2 text-xl font-bold">{step === 1 ? "Tell us about yourself" : "Show customers your expertise"}</h2><p className="mt-2 text-sm leading-6 text-slate-500">{step === 1 ? "Use accurate details so we can review your profile." : "These details help customers understand your services."}</p>{step === 1 ? <div><label className="field-label">Profile photo</label><button className="flex items-center gap-3"><span className="grid h-16 w-16 place-items-center rounded-2xl border border-dashed border-slate-300 bg-white text-slate-400"><Icon name="camera" /></span><span className="text-left text-sm font-semibold text-teal-700">Upload a clear photo<small className="mt-1 block font-normal text-slate-400">JPG or PNG, max 5 MB</small></span></button><Input label="Full name" value="Ravi Kumar" /><Input label="Phone number" value="+91 98765 43210" /><Input label="Email (optional)" value="ravi.kumar@email.com" /><Input label="Primary service" value="Electrician" /><Input label="Years of experience" value="8 years" /></div> : <div><Input label="Skills" value="Wiring, switchboards, fan installation" /><label className="field-label">Service description</label><textarea className="min-h-24 w-full rounded-xl border border-slate-200 bg-white p-3 text-sm outline-none" defaultValue="Residential electrician serving Nellore homes and small businesses." /><Input label="Service area" value="Nellore · within 8 km" /><Input label="Working hours" value="Mon–Sat · 8:00 AM–7:00 PM" /><Input label="Visit price preference" value="Starting from ₹299" /><label className="field-label">Previous work photos</label><button className="flex h-20 w-full items-center justify-center gap-2 rounded-xl border border-dashed border-slate-300 bg-white text-xs font-semibold text-teal-700"><Icon name="camera" size={18} /> Upload work photos</button></div>}</div><div className="border-t border-slate-100 bg-white p-4 pb-5"><Button onClick={() => step === 1 ? setStep(2) : go("verification")}>{step === 1 ? "Continue" : "Continue to verification"}</Button></div></div>;
}
function Input({ label, value }: { label: string; value: string }) { return <><label className="field-label">{label}</label><div className="field"><input defaultValue={value} aria-label={label} /></div></>; }

function Verification({ go }: { go: (s: Screen) => void }) {
  const [submitted, setSubmitted] = useState(false);
  if (submitted) return <div className="flex h-full flex-col bg-white px-5 pb-7 pt-6 text-center"><div className="flex justify-center"><Logo compact /></div><div className="mx-auto mt-7 grid h-24 w-24 place-items-center rounded-full bg-amber-50 text-amber-600"><Icon name="clock" size={42} /></div><h1 className="mt-7 text-2xl font-bold">Your profile is under review</h1><p className="mt-3 text-sm leading-6 text-slate-500">We usually complete reviews within 2–3 business days. We'll notify you if more information is needed.</p><div className="mt-8 rounded-2xl bg-slate-50 p-4 text-left"><ReviewRow label="Profile details" value="Submitted" /><ReviewRow label="Identity check" value="Under review" /><ReviewRow label="Address check" value="Under review" /><ReviewRow label="Police verification" value="Not submitted" /></div><p className="mt-4 rounded-xl bg-blue-50 p-3 text-left text-[11px] leading-5 text-blue-800">Identity verification confirms document validity. It does not represent criminal-record or police clearance.</p><div className="mt-auto"><Button onClick={() => go("tech-dashboard")}>View dashboard preview</Button><button className="mt-4 text-sm font-semibold text-teal-700">Contact support</button></div></div>;
  return <div className="flex h-full flex-col bg-[#F8FAFC]"><Header title="Verification" back={() => go("tech-register")} /><div className="flex-1 overflow-y-auto px-5 py-5"><div className="rounded-2xl bg-teal-800 p-5 text-white"><Icon name="shield" size={30} /><h2 className="mt-4 text-lg font-bold">Build trust with customers</h2><p className="mt-2 text-xs leading-5 text-teal-100">We securely review your information before displaying an approved badge.</p></div><p className="mb-3 mt-6 text-xs font-bold uppercase tracking-wider text-slate-400">Required checks</p>{[["Identity verification","Government-issued ID","Not Submitted"],["Address verification","Recent address proof","Not Submitted"],["Professional documents","Licence or certificate, if relevant","Not Submitted"],["Reference check","One professional reference","Not Submitted"]].map(([a,b,c]) => <button key={a} className="mb-3 flex w-full items-center gap-3 rounded-2xl bg-white p-4 text-left shadow-sm"><span className="grid h-10 w-10 place-items-center rounded-xl bg-slate-50 text-slate-500"><Icon name="shield" size={19} /></span><span className="flex-1"><b className="block text-sm">{a}</b><small className="text-xs text-slate-500">{b}</small></span><Badge text={c} tone="slate" /><Icon name="chevron" size={16} className="text-slate-300" /></button>)}<label className="mt-5 flex gap-3 rounded-xl border border-slate-200 bg-white p-4"><input type="checkbox" defaultChecked className="mt-0.5 accent-teal-700" /><span className="text-xs leading-5 text-slate-600">I consent to LocalFix securely processing these documents for verification.</span></label></div><div className="bg-white p-4 pb-5"><Button onClick={() => setSubmitted(true)}>Submit for review</Button></div></div>;
}

function TechDashboard({ go }: { go: (s: Screen) => void }) {
  const [available, setAvailable] = useState(true);
  return <div className="flex h-full flex-col bg-[#F8FAFC]"><div className="flex-1 overflow-y-auto"><div className="rounded-b-[28px] bg-teal-800 px-5 pb-6 pt-3 text-white"><div className="flex items-center justify-between"><div className="flex items-center gap-3"><img src="/assets/localfix-icon.svg" alt="LocalFix" className="h-10 w-9 rounded-xl object-cover" /><div><p className="text-xs text-teal-100">Good morning,</p><h1 className="text-xl font-bold">Ravi Kumar</h1></div></div><button onClick={() => go("notifications")} className="tap bg-white/10"><Icon name="bell" /></button></div><div className="mt-5 flex items-center justify-between rounded-2xl bg-white/10 p-4"><div><span className="text-xs text-teal-100">Your availability</span><b className="mt-1 block text-sm">{available ? "Available for requests" : "Currently unavailable"}</b></div><button onClick={() => setAvailable(!available)} className={`relative h-7 w-12 rounded-full transition ${available ? "bg-white" : "bg-white/30"}`}><span className={`absolute top-1 h-5 w-5 rounded-full transition ${available ? "left-6 bg-teal-700" : "left-1 bg-white"}`} /></button></div></div><main className="px-5 py-5"><div className="mb-5 flex items-center justify-between rounded-2xl border border-teal-100 bg-teal-50 p-4"><div><div className="flex items-center gap-2"><Icon name="shield" size={18} className="text-teal-700" /><b className="text-sm text-teal-900">Profile approved</b></div><p className="mt-1 text-xs text-teal-700">Your profile is visible to customers.</p></div><Badge text="APPROVED" /></div><div className="grid grid-cols-2 gap-3"><DashboardStat icon="bell" value="3" label="New requests" tone="amber" onClick={() => go("requests")} /><DashboardStat icon="calendar" value="2" label="Today's jobs" tone="teal" onClick={() => go("jobs")} /><DashboardStat icon="check" value="48" label="Jobs completed" tone="green" /><DashboardStat icon="star" value="4.9" label="Customer rating" tone="amber" /></div><SectionTitle title="Today's schedule" action="View all" onClick={() => go("jobs")} className="mt-7" /><div className="mt-4 rounded-2xl bg-white p-4 shadow-sm"><div className="flex items-center justify-between"><Badge text="10:30 AM" /><span className="text-[10px] text-slate-400">#LF-2406128</span></div><h3 className="mt-3 text-sm font-bold">Switchboard repair</h3><p className="mt-1 text-xs text-slate-500">Ananya Reddy · Magunta Layout</p><div className="mt-4 grid grid-cols-2 gap-3"><Button variant="outline" icon="phone">Contact</Button><Button onClick={() => go("jobs")}>View job</Button></div></div><SectionTitle title="Quick actions" className="mt-7" /><div className="mt-4 grid grid-cols-3 gap-3">{[["calendar","Availability"],["user","Edit profile"],["briefcase","Services"]].map(([i,l]) => <button key={l} className="flex flex-col items-center gap-2 rounded-2xl bg-white p-4 text-[11px] font-semibold shadow-sm"><span className="grid h-10 w-10 place-items-center rounded-xl bg-teal-50 text-teal-700"><Icon name={i as IconName} size={19} /></span>{l}</button>)}</div></main></div><BottomNav active="tech-dashboard" tech go={go} /></div>;
}
function DashboardStat({ icon, value, label, tone, onClick }: { icon: IconName; value: string; label: string; tone: string; onClick?: () => void }) { const cls = tone === "amber" ? "bg-amber-50 text-amber-600" : tone === "green" ? "bg-green-50 text-green-600" : "bg-teal-50 text-teal-700"; return <button onClick={onClick} className="rounded-2xl bg-white p-4 text-left shadow-sm"><span className={`grid h-9 w-9 place-items-center rounded-xl ${cls}`}><Icon name={icon} size={18} /></span><b className="mt-3 block text-xl">{value}</b><span className="text-[11px] text-slate-500">{label}</span></button>; }

function Requests({ go }: { go: (s: Screen) => void }) {
  const [accepted, setAccepted] = useState(false);
  return <div className="flex h-full flex-col bg-[#F8FAFC]"><Header title="Booking requests" /><div className="flex-1 overflow-y-auto p-5"><div className="rounded-2xl bg-white p-4 shadow-sm"><div className="flex justify-between"><Badge text={accepted ? "ACCEPTED" : "NEW REQUEST"} tone={accepted ? "green" : "amber"} /><span className="text-[10px] text-slate-400">8 min ago</span></div><h2 className="mt-4 text-base font-bold">Switchboard repair</h2><p className="mt-2 text-xs leading-5 text-slate-500">"The main switchboard is making a buzzing sound and one switch feels warm."</p><div className="mt-4 rounded-xl bg-slate-50 p-3"><ReviewRow label="Customer" value="Ananya Reddy" /><ReviewRow label="Area" value="Magunta Layout" /><ReviewRow label="Preferred time" value="Tomorrow · 10:30 AM" /></div><div className="mt-4 flex gap-2"><div className="grid h-16 w-16 place-items-center rounded-xl bg-slate-100 text-slate-400"><Icon name="camera" /></div><div className="grid h-16 w-16 place-items-center rounded-xl bg-slate-100 text-slate-400"><Icon name="camera" /></div></div>{!accepted ? <div className="mt-5 grid grid-cols-2 gap-3"><Button variant="danger">Reject</Button><Button onClick={() => setAccepted(true)}>Accept</Button></div> : <div className="mt-5"><Button onClick={() => go("jobs")} icon="phone">View accepted job</Button></div>}</div><div className="mt-4 rounded-2xl bg-white p-4 opacity-70 shadow-sm"><div className="flex justify-between"><Badge text="NEW REQUEST" tone="amber" /><span className="text-[10px] text-slate-400">32 min ago</span></div><h2 className="mt-4 text-base font-bold">Ceiling fan installation</h2><p className="mt-2 text-xs text-slate-500">Kavali · Saturday, 3:00 PM</p></div></div><BottomNav active="requests" tech go={go} /></div>;
}

function Jobs({ go }: { go: (s: Screen) => void }) {
  const [status, setStatus] = useState(0);
  const statuses = ["Accepted","On the way","In progress","Completed"];
  return <div className="flex h-full flex-col bg-[#F8FAFC]"><Header title="Job details" back={() => go("tech-dashboard")} /><div className="flex-1 overflow-y-auto px-5 py-5"><div className="rounded-2xl bg-white p-4 shadow-sm"><div className="flex justify-between"><div><span className="text-[10px] text-slate-400">BOOKING #LF-2406128</span><h2 className="mt-1 text-base font-bold">Switchboard repair</h2></div><Badge text={statuses[status]} tone={status === 3 ? "green" : "teal"} /></div><div className="my-4 border-t border-slate-100" /><ReviewRow label="Customer" value="Ananya Reddy" /><ReviewRow label="Schedule" value="Tomorrow · 10:30 AM" /><ReviewRow label="Location" value="22/4, Magunta Layout" /></div><div className="mt-4 rounded-2xl bg-white p-4 shadow-sm"><h3 className="text-sm font-bold">Job progress</h3><div className="mt-4 space-y-0">{statuses.map((x,i) => <div key={x} className="flex gap-3"><div className="flex flex-col items-center"><span className={`grid h-7 w-7 place-items-center rounded-full ${i <= status ? "bg-teal-700 text-white" : "bg-slate-100 text-slate-400"}`}>{i <= status ? <Icon name="check" size={14} /> : i + 1}</span>{i < 3 && <span className={`h-8 w-0.5 ${i < status ? "bg-teal-700" : "bg-slate-100"}`} />}</div><span className={`pt-1 text-xs font-semibold ${i <= status ? "text-slate-900" : "text-slate-400"}`}>{x}</span></div>)}</div></div><div className="mt-4 grid grid-cols-2 gap-3"><Button variant="outline" icon="phone">Call customer</Button><Button variant="outline" icon="whatsapp">WhatsApp</Button></div></div><div className="bg-white p-4 pb-5"><Button disabled={status === 3} onClick={() => setStatus(Math.min(3,status+1))}>{status === 3 ? "Job completed" : `Mark as ${statuses[status+1]}`}</Button></div><BottomNav active="jobs" tech go={go} /></div>;
}

export default function App() {
  const [screen, setScreen] = useState<Screen>("welcome");
  const [role, setRole] = useState<"customer" | "tech">("customer");
  const [profileSection, setProfileSection] = useState("Saved addresses");
  const [booting, setBooting] = useState(true);
  const [loading, setLoading] = useState(false);
  useEffect(() => {
    const timer = window.setTimeout(() => setBooting(false), 1500);
    return () => window.clearTimeout(timer);
  }, []);
  const go = (s: Screen) => {
    setScreen(s);
    if (["technicians", "map", "confirmed", "tech-dashboard"].includes(s)) {
      setLoading(true);
      window.setTimeout(() => setLoading(false), 650);
    }
  };
  const openProfileDetail = (section: string) => {
    setProfileSection(section);
    go("profile-detail");
  };
  const screens: Record<Screen, React.ReactNode> = {
    welcome: <Welcome go={go} />, role: <Role go={go} setRole={setRole} />, login: <Login go={go} />, location: <Location go={go} />, home: <Home go={go} />, services: <Services go={go} />, technicians: <Technicians go={go} />, map: <MapDiscovery go={go} />, technician: <Technician go={go} />, booking: <Booking go={go} />, confirmed: <Confirmed go={go} />, bookings: <Bookings go={go} />, review: <ReviewScreen go={go} />, safety: <SafetyCenter go={go} />, notifications: <Notifications go={go} tech={role === "tech"} />, profile: <Profile go={go} tech={role === "tech"} setRole={setRole} openDetail={openProfileDetail} />, "profile-detail": <ProfileDetail section={profileSection} tech={role === "tech"} go={go} />, "tech-register": <TechRegister go={go} />, verification: <Verification go={go} />, "tech-dashboard": <TechDashboard go={go} />, requests: <Requests go={go} />, jobs: <Jobs go={go} />,
  };
  return <main className="app-stage"><div className="phone-shell">{!booting && <StatusBar />}<div key={booting ? "boot" : screen} className="screen-view">{booting ? <SplashLoader /> : screens[screen]}</div>{loading && !booting && <LoadingOverlay />}</div></main>;
}
