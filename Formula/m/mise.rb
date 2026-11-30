class Mise < Formula
  desc "Polyglot runtime manager (asdf rust clone)"
  homepage "https://mise.jdx.dev/"
  url "https://github.com/jdx/mise/archive/refs/tags/v2026.11.16.tar.gz"
  sha256 "f42b301bab823b07607039c0b935019ba4f0bed878853707ce5763e0d0201c8d"
  license "MIT"
  head "https://github.com/jdx/mise.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "c3475e882c3a4762a2b6272e31b8f75f0b380c920c8d30c81c72447ad11236e4"
    sha256               arm64_golden_gate: "344c13c3c5fd8bf8c5bda686ee52b7b02169bef451b1a878ac20dfb597fbfd09"
    sha256               arm64_tahoe:       "99e2b6a4b91e93e1082eea541d15aa517dd7a66c9a631a95f30396db3106111d"
    sha256               arm64_sequoia:     "117d9e11b3ca9f38813ecc1c06bea5bd7c030b1a0a91c69e8fe8efebab847b1e"
    sha256 cellar: :any, arm64_linux:       "0d610bed5d404a5a3901e2c9f3b3d225e7c0b64c40cd3b83b74c51c906ce5ec8"
    sha256 cellar: :any, x86_64_linux:      "ff1d952e607b8fc0b001348fd432312127301d82f71e1c7e4b66de4663091a67"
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
