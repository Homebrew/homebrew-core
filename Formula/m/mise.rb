class Mise < Formula
  desc "Polyglot runtime manager (asdf rust clone)"
  homepage "https://mise.jdx.dev/"
  url "https://github.com/jdx/mise/archive/refs/tags/v2026.12.4.tar.gz"
  sha256 "cfb0c6aa4f7cd8147998ec7396a0157a5387931e8bf4bf17dca6b36bcfdc4efe"
  license "MIT"
  head "https://github.com/jdx/mise.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "c6c7b8bc761e54a7099669cbb77b684651ed978512d15e7af1ba0b0e730b37dc"
    sha256               arm64_golden_gate: "556d1a13db45daf0a5febd4338ff76b4143deb06d39f0e63475e43d84a7992a0"
    sha256               arm64_tahoe:       "10ebc20507437439af7d9cb7549af0f8400954cbd38d42bd2358c5c87f094560"
    sha256               arm64_sequoia:     "5ab3f0bf35831ba604234548cc826b2aba011bffcf5f2b73342e3010108f28fc"
    sha256 cellar: :any, arm64_linux:       "06c402b5d2a3c6e9421e7a711a8fcb9c5123b3642fa8b4f7797d7fe6a557c45b"
    sha256 cellar: :any, x86_64_linux:      "03774fa12c74687b2b1b6ec5279bd84588621c91929b7ba3a3a236b9489a6cb4"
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
