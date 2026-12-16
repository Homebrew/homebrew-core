class Mise < Formula
  desc "Polyglot runtime manager (asdf rust clone)"
  homepage "https://mise.jdx.dev/"
  url "https://github.com/jdx/mise/archive/refs/tags/v2026.12.10.tar.gz"
  sha256 "6424116af8a10bcc57b331da1a0f0ce85249d20ff95e4f568533818063a4a146"
  license "MIT"
  head "https://github.com/jdx/mise.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "dcd8363466a414454ffe587d1078363dc9e36c3674555eb21035d1f5b3db0c3b"
    sha256               arm64_golden_gate: "30a3c02a223f22fbbf9c19b08400cac54c719a2d44da42b2f23e2194744a83ab"
    sha256               arm64_tahoe:       "d8ec3b0ca33134007d42eaaca90f98f7ae59f38021aea73a62a165ab352d562d"
    sha256               arm64_sequoia:     "0fe87a874ee3f57a5b35be9e80711562944041c1d85a8ed84383b870013453d9"
    sha256 cellar: :any, arm64_linux:       "14a436d44c87fb85eec0424bbad06a502313038f24cec4a985759a6d23061c5a"
    sha256 cellar: :any, x86_64_linux:      "61a4258914c68b2ddadec481ae890958e3cd8e498ce2297b0670d39fad5a5771"
  end

  depends_on "cmake" => :build
  depends_on "llvm" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  uses_from_macos "bzip2"

  on_linux do
    depends_on "openssl@4"
  end

  # downloads crates during install and binaries in the test
  deny_network_access! :postinstall

  def install
    # Ensure that the `openssl` crate picks up the intended library.
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix if OS.linux?

    system "cargo", "install", *std_cargo_args
    man1.install "man/man1/mise.1"
    lib.mkpath
    touch lib/".disable-self-update"
    (share/"fish/vendor_conf.d/mise-activate.fish").write <<~FISH
      if [ "$MISE_FISH_AUTO_ACTIVATE" != "0" ]
        #{opt_bin}/mise activate fish | source
      end
    FISH

    # Untrusted config path problem, `generate_completions_from_executable` is not usable
    bash_completion.install "completions/mise.bash" => "mise"
    fish_completion.install "completions/mise.fish"
    zsh_completion.install "completions/_mise"
  end

  def caveats
    <<~EOS
      If you are using fish shell, mise will be activated for you automatically.
    EOS
  end

  test do
    system bin/"mise", "settings", "set", "experimental", "true"
    system bin/"mise", "use", "go@1.23"
    assert_match "1.23", shell_output("#{bin}/mise exec -- go version")
  end
end
