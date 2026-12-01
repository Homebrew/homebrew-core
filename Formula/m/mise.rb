class Mise < Formula
  desc "Polyglot runtime manager (asdf rust clone)"
  homepage "https://mise.jdx.dev/"
  url "https://github.com/jdx/mise/archive/refs/tags/v2026.12.0.tar.gz"
  sha256 "283ec0ecaf230cc87448130fa7e520010e8695bc1c8581a95890cd6c756322e7"
  license "MIT"
  head "https://github.com/jdx/mise.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "781df04adce6270533dfbce1a26a05b1142ded1c41b01913a859eea3a85fb5cd"
    sha256               arm64_golden_gate: "428fd92e92a3d59c947ce6053358f26f355ad170b4be590fa875bf2262fb5344"
    sha256               arm64_tahoe:       "4613b2d472cb8fc13ab9441c6700011999d37e3cd3fdf590006ea63528fb1efe"
    sha256               arm64_sequoia:     "d8e74545edb533bd4bc189990c6f40c890c8a26ef13923a0f3359de0892a1d1f"
    sha256 cellar: :any, arm64_linux:       "980e37b8501ebda6e3bee74fb75a99e9cac93ffefcf31a9f5580494957a8ccba"
    sha256 cellar: :any, x86_64_linux:      "70619cf83c2767b07f39ac7c4709b8116797a92437da0a2b7c7c3c3945bfe93a"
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
