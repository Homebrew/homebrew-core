class Mise < Formula
  desc "Polyglot runtime manager (asdf rust clone)"
  homepage "https://mise.jdx.dev/"
  url "https://github.com/jdx/mise/archive/refs/tags/v2026.12.22.tar.gz"
  sha256 "db5dc32963eb48505682770ebf8d2acaa1d098a9312d31ac9f34d49b384bbd51"
  license "MIT"
  head "https://github.com/jdx/mise.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "3c98a31f1eed2c13e6f43674d4c6ea1d7eec898836da93576d9e7ec56a8ff422"
    sha256               arm64_golden_gate: "aba5b24eae19879627816cbcdec8b250d8db516f54aa5332f3d0d0bd1ca88277"
    sha256               arm64_tahoe:       "92e574ce5a8357c7b00f486c91bdec11cec24834e55f21c06dac4ece3c083265"
    sha256               arm64_sequoia:     "e3195adb75f64d35f6509dd32511c4ea1b3ae6aa0bd8f7ca8eea40f03cde1d4d"
    sha256 cellar: :any, arm64_linux:       "9b4eb97c246c253b77de2123e1df2b1e2b168c3606a9ba0a97a0f991b5f96830"
    sha256 cellar: :any, x86_64_linux:      "a559a2d1b66d739fe90a6ec4ff92cd4fccbc777eeb9cf73ae947a949624c1302"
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
