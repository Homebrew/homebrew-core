class Mise < Formula
  desc "Polyglot runtime manager (asdf rust clone)"
  homepage "https://mise.jdx.dev/"
  url "https://github.com/jdx/mise/archive/refs/tags/v2026.12.14.tar.gz"
  sha256 "8eba5567763ab49d4ca519d6ea7be72a4e3903294ade43583e387bac4c8d00f9"
  license "MIT"
  head "https://github.com/jdx/mise.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "1a13379ef8cf919b5a54cbf88669a4cc11a9bd5e492d7ed63b01a06e17fe5fbe"
    sha256               arm64_golden_gate: "693a874aacca4e1416e30f1261e6540c0984fb71b07f83c1554ca6a3bac431e9"
    sha256               arm64_tahoe:       "5e2a809d8db4a7c4d7124b4b2bdd63a659bf83ef6b6fddb505cf0d2a0ed9b93b"
    sha256               arm64_sequoia:     "f59139a1d0bfc561bc6a08a401a7f75620111acc2a91a1d72037c9c5b4323850"
    sha256 cellar: :any, arm64_linux:       "8b70ed8e081e168fbc81e103203cf28c863adaa129b6f96ebb1769af547eb4b2"
    sha256 cellar: :any, x86_64_linux:      "c218c86b176e52cf295611c4722c95cd08097080dd48c2286eda5acc9d8a2087"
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
