class Mise < Formula
  desc "Polyglot runtime manager (asdf rust clone)"
  homepage "https://mise.jdx.dev/"
  url "https://github.com/jdx/mise/archive/refs/tags/v2026.12.19.tar.gz"
  sha256 "6eab6f327c5e3ef0af8266291c7668edd90c7cdd01d492e371472b54f21abf97"
  license "MIT"
  head "https://github.com/jdx/mise.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "2089cb2eb11ed9a8701df22ccb59c88c8309df18e5792c8c0984c0f5086a268f"
    sha256               arm64_golden_gate: "9af18bcc685b4edce57deb5c46dbaf0fce47c5e0c722bd323c934898d84a94f5"
    sha256               arm64_tahoe:       "7116c3b03ac7d8f44d72b937135d0f9e3cd0c708d3d93b51c288b6543fca3fb4"
    sha256               arm64_sequoia:     "51c9dccc80af0f256b5ed5ea96e18e123e9046a5e2cd38f069800e1a94780e62"
    sha256 cellar: :any, arm64_linux:       "ca921ea6a29999acef27f57cc85d03438f35f54847d65d4e4342e739265b832a"
    sha256 cellar: :any, x86_64_linux:      "41044277a6952f28fe480f6a1d8c26a3c1e1b61da764565933f07902bde42e88"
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
