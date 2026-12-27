<#
  Nevadum - Jura, Switzerland and the Alps for Falcon BMS 4.38
  Installs the theater, keeps it up to date, and can undo what it did.

  What it does
    * reads the list of files of the latest version (manifest.txt) and downloads only what changed, checking every byte (SHA-256)
    * links the Korean files you already have (no extra disk space) and patches copies of your own BMS files; no BMS file is downloaded
    * adds one folder (Data\Add-On Nevadum) and one line in Theater.lst; a file of ours that you changed is never deleted, it goes to Data\Nevadum saved games
    * reads your own switches in Data\Add-On Nevadum\Nevadum-settings.txt (for example  cow = off  or  eiffel = off): that file is yours, no update replaces it; change it, then run this again
    * changes how rain is drawn, in every theater: one line of Data\Engine\Materials\Rain.mtl and one shader file of ours; the original is saved and put back when you remove Nevadum
  What it never does
    * change a file of Korea or of another theater (other than the rain above), run anything it downloads, ask for administrator rights, or send anything about you

  Normal use: double-click Nevadum.cmd. Or, in PowerShell:
    .\Nevadum.ps1             install or update        .\Nevadum.ps1 -Rollback   go back to the version before the last update
    .\Nevadum.ps1 -Check      only look                .\Nevadum.ps1 -Remove     remove the theater (your saved games are kept)
    -BmsDir "D:\Falcon BMS 4.38"   if BMS is not found      -Source <folder>     install from a folder instead of GitHub      -Yes   no question
#>
param([string]$BmsDir, [string]$Source = 'https://github.com/jetsun007/nevadum/releases', [switch]$Check, [switch]$Rollback, [switch]$Remove, [switch]$Yes)
$ErrorActionPreference = 'Stop'

$code = @'
using System; using System.Collections.Generic; using System.IO; using System.IO.Compression; using System.Linq; using System.Net; using System.Runtime.InteropServices; using System.Security.Cryptography; using System.Text; using System.Text.RegularExpressions; using System.Threading; using System.Threading.Tasks;
public class Entry { public string Action, Path, Sha, Base, BaseSha, Line; public long Size; public List<string[]> Blobs = new List<string[]>(); }
public class Manifest {
  public string Version = ""; public Dictionary<string, Entry> Files = new Dictionary<string, Entry>(StringComparer.OrdinalIgnoreCase);
  public const string Rain = "Engine/Materials/Rain.mtl";               // the one BMS file we change in place: its original waits in Add-On Nevadum\_bms
  static bool Hex(string s) { return s.Length == 64 && s.All(c => "0123456789abcdef".IndexOf(c) >= 0); }
  // A list of files is data from outside: every path has to stay inside the two places we own.
  static string Safe(string p, bool ours) {
    if (p.Contains("..") || p.Contains(":") || p.Contains("\\") || p.StartsWith("/")) throw new Exception("Unsafe path in the file list: " + p);
    if (ours && !p.StartsWith("Add-On Nevadum/") && !Regex.IsMatch(p, "^TerrData/Objects/Models/[0-9]+/[^/]+$") && p != Rain && !Regex.IsMatch(p, "^Engine/Shaders/Cache/D3D11/PS/NevadumRainbow@[A-Za-z0-9]+@[0-9]+[.]sca$")) throw new Exception("Unexpected path in the file list: " + p);
    return p; }
  // What a player can switch, in a file of their own (Nevadum-settings.txt). Installers before 0.2.4 only read V and F, so for them nothing changes.
  //   S  name  usual value  a few words        a switch that exists
  //   O  the same fields as F, then name=value  the file as it is for the player whose switch has that value; action "-" = no file at all
  public List<string[]> Settings = new List<string[]>(); public Dictionary<string, string> Now = new Dictionary<string, string>();
  static bool Word(string s) { return Regex.IsMatch(s, "^[a-z0-9-]{1,30}$"); }
  static Entry Make(string[] f, string l) {
    var e = new Entry { Action = f[1], Path = Safe(f[2], true), Size = long.Parse(f[3]), Sha = f[4], Base = f[5] == "" ? "" : Safe(f[5], false), BaseSha = f[6], Line = l };
    foreach (var b in f[7].Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries)) { var x = b.Split(':'); if (!Hex(x[0]) || !Regex.IsMatch(x[2], "^[0-9.]+$")) throw new Exception("Bad piece name"); e.Blobs.Add(x); }
    return e; }
  public static Manifest Read(string file, Dictionary<string, string> mine = null) {
    var m = new Manifest(); var other = new List<string[]>();
    foreach (var l in File.ReadAllLines(file, Encoding.UTF8)) {
      var f = l.Split('\t'); if (f[0] == "V") { if (!Regex.IsMatch(f[1], "^[0-9.]+$")) throw new Exception("Bad version"); m.Version = f[1]; }
      if (f[0] == "S") { if (f.Length < 4 || !Word(f[1]) || !Word(f[2]) || !Regex.IsMatch(f[3], "^[ -~]{0,120}$")) throw new Exception("Bad setting in the file list"); m.Settings.Add(new[] { f[1], f[2], f[3], f[2] }); }
      if (f[0] == "O" && f.Length >= 9) { Safe(f[2], true); other.Add(f); }      // checked even when its value is not the one in force
      if (f[0] == "F") { var e = Make(f, l); m.Files[e.Path] = e; } }
    foreach (var s in m.Settings) {                                      // the value in force: the player's if it is one we know, otherwise the usual one
      var known = other.Select(f => f[8].Split('=')).Where(c => c.Length == 2 && c[0] == s[0] && Word(c[1]) && c[1] != s[1]).Select(c => c[1]).Distinct().ToList(); s[3] = string.Join(" | ", new[] { s[1] }.Concat(known));
      string v; m.Now[s[0]] = mine != null && mine.TryGetValue(s[0], out v) && known.Contains(v) ? v : s[1]; }
    foreach (var f in other) {                                           // after every F line, whatever the order of the list
      var c = f[8].Split('='); string v; if (c.Length != 2 || !m.Now.TryGetValue(c[0], out v) || v != c[1]) continue;
      if (f[1] == "-") m.Files.Remove(Safe(f[2], true)); else { var e = Make(f, "F\t" + string.Join("\t", f, 1, 7)); m.Files[e.Path] = e; } }
    if (m.Version == "" || m.Files.Count == 0) throw new Exception("The file list is empty or damaged."); return m; }
}
public class Nevadum {
  [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)] static extern bool CreateHardLink(string neuf, string old, IntPtr zero);
  public string Data, Source; public Manifest Old, New; public List<Entry> Todo = new List<Entry>(); public List<string> Gone = new List<string>(); public List<string> Problems = new List<string>(); public long Download; public int Weather;
  // Strings.txt holds the names the campaign shows, one numbered line each. If the player has changed the Korean one, theirs is kept and only our numbered lines go in (Obi1, December 20, 2026).
  const string Texts = "Add-On Nevadum/Campaign/Strings.txt", Names = "Add-On Nevadum/Campaign/Strings-Nevadum.txt"; public bool OwnTexts;
  static byte[] MergeTexts(byte[] theirs, byte[] ours) {
    var e = Encoding.GetEncoding(28591); Func<string, string> key = l => l.IndexOf('\t') > 0 ? l.Substring(0, l.IndexOf('\t')).Trim() : ""; var d = new Dictionary<string, string>();
    foreach (var l in e.GetString(ours).Replace("\r", "").Split('\n')) if (key(l) != "") d[key(l)] = l;
    string t = e.GetString(theirs), end = t.Contains("\r\n") ? "\r\n" : "\n"; return e.GetBytes(string.Join(end, t.Replace("\r\n", "\n").Split('\n').Select(l => key(l) != "" && d.ContainsKey(key(l)) ? d[key(l)] : l))); }
  string Root { get { return Path.Combine(Data, "Add-On Nevadum"); } } string Work { get { return Path.Combine(Data, "Add-On Nevadum", "_update"); } } string Prev { get { return Path.Combine(Data, "Add-On Nevadum", "_previous"); } }
  public string Installed { get { return Path.Combine(Root, "installed.txt"); } } string P(string r) { return Path.Combine(Data, r.Replace('/', '\\')); } string BlobFile(string h) { return Path.Combine(Work, "blobs", h + ".gz"); }
  // A BMS file patched in place (the rain): the patch always starts from BMS's original, kept the first time we change it, and given back when Nevadum is removed.
  static bool InPlace(Entry e) { return e.Path == Manifest.Rain && e.Base == e.Path; } string Orig(string r) { return Path.Combine(Root, "_bms", r.Replace('/', '\\')); }
  string Src(Entry e) { return InPlace(e) && File.Exists(Orig(e.Path)) ? Orig(e.Path) : P(e.Base); }
  bool Web { get { return Source.StartsWith("https://") || Source.StartsWith("http://"); } }
  public Nevadum(string data, string source) { Data = data; Source = source.TrimEnd('/', '\\'); ServicePointManager.SecurityProtocol |= SecurityProtocolType.Tls12; ServicePointManager.DefaultConnectionLimit = 8; if (File.Exists(Installed)) Old = Manifest.Read(Installed); }
  static string Hash(Stream s) { using (var h = SHA256.Create()) return BitConverter.ToString(h.ComputeHash(s)).Replace("-", "").ToLowerInvariant(); }
  static string HashFile(string f) { using (var s = new FileStream(f, FileMode.Open, FileAccess.Read, FileShare.Read, 1 << 20)) return Hash(s); }
  // Did the player change this file of ours? BMS itself rebuilds the two kinds left out here.
  bool Changed(Entry e) {
    string f = P(e.Path); if (!File.Exists(f) || e.Path.Contains("/HeightMaps/") || e.Path.EndsWith("/WavesDirectionMapXY.raw")) return false; var i = new FileInfo(f); string k;
    if (e.Action != "L" && Times().TryGetValue(e.Path, out k) && k == i.LastWriteTimeUtc.Ticks.ToString()) return false; if (e.Action != "L" && i.Length != e.Size) return true; if (e.Action != "L" && e.Action != "C") return HashFile(f) != e.Sha;
    string b = P(e.Base); if (!File.Exists(b)) return true; var j = new FileInfo(b);
    return e.Action == "L" ? i.Length != j.Length || i.LastWriteTimeUtc != j.LastWriteTimeUtc : i.Length != j.Length || HashFile(f) != HashFile(b); }
  // The date of each file as we left it: only a file whose date moved has to be read again (the whole theater is 10 GB).
  string TimesFile { get { return Path.Combine(Root, "dates.txt"); } } Dictionary<string, string> times;
  Dictionary<string, string> Times() { lock (Todo) { if (times == null) { times = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase); if (File.Exists(TimesFile)) foreach (var l in File.ReadAllLines(TimesFile)) { var x = l.Split('\t'); if (x.Length == 2) times[x[0]] = x[1]; } } return times; } }
  void Stamp() { var t = Times(); foreach (var e in Todo) t[e.Path] = new FileInfo(P(e.Path)).LastWriteTimeUtc.Ticks.ToString(); foreach (var g in Gone) t.Remove(g); File.WriteAllLines(TimesFile, t.Select(x => x.Key + "\t" + x.Value)); }
  // The player's switches: a small text file of theirs, outside our list of files, so no update, rollback or check ever replaces it. installed.txt holds the files as they really are.
  public string Mine { get { return Path.Combine(Root, "Nevadum-settings.txt"); } }
  Dictionary<string, string> Wishes() {
    var d = new Dictionary<string, string>(); if (!File.Exists(Mine)) return d;
    foreach (var l in File.ReadAllLines(Mine)) { var x = Regex.Match(l, @"^\s*([A-Za-z0-9-]+)\s*[=:]\s*([A-Za-z0-9-]+)\s*(#.*)?$"); if (!x.Success) continue; string v = x.Groups[2].Value.ToLowerInvariant();
      d[x.Groups[1].Value.ToLowerInvariant()] = v == "no" || v == "false" || v == "0" ? "off" : v == "yes" || v == "true" || v == "1" ? "on" : v; }
    return d; }
  public string State { get { return string.Join(", ", New.Settings.Select(s => s[0] + " = " + New.Now[s[0]])); } }
  public void Offer() {                                                 // writes the file the first time, and adds a switch that is new; a line the player wrote is never changed
    var w = Wishes(); var add = New.Settings.Where(s => !w.ContainsKey(s[0])).ToList(); if (add.Count == 0) return; var t = new StringBuilder();
    if (!File.Exists(Mine)) t.Append("# Nevadum - your own settings. This file is yours: no update of Nevadum replaces it.\r\n# Change a value, save, close BMS, then run Nevadum.cmd again. Everybody gets the same files; this only says what you want to see.\r\n");
    else { string had = File.ReadAllText(Mine); if (had.Length > 0 && !had.EndsWith("\n")) t.Append("\r\n"); }
    foreach (var s in add) t.Append("\r\n# " + s[0] + " = " + s[3] + "     " + s[2] + "\r\n" + s[0] + " = " + s[1] + "\r\n");
    File.AppendAllText(Mine, t.ToString()); }
  string Keep { get { return Path.Combine(Data, "Nevadum saved games"); } } public int Kept;
  string KeepPath(string r) { string t = Path.Combine(Keep, (r.StartsWith("Add-On Nevadum/") ? r.Substring(15) : r).Replace('/', '\\')), u = t; for (int i = 2; File.Exists(u); i++) u = t + "." + i; Dir(u); return u; }
  void Save(string r) { Entry o; if (Old != null && Old.Files.TryGetValue(r, out o) && Changed(o)) { File.Copy(P(r), KeepPath(r)); Interlocked.Increment(ref Kept); } }
  void Tidy(string r) { if (r.StartsWith("Add-On")) return; string d = Path.GetDirectoryName(P(r)); if (Directory.Exists(d) && !Directory.EnumerateFileSystemEntries(d).Any()) Directory.Delete(d); }
  static void Dir(string f) { Directory.CreateDirectory(Path.GetDirectoryName(f)); }
  void Fetch(string url, string to) {
    Dir(to); string tmp = to + ".part";
    for (int n = 1; ; n++) { try {
        var q = (HttpWebRequest)WebRequest.Create(url); q.UserAgent = "Nevadum-installer"; q.Timeout = 30000; q.ReadWriteTimeout = 60000;
        using (var r = q.GetResponse()) using (var s = r.GetResponseStream()) using (var o = File.Create(tmp)) { var b = new byte[1 << 17]; int k; while ((k = s.Read(b, 0, b.Length)) > 0) { o.Write(b, 0, k); Interlocked.Add(ref got, k); } }
        if (File.Exists(to)) File.Delete(to); File.Move(tmp, to); return;
      } catch (Exception) { if (n == 4) throw; Thread.Sleep(2000 * n); } } }
  long got;
  // A big file comes in pieces of 256 MB: those the player already has, unchanged, are read from the installed file instead of being downloaded again.
  const long Piece = 256L << 20; class Spot { public string File; public long At; public int Size; } System.Collections.Concurrent.ConcurrentDictionary<string, Spot> here = new System.Collections.Concurrent.ConcurrentDictionary<string, Spot>();
  static byte[] ReadSpot(Spot s) { var b = new byte[s.Size]; using (var f = new FileStream(s.File, FileMode.Open, FileAccess.Read, FileShare.Read, 1 << 20)) { f.Position = s.At; int n = 0, k; while (n < b.Length && (k = f.Read(b, n, b.Length - n)) > 0) n += k; } return b; }
  void Reuse(Entry e, string f) {
    if (e.Blobs.Count < 2 || !File.Exists(f) || new FileInfo(f).Length != e.Size) return;
    Parallel.For(0, e.Blobs.Count, new ParallelOptions { MaxDegreeOfParallelism = 4 }, i => { var s = new Spot { File = f, At = i * Piece, Size = (int)Math.Min(Piece, e.Size - i * Piece) }; if (s.Size > 0 && Hash(new MemoryStream(ReadSpot(s))) == e.Blobs[i][0]) here[e.Blobs[i][0]] = s; }); }
  public void Look() {                                                  // what changed, and is this copy of BMS the one we know?
    Directory.CreateDirectory(Work); string m = Path.Combine(Work, "manifest.txt");
    if (Web) Fetch(Source + "/latest/download/manifest.txt", m); else File.Copy(Path.Combine(Source, "manifest.txt"), m, true);
    New = Manifest.Read(m, Wishes()); var seen = new Dictionary<string, string>(); var need = new Dictionary<string, long>();
    foreach (var e in New.Files.Values) {
      string f = P(e.Path); Entry o = null; if (Old != null) Old.Files.TryGetValue(e.Path, out o);
      if (o != null && o.Line == e.Line && File.Exists(f) && (e.Action == "C" || e.Action == "L" || new FileInfo(f).Length == e.Size)) continue;
      if (InPlace(e)) { if (!File.Exists(Src(e)) || HashFile(Src(e)) != e.BaseSha) continue;    // a BMS of another version: its rain stays as it is
        Todo.Add(e); foreach (var x in e.Blobs) need[x[0]] = long.Parse(x[1]); continue; }
      if (o == null && File.Exists(f)) {                                 // already there, not from us
        if (!e.Path.StartsWith("Add-On")) { if (HashFile(f) == e.Sha) continue; Problems.Add("3D model already used by something else: " + e.Path); continue; } }
      if (e.Base != "") { string b = P(e.Base);
        if (!File.Exists(b)) { if (e.Action == "L" && e.Base.Contains("/Photoreal/16K/")) continue; /* the Korean 16K photos are an option of the BMS installer */ if (e.Action == "C" && e.Base.StartsWith("Campaign/") && (e.Base.EndsWith(".fmap", StringComparison.OrdinalIgnoreCase) || e.Base.StartsWith("Campaign/WeatherMapsUpdates/"))) { Weather++; continue; } /* players remake or delete their weather maps */ Problems.Add("missing in your BMS: " + e.Base); continue; }
        if (e.BaseSha != "-") { string h; if (!seen.TryGetValue(e.Base, out h)) { h = HashFile(b); seen[e.Base] = h; }
          if (h != e.BaseSha && e.Path == Texts && New.Files.ContainsKey(Names)) { OwnTexts = true; if (o != null && o.Line == e.Line && File.Exists(f)) continue; e.Blobs = New.Files[Names].Blobs; }
          else if (h != e.BaseSha) { Problems.Add("different in your BMS: " + e.Base); continue; } } }
      Todo.Add(e); Reuse(e, f); foreach (var x in e.Blobs) need[x[0]] = long.Parse(x[1]); }
    if (Old != null) Gone = Old.Files.Keys.Where(k => !New.Files.ContainsKey(k) && File.Exists(P(k))).ToList();
    Download = need.Where(x => !here.ContainsKey(x.Key) && !File.Exists(BlobFile(x.Key))).Sum(x => x.Value); }
  public long Space() { return Download + Todo.Where(e => e.Action != "L").Sum(e => e.Size); }
  public string Progress = "";
  public void Apply() {
    var pieces = Todo.SelectMany(e => e.Blobs).GroupBy(x => x[0]).Select(g => g.First()).Where(x => !here.ContainsKey(x[0])).ToList(); got = 0;
    Parallel.ForEach(pieces, new ParallelOptions { MaxDegreeOfParallelism = 4 }, x => {
      string f = BlobFile(x[0]); if (File.Exists(f) && new FileInfo(f).Length == long.Parse(x[1])) return; Dir(f);
      if (Web) Fetch(Source + "/download/v" + x[2] + "/" + x[0] + ".gz", f); else { File.Copy(Path.Combine(Source, "blobs", x[0] + ".gz"), f, true); Interlocked.Add(ref got, long.Parse(x[1])); }
      Progress = "downloading " + (got >> 20) + " of " + (Download >> 20) + " MB"; });
    string fresh = Path.Combine(Work, "new"); if (Directory.Exists(fresh)) Directory.Delete(fresh, true); int done = 0;
    Parallel.ForEach(Todo, new ParallelOptions { MaxDegreeOfParallelism = 4 }, e => { Build(e, Path.Combine(fresh, e.Path.Replace('/', '\\'))); Progress = "preparing " + Interlocked.Increment(ref done) + " of " + Todo.Count + " files"; });
    foreach (var r in Todo.Select(e => e.Path).Concat(Gone)) Save(r);
    Swap(fresh); Stamp(); foreach (var g in Gone) Tidy(g); }
  byte[] Unzip(string[] x) { using (var f = File.OpenRead(BlobFile(x[0]))) using (var z = new GZipStream(f, CompressionMode.Decompress)) using (var m = new MemoryStream()) { z.CopyTo(m); m.Position = 0; if (Hash(m) != x[0]) { f.Close(); File.Delete(BlobFile(x[0])); throw new Exception("A downloaded piece is damaged. Start again: only that piece will be downloaded."); } return m.ToArray(); } }
  void Build(Entry e, string to) {
    Dir(to);
    if (e.Action == "L") { if (!CreateHardLink(to, P(e.Base), IntPtr.Zero)) throw new Exception("Cannot link " + e.Base + " (error " + Marshal.GetLastWin32Error() + "). BMS has to be on an NTFS disk."); return; }
    if (e.Action == "C") { File.Copy(P(e.Base), to); File.SetAttributes(to, FileAttributes.Normal); return; }
    if (e.Action == "B") { using (var o = File.Create(to)) foreach (var x in e.Blobs) { Spot s; var b = here.TryGetValue(x[0], out s) ? ReadSpot(s) : Unzip(x); o.Write(b, 0, b.Length); } }
    else if (OwnTexts && e.Path == Texts) { File.WriteAllBytes(to, MergeTexts(File.ReadAllBytes(P(e.Base)), Unzip(e.Blobs[0]))); return; }
    else { byte[] a = File.ReadAllBytes(Src(e)), d = Unzip(e.Blobs[0]); if (e.Action == "Z") a = Campaign(a, true); var r = Patch(a, d, (int)e.Size); if (e.Action == "Z") r = Campaign(r, false); File.WriteAllBytes(to, r); }
    if (new FileInfo(to).Length != e.Size || HashFile(to) != e.Sha) throw new Exception("Wrong result for " + e.Path + ". Nothing was installed."); }
  static byte[] Patch(byte[] a, byte[] d, int size) {
    using (var m = new MemoryStream(size)) { int p = 0; while (p < d.Length) { if (d[p] == 'C') { long i = BitConverter.ToInt64(d, p + 1), n = BitConverter.ToInt64(d, p + 9); m.Write(a, (int)i, (int)n); p += 17; } else if (d[p] == 'L') { int n = BitConverter.ToInt32(d, p + 1); m.Write(d, p + 5, n); p += 5 + n; } else throw new Exception("Damaged patch"); } return m.ToArray(); } }
  // A campaign file holds twelve small files, three of them compressed. open = true unpacks them, false packs them again without compressing.
  static byte[] Campaign(byte[] d, bool open) {
    int o = BitConverter.ToInt32(d, 0), n = BitConverter.ToInt32(d, o), p = o + 4; var body = new MemoryStream(); var list = new MemoryStream(); body.Write(new byte[4], 0, 4); list.Write(BitConverter.GetBytes(n), 0, 4);
    for (int i = 0; i < n; i++) {
      int k = d[p]; string name = Encoding.GetEncoding(28591).GetString(d, p + 1, k).ToLowerInvariant(); int at = BitConverter.ToInt32(d, p + 1 + k), size = BitConverter.ToInt32(d, p + 5 + k); var v = new byte[size]; Array.Copy(d, at, v, 0, size);
      int head = name.EndsWith(".cmp") ? 8 : name.EndsWith(".obj") || name.EndsWith(".uni") ? 10 : 0, packed = name.EndsWith(".obj") ? 6 : 0, full = name.EndsWith(".cmp") ? 4 : name.EndsWith(".obj") ? 2 : 6;
      if (head > 0) { byte[] c = open ? Unpack(v, head, BitConverter.ToInt32(v, full)) : Pack(v, head); var w = new byte[head + c.Length]; Array.Copy(v, w, head); Array.Copy(BitConverter.GetBytes(open ? 0 : c.Length), 0, w, packed, 4); Array.Copy(c, 0, w, head, c.Length); v = w; }
      list.Write(d, p, k + 1); list.Write(BitConverter.GetBytes((int)body.Position), 0, 4); list.Write(BitConverter.GetBytes(v.Length), 0, 4); body.Write(v, 0, v.Length); p += 9 + k; }
    int end = (int)body.Position; var t = list.ToArray(); body.Write(t, 0, t.Length); body.Position = 0; body.Write(BitConverter.GetBytes(end), 0, 4); return body.ToArray(); }
  static byte[] Unpack(byte[] s, int i, int size) {
    var w = new byte[4096]; var o = new byte[size]; int n = 0, r = 1;
    while (n < size) { int f = s[i++]; for (int b = 0; b < 8 && n < size; b++) { if ((f >> b & 1) == 1) { o[n++] = w[r] = s[i++]; r = (r + 1) & 4095; } else { int x = s[i++], y = s[i++], q = (x & 15) << 8 | y; for (int k = 0; k < (x >> 4) + 2 && n < size; k++) { byte c = w[(q + k) & 4095]; o[n++] = w[r] = c; r = (r + 1) & 4095; } } } }
    return o; }
  static byte[] Pack(byte[] v, int head) { var m = new MemoryStream(); for (int i = head; i < v.Length; i += 8) { int n = Math.Min(8, v.Length - i); m.WriteByte((byte)((1 << n) - 1)); m.Write(v, i, n); } return m.ToArray(); }
  // The BMS launcher lists every .tdf it finds under Add-On: in the previous version that file waits under another name.
  string Kept_(string r) { string b = Path.Combine(Prev, "files", r.Replace('/', '\\')); return b.EndsWith(".tdf", StringComparison.OrdinalIgnoreCase) ? b + ".old" : b; }
  public void Hide() { if (Directory.Exists(Prev)) foreach (var f in Directory.GetFiles(Prev, "*.tdf", SearchOption.AllDirectories)) if (f.EndsWith(".tdf", StringComparison.OrdinalIgnoreCase)) { if (File.Exists(f + ".old")) File.Delete(f); else File.Move(f, f + ".old"); } }
  // The change itself: quick moves on the same disk, written down one by one, so that they can be undone.
  void Swap(string fresh) {
    if (Directory.Exists(Prev)) Directory.Delete(Prev, true); Directory.CreateDirectory(Prev); string log = Path.Combine(Prev, "journal.txt");
    try {
      using (var j = new StreamWriter(log)) { j.AutoFlush = true;
        foreach (var e in Todo) if (InPlace(e) && !File.Exists(Orig(e.Path)) && File.Exists(P(e.Path)) && HashFile(P(e.Path)) == e.BaseSha) { Dir(Orig(e.Path)); File.Copy(P(e.Path), Orig(e.Path)); }
        foreach (var e in Todo) { string f = P(e.Path); bool had = File.Exists(f); if (had) { j.WriteLine("R\t" + e.Path); string b = Kept_(e.Path); Dir(b); File.Move(f, b); } else { j.WriteLine("A\t" + e.Path); Dir(f); } File.Move(Path.Combine(fresh, e.Path.Replace('/', '\\')), f); }
        foreach (var g in Gone) { j.WriteLine("R\t" + g); string b = Kept_(g); Dir(b); File.Move(P(g), b); } }
      if (File.Exists(Installed)) File.Move(Installed, Path.Combine(Prev, "installed.txt"));
      // a 3D model that was already there is not ours: it stays out of our list, so that removing the theater never deletes it
      var ours = new HashSet<string>(Todo.Select(e => e.Path), StringComparer.OrdinalIgnoreCase); if (Old != null) ours.UnionWith(Old.Files.Keys);
      File.WriteAllLines(Installed, new[] { "V\t" + New.Version }.Concat(New.Files.Values.Where(e => e.Path.StartsWith("Add-On") || ours.Contains(e.Path)).Select(e => e.Line)));
    } catch { Undo(); throw; }
    File.WriteAllText(Path.Combine(Prev, "complete"), New.Version); Directory.Delete(Work, true); }
  public bool Broken { get { return CanUndo && !File.Exists(Path.Combine(Prev, "complete")); } }
  public bool CanUndo { get { return File.Exists(Path.Combine(Prev, "journal.txt")); } } public bool WasInstalled { get { return File.Exists(Path.Combine(Prev, "installed.txt")); } }
  public void Undo() {
    Hide(); foreach (var l in File.ReadAllLines(Path.Combine(Prev, "journal.txt")).Reverse()) { var x = l.Split('\t'); string f = P(x[1]), b = Kept_(x[1]); if (x[0] == "A") { if (File.Exists(f)) File.Delete(f); } else if (File.Exists(b)) { if (File.Exists(f)) File.Delete(f); Dir(f); File.Move(b, f); } }
    string i = Path.Combine(Prev, "installed.txt"); if (File.Exists(i)) { if (File.Exists(Installed)) File.Delete(Installed); File.Move(i, Installed); } Directory.Delete(Prev, true);
    string k = Orig(Manifest.Rain); if (File.Exists(k) && File.Exists(P(Manifest.Rain)) && HashFile(k) == HashFile(P(Manifest.Rain))) File.Delete(k); string z = Path.Combine(Root, "_bms"); if (Directory.Exists(z) && !Directory.EnumerateFiles(z, "*", SearchOption.AllDirectories).Any()) Directory.Delete(z, true); }      // back to BMS's own rain: nothing left to give back
  public int RemoveAll(string keep) {                                    // everything in our list goes; what the player added or changed is moved to safety
    var mine = new System.Collections.Concurrent.ConcurrentBag<string>(); Parallel.ForEach(Old.Files.Values, new ParallelOptions { MaxDegreeOfParallelism = 4 }, e => { if (Changed(e)) mine.Add(e.Path); });
    var safe = new HashSet<string>(mine, StringComparer.OrdinalIgnoreCase); int n = 0;
    foreach (var e in Old.Files.Values) { string f = P(e.Path); if (InPlace(e)) { if (File.Exists(Orig(e.Path)) && !safe.Contains(e.Path)) File.Copy(Orig(e.Path), f, true); continue; } if (File.Exists(f)) { if (!safe.Contains(e.Path)) File.Delete(f); else if (!e.Path.StartsWith("Add-On")) { File.Move(f, KeepPath(e.Path)); n++; } } Tidy(e.Path); }
    if (Directory.Exists(Path.Combine(Root, "_bms"))) Directory.Delete(Path.Combine(Root, "_bms"), true);
    foreach (var x in new[] { Work, Prev }) if (Directory.Exists(x)) Directory.Delete(x, true); if (File.Exists(Installed)) File.Delete(Installed); if (File.Exists(TimesFile)) File.Delete(TimesFile);
    foreach (var f in Directory.GetFiles(Root, "*", SearchOption.AllDirectories)) { string t = Path.Combine(keep, f.Substring(Root.Length + 1)); Dir(t); string u = t; for (int i = 2; File.Exists(u); i++) u = t + "." + i; File.Move(f, u); n++; }
    Directory.Delete(Root, true); return n; }
}
'@

function Say($t, $c = 'Gray') { Write-Host $t -ForegroundColor $c }
function Ask($q) { if ($Yes) { return $true }; return (Read-Host "$q [Y/n]") -notmatch '^\s*n' }
function Set-Line([bool]$On) {
  # Theater.lst is the list BMS reads at start: one line is ours, the others are not touched. Lines in our own _previous folder, added by the launcher, go away. The first version is kept next to it.
  $l = Join-Path $data 'TerrData\TheaterDefinition\Theater.lst'; $mine = 'Add-On Nevadum\Terrdata\theaterdefinition\Nevadum.tdf'; $e = [Text.Encoding]::GetEncoding(28591)
  $t = $e.GetString([IO.File]::ReadAllBytes($l)); $rows = @($t -split "\r?\n" | Where-Object { $_.Trim() -ne $mine -and $_ -notmatch '^\s*Add-On Nevadum\\_' }); while ($rows.Count -and $rows[-1].Trim() -eq '') { $rows = @($rows | Select-Object -First ($rows.Count - 1)) }
  if ($On) { if (-not (Test-Path "$l.before-nevadum")) { Copy-Item $l "$l.before-nevadum" }; $rows += $mine }
  [IO.File]::WriteAllBytes("$l.new", $e.GetBytes(($rows -join "`r`n") + "`r`n")); Move-Item "$l.new" $l -Force
}
function Wait-Apply($n) {
  # The work runs beside this window, so that the progress can be shown.
  $ps = [PowerShell]::Create().AddScript({ param($x) $x.Apply() }).AddArgument($n); $h = $ps.BeginInvoke()
  while (-not $h.IsCompleted) { Write-Progress -Activity 'Nevadum' -Status $(if ($n.Progress) { $n.Progress } else { 'working' }); Start-Sleep -Milliseconds 400 }
  Write-Progress -Activity 'Nevadum' -Completed
  # An error inside the work is written to its error stream, not thrown: without this check a failed download said "installed" (Charles, 20 Dec. 2026).
  try { $null = $ps.EndInvoke($h); if ($ps.HadErrors -and $ps.Streams.Error.Count) { $x = $ps.Streams.Error[0].Exception; while ($x.InnerException) { $x = $x.InnerException }; throw $x } }
  catch { $x = $_.Exception; while ($x.InnerException) { $x = $x.InnerException }; throw $x.Message } finally { $ps.Dispose() }
}

try {
  Say "`n  NEVADUM  -  Jura, Switzerland and the Alps for Falcon BMS 4.38`n" 'Cyan'
  if (-not $BmsDir) { foreach ($k in 'HKLM:\SOFTWARE\WOW6432Node\Benchmark Sims\Falcon BMS 4.38', 'HKLM:\SOFTWARE\Benchmark Sims\Falcon BMS 4.38') { if (Test-Path $k) { $BmsDir = (Get-ItemProperty $k).baseDir; break } } }
  if (-not $BmsDir) { throw 'Falcon BMS 4.38 was not found. Start again with:  .\Nevadum.ps1 -BmsDir "D:\your folder\Falcon BMS 4.38"' }
  $data = Join-Path $BmsDir 'Data'; if (-not (Test-Path (Join-Path $data 'TerrData\Korea\NewTerrain'))) { throw "No Korean theater in $data : is this really Falcon BMS 4.38?" }
  Say "  BMS: $BmsDir"
  if (Get-Process 'Falcon BMS' -ErrorAction SilentlyContinue | Where-Object { -not $_.Path -or $_.Path.StartsWith($BmsDir.TrimEnd('\') + '\', [StringComparison]::OrdinalIgnoreCase) }) { throw 'Falcon BMS is still running. Close it, then start again. After you close it, BMS can take up to three minutes to disappear: that is normal.' }
  if (-not ('Nevadum' -as [type])) { Add-Type -TypeDefinition $code -Language CSharp }
  $n = New-Object Nevadum($data, $Source)

  if ($n.Broken) { Say '  The last update was cut short: putting everything back first.' 'Yellow'; $n.Undo(); $n = New-Object Nevadum($data, $Source) }

  if ($Remove) {
    if (-not $n.Old) { throw 'Nevadum is not installed here.' }
    if (Ask "  Remove Nevadum $($n.Old.Version)? Your saved games, your missions and the files you changed are moved to 'Data\Nevadum saved games'.") { Set-Line $false; $k = $n.RemoveAll((Join-Path $data 'Nevadum saved games')); Say "  Removed. $k file(s) of yours kept. If BMS was set to Nevadum, choose Korea in its launcher." 'Green' }
  }
  elseif ($Rollback) {
    if (-not $n.CanUndo -or -not $n.WasInstalled) { throw 'There is no earlier version to go back to.' }
    if (Ask "  Undo the last update (now $($n.Old.Version))?") { $n.Undo(); Set-Line $true; Say "  Done: back to the version before." 'Green' }
  }
  else {
    Say '  Looking for changes (the first time, this reads a few big files)...'
    $n.Look()
    if ($n.Problems.Count) {
      Say "`n  This copy of BMS is not the one Nevadum was made for (4.38.2), so nothing was changed:" 'Yellow'; $n.Problems | Select-Object -First 12 | ForEach-Object { Say "    $_" }
      throw "$($n.Problems.Count) file(s) differ. Run the BMS updater, then try again; if it still fails, send us these lines."
    }
    if ($n.OwnTexts) { Say '  You have changed Campaign\Strings.txt: your version is kept, and Nevadum only adds its own names to a copy of it.' }
    if ($n.New.Settings.Count) { Say "  Your settings: $($n.State)   (to change them: Data\Add-On Nevadum\Nevadum-settings.txt, then run this again)" }
    if ($n.Weather) { Say "  $($n.Weather) weather map file(s) are not in your BMS: Nevadum does without them." }
    # A version that changes no file of yours (0.2.5 with every switch as usual) is still written down, so that installed.txt says the truth and -Rollback goes back to the one before.
    if (-not ($n.Todo.Count + $n.Gone.Count) -and $n.Old -and $n.Old.Version -eq $n.New.Version) { if (-not $Check) { $n.Hide(); Set-Line $true; $n.Offer() }; Say "  Nevadum $($n.New.Version) is up to date. Have a good flight." 'Green' }
    else {
      $free = (New-Object IO.DriveInfo ([IO.Path]::GetPathRoot($data))).AvailableFreeSpace
      $from = if ($n.Old) { "$($n.Old.Version) -> " } else { '' }
      Say ("  Version {0}{1}: {2} file(s) to write, {3:N2} GB to download, {4:N1} GB of disk during the work ({5:N0} GB free)." -f $from, $n.New.Version, $n.Todo.Count, ($n.Download / 1e9), ($n.Space() / 1e9), ($free / 1e9)) 'White'
      if ($n.Space() + 1GB -gt $free) { throw 'Not enough free disk space.' }
      if (-not $Check -and (Ask '  Go?')) { Wait-Apply $n; Set-Line $true; $n.Offer(); if ($n.Kept) { Say "  $($n.Kept) file(s) you had changed are kept in 'Data\Nevadum saved games'." 'Yellow' }; Say "  Nevadum $($n.New.Version) is installed. In the BMS launcher, choose the theater Nevadum." 'Green' }
    }
  }
  $code = 0
}
catch { Say "`n  $($_.Exception.Message)" 'Red'; $code = 1 }
exit $code
