class Arturo < Formula
  desc "Simple, modern and portable programming language for efficient scripting"
  homepage "https://arturo-lang.io/"
  url "https://github.com/arturo-lang/arturo/archive/refs/tags/v0.11.0.tar.gz"
  sha256 "5ebaf292dbac9bfe090c230c4915afc987ec37db03c5adf2e60ab79cd85e7467"
  license "MIT"

  # TODO: remove if undeprecated
  livecheck do
    url :stable
  end

  bottle do
    manifest_sha256 "23c75cd152be481f958dc6e3d19c852c026f15b88a7cdcfbc80bfac07be72db7"
    sha256 cellar: :any, arm64_golden_gate: "d3d392a781457f57fbe5126ebe1914f2e84039a7cc6ba188c5c3a56346522c72"
    sha256 cellar: :any, arm64_tahoe:       "b899df59b8b96cd710949593ec374ffdddbb7f2281b7aef184a9c213e5e49fca"
    sha256 cellar: :any, arm64_sequoia:     "76cf334701487a8f5a5f98b66a3695a59bc032f90b6f87be80f1748f47236925"
    sha256 cellar: :any, arm64_linux:       "7ac8e03716bbb0f3422a570d3b45041df2885dedb4cfc80d4d0389241533b9be"
    sha256 cellar: :any, x86_64_linux:      "ddd067b4a6f5de5a27bd60b2fc7c56fc915483a97aa1e5cdc73782ca6033604d"
  end

  depends_on "nim" => :build
  depends_on "gmp"
  depends_on "mpfr"

  uses_from_macos "libffi"

  on_linux do
    disable! date: "2027-11-13", because: "needs EOL `pcre`"

    depends_on "pkgconf" => :build
    depends_on "glib"
    depends_on "gtk+3"
    depends_on "libxcb"
    depends_on "pcre" # https://github.com/arturo-lang/arturo/issues/2027
    depends_on "webkitgtk"
  end

  # Link to the system PCRE, like `SYSTEM_LIBFFI` does for libffi
  patch do
    url "https://github.com/arturo-lang/arturo/commit/615eb66b796e2299d51d0498360bf957ec196666.patch?full_index=1"
    sha256 "532cd9096aa18bf116989e8c18734e9ddd0d15848b4536e87d3613bea9914934"
    type :unofficial
    resolves "https://github.com/arturo-lang/arturo/pull/2896"
  end

  deny_network_access!

  def install
    ENV["ARTURO_EXTRA"] = "-d:SYSTEM_LIBFFI -d:SYSTEM_PCRE"

    # Adjust installation path to homebrew one
    inreplace "build.nims", 'targetDir = getHomeDir()/".arturo"', "targetDir=\"#{prefix}\""

    system "./build.nims", "--install", "--log", "--ui", "--gmp"
  end

  test do
    (testpath/"hello.art").write <<~EOS
      print "hello"
    EOS
    assert_equal "hello", shell_output("#{bin}/arturo #{testpath}/hello.art").chomp
  end
end
