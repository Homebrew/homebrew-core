class Rmlint < Formula
  desc "Extremely fast tool to remove dupes and other lint from your filesystem"
  homepage "https://rmlint.readthedocs.io/en/master/"
  url "https://github.com/sahib/rmlint/archive/refs/tags/v2.11.0.tar.gz"
  sha256 "e7a20caf7f0162791f947a89931de76750daadd72be7719477278f3e949f00df"
  license "GPL-3.0-or-later"

  bottle do
    rebuild 1
    manifest_sha256 "44806284b16e19449ef3b81e756f3e40063b80e3685ffcdaaba89776873ff12e"
    sha256 cellar: :any, arm64_golden_gate: "a05053ad84a91fca2c1c314f5e63c31b823bf37fb0731c46aa3054770f4e6d73"
    sha256 cellar: :any, arm64_tahoe:       "2b29f2fbb6e94fa34bfcf65c8df78b4b54e190737aebf40187ed4265606e7658"
    sha256 cellar: :any, arm64_sequoia:     "9244f6b4b4de8f44f04bafff8b560f172cdd609f49aa8c7ac813c6d8b9433402"
    sha256 cellar: :any, arm64_linux:       "8c30e145ce25aba8af75a235c83ea496166e3f1e1a4291905adfd88bf707be64"
    sha256 cellar: :any, x86_64_linux:      "3ad9a87298b557f7ec901cddbe6af326b661d4607de8977c748a81f852753392"
  end

  depends_on "gettext" => :build
  depends_on "pkgconf" => :build
  depends_on "scons" => :build
  depends_on "sphinx-doc" => :build
  depends_on "glib"
  depends_on "json-glib"

  on_macos do
    depends_on "gettext"
  end

  on_linux do
    depends_on "elfutils"
    depends_on "libblkid"
  end

  deny_network_access!

  def install
    if OS.linux?
      ENV.append_to_cflags "-I#{formula_opt_include("util-linux")}"
      ENV.append_to_cflags "-I#{formula_opt_include("elfutils")}"
      ENV.append "LDFLAGS", "-Wl,-rpath=#{formula_opt_lib("elfutils")}"
      ENV.append "LDFLAGS", "-Wl,-rpath=#{formula_opt_lib("glib")}"
      ENV.append "LDFLAGS", "-Wl,-rpath=#{formula_opt_lib("json-glib")}"
      ENV.append "LDFLAGS", "-Wl,-rpath=#{formula_opt_lib("util-linux")}"
    end

    system "scons", "--without-gui"
    bin.install "rmlint"
    man1.install "docs/_build/man/rmlint.1"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rmlint --version 2>&1")

    files = testpath/"files"
    files.mkpath
    (files/"first.txt").write("duplicate")
    (files/"second.txt").write("duplicate")
    (files/"unique.txt").write("unique")
    output = shell_output("#{bin}/rmlint -T df -o json:stdout #{files}")
    duplicates = JSON.parse(output)[1...-1]
    assert_equal %w[first.txt second.txt].map { |name| (files/name).to_s }.sort,
                 duplicates.map { |entry| entry.fetch("path") }.sort
  end
end
