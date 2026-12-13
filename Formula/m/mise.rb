class Mise < Formula
  desc "Polyglot runtime manager (asdf rust clone)"
  homepage "https://mise.jdx.dev/"
  url "https://github.com/jdx/mise/archive/refs/tags/v2026.12.7.tar.gz"
  sha256 "471e9daa77f14e8cb6da1a5a84af8a48636f64ae3e3a056aa08a8abb8b8f7797"
  license "MIT"
  head "https://github.com/jdx/mise.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "785ccb40b165e6672846472c117423fe745da4f0c88a36e2f9cbb9a886c58fc5"
    sha256               arm64_golden_gate: "ec11072a4ca49f5543cd5a07011cfb4b39f521483db92ec5acf9af14f98e7501"
    sha256               arm64_tahoe:       "3a3371a63dc7273eb82aa7042dd0334532af6ded6a32dcbfa70585c2ab02d489"
    sha256               arm64_sequoia:     "9abe394151f577cc9d26651f894e725f701070ae30c14b634d9d5d8d7e0139d5"
    sha256 cellar: :any, arm64_linux:       "0e9648adc127eec9ae6b6ba45d38014e587ffcb35315c0439e81028aeba4c869"
    sha256 cellar: :any, x86_64_linux:      "a74f7cfc23847c843001d6d93b312831af2b9b85028644fa5b68bb1938263ab2"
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
