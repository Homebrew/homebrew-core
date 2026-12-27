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
    manifest_sha256 "ea73e13fbba2e5fa3082eec7d1bd2ae87d008f7f087fe5446dec1cf56e9d655b"
    sha256               arm64_golden_gate: "f7184e2771668b46b4f38808593f54a42aa823371bc46da31f7f35d09be60f9e"
    sha256               arm64_tahoe:       "38dc72d43545e3f365e9d63351eade334c39cca05319dade3b5102a84af07798"
    sha256               arm64_sequoia:     "7e258626e8a3d0599b4c4c3107132965063938c63f67665dd3091f7b793a6ecf"
    sha256 cellar: :any, arm64_linux:       "fe7c040e36b72389af50023755d0f7d2c3d2b2094e1002815a7fc6a94ebfd880"
    sha256 cellar: :any, x86_64_linux:      "0a0411f9ed37ebc8a0ae84a57ad952dd0c9f7524fe1ae1ac2b85d5c95a42d035"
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
