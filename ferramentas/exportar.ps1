# Gera build\VladAvantGard.exe: Windows 64 bits, release, arquivo unico.
#   -Teste   gera build\teste\VladTeste.exe, que inclui os benchmarks
# Precisa do modelo oficial windows_64_release.exe do Godot 3.6.3 em
# %APPDATA%\Godot\templates\3.6.3.stable. O icone e aplicado com funcoes do
# proprio Windows em uma copia do modelo; nada e assinado.
param([string]$Godot = 'C:\Godot\Godot_v3.6.3-stable_win64.exe', [switch]$Teste)
$ErrorActionPreference = 'Stop'
$projeto = (Resolve-Path "$PSScriptRoot\..").Path
$modelo = "$env:APPDATA\Godot\templates\3.6.3.stable\windows_64_release.exe"
if (-not (Test-Path $modelo)) { throw "Falta o modelo de exportacao: $modelo" }
$predefinicao, $saida = if ($Teste) { 'Teste', "$projeto\build\teste\VladTeste.exe" } else { 'Windows', "$projeto\build\VladAvantGard.exe" }
New-Item -ItemType Directory -Force "$projeto\build\modelo", (Split-Path $saida) | Out-Null
Set-Content "$projeto\build\.gdignore" ''
$copia = "$projeto\build\modelo\windows_64_release.exe"
Copy-Item $modelo $copia -Force

Add-Type -TypeDefinition @'
using System; using System.Collections.Generic; using System.ComponentModel; using System.IO; using System.Runtime.InteropServices;
public static class Icone {
    delegate bool PorNome(IntPtr m, IntPtr tipo, IntPtr nome, IntPtr p);
    delegate bool PorLingua(IntPtr m, IntPtr tipo, IntPtr nome, ushort lingua, IntPtr p);
    [DllImport("kernel32", SetLastError=true, CharSet=CharSet.Unicode)] static extern IntPtr LoadLibraryEx(string a, IntPtr h, uint f);
    [DllImport("kernel32")] static extern bool FreeLibrary(IntPtr m);
    [DllImport("kernel32", CharSet=CharSet.Unicode)] static extern bool EnumResourceNames(IntPtr m, IntPtr tipo, PorNome f, IntPtr p);
    [DllImport("kernel32", CharSet=CharSet.Unicode)] static extern bool EnumResourceLanguages(IntPtr m, IntPtr tipo, IntPtr nome, PorLingua f, IntPtr p);
    [DllImport("kernel32", SetLastError=true, CharSet=CharSet.Unicode)] static extern IntPtr BeginUpdateResource(string a, bool apagar);
    [DllImport("kernel32", SetLastError=true, CharSet=CharSet.Unicode)] static extern bool UpdateResource(IntPtr h, IntPtr tipo, IntPtr nome, ushort lingua, byte[] d, int n);
    [DllImport("kernel32", SetLastError=true, CharSet=CharSet.Unicode)] static extern bool EndUpdateResource(IntPtr h, bool descartar);
    class Item { public IntPtr Tipo; public string Texto; public int Id; public ushort Lingua; }
    public static void Aplicar(string exe, string ico) {
        var antigos = new List<Item>();
        IntPtr m = LoadLibraryEx(exe, IntPtr.Zero, 2);
        if (m == IntPtr.Zero) throw new Win32Exception();
        foreach (int t in new[]{3, 14}) EnumResourceNames(m, (IntPtr)t, (a, tipo, nome, p) => EnumResourceLanguages(a, tipo, nome, (b, tipo2, nome2, lingua, q) => {
            bool id = ((long)nome2 >> 16) == 0;
            antigos.Add(new Item{Tipo=tipo2, Texto=id ? null : Marshal.PtrToStringUni(nome2), Id=id ? (int)nome2 : 0, Lingua=lingua}); return true; }, IntPtr.Zero), IntPtr.Zero);
        FreeLibrary(m);
        Item grupo = antigos.Find(i => (int)i.Tipo == 14);
        IntPtr h = BeginUpdateResource(exe, false);
        if (h == IntPtr.Zero) throw new Win32Exception();
        foreach (Item i in antigos) Gravar(h, i, null);
        byte[] d = File.ReadAllBytes(ico);
        int n = BitConverter.ToUInt16(d, 4);
        var g = new MemoryStream(); g.Write(d, 0, 6);
        for (int i = 0; i < n; i++) {
            int e = 6 + 16 * i, tam = BitConverter.ToInt32(d, e + 8), pos = BitConverter.ToInt32(d, e + 12);
            var imagem = new byte[tam]; Array.Copy(d, pos, imagem, 0, tam);
            Gravar(h, new Item{Tipo=(IntPtr)3, Id=i + 1, Lingua=grupo.Lingua}, imagem);
            g.Write(d, e, 12); g.Write(BitConverter.GetBytes((ushort)(i + 1)), 0, 2);
        }
        Gravar(h, grupo, g.ToArray());
        if (!EndUpdateResource(h, false)) throw new Win32Exception();
    }
    static void Gravar(IntPtr h, Item i, byte[] d) {
        IntPtr nome = i.Texto == null ? (IntPtr)i.Id : Marshal.StringToHGlobalUni(i.Texto);
        if (!UpdateResource(h, i.Tipo, nome, i.Lingua, d, d == null ? 0 : d.Length)) throw new Win32Exception();
    }
}
'@
[Icone]::Aplicar($copia, "$projeto\imagens\interface\icone.ico")

if (Test-Path $saida) { Remove-Item $saida }
$log = "$projeto\build\exportacao.log"
$p = Start-Process $Godot -ArgumentList "--no-window --path `"$projeto`" --export `"$predefinicao`" `"$saida`"" -RedirectStandardOutput $log -RedirectStandardError "$log.err" -PassThru -Wait
$erros = @(Get-Content "$log.err" | Where-Object { $_ -match 'ERROR' })
if (-not (Test-Path $saida)) { throw "A exportacao falhou. Veja $log.err" }
$erros
Write-Output ("{0}  {1:N1} MB  SHA-256 {2}" -f $saida, ((Get-Item $saida).Length / 1MB), (Get-FileHash $saida).Hash)
