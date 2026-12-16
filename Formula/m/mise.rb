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
    manifest_sha256 "4a75d2a836909e79e0367dc265e204baaf4a77ab283b2cfad1679347e69d9540"
    sha256               arm64_golden_gate: "d626181801b9022cbc5010eb7a971027fadf8e74882fc4a33e9aafa2e75bd318"
    sha256               arm64_tahoe:       "5210db43b51fa3c8d90d30a76c991a0a557d200b7279ae60280d9dae1578e776"
    sha256               arm64_sequoia:     "fce93ba620234dffce5f8ca33e09ace24f5cd76d01cb993a65214aed58c30041"
    sha256 cellar: :any, arm64_linux:       "14843fadd9ee59f01f8a7fdc4315b4f34d495a634ac32a14b4dea94d57e23c96"
    sha256 cellar: :any, x86_64_linux:      "4753be0816941ec65e37846e45acc1ced7ba2c5a2a7d4597138027470c7d7265"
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
